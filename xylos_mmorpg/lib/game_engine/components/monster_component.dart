/// MonsterComponent — AI-driven enemy entity
library;

import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart' show Colors, Color, Shadow, TextStyle;
import 'package:xylos_mmorpg/game_engine/components/damage_number_component.dart';

enum MonsterState { idle, patrol, chase, attack, dead }

class MonsterData {
  final String monsterId;
  final String name;
  final int level;
  final int hp;
  final int maxHp;
  final int atk;
  final int def;
  final int agi;
  final int expReward;
  final String spritePath;

  const MonsterData({
    required this.monsterId, required this.name, required this.level,
    required this.hp, required this.maxHp,
    required this.atk, required this.def, required this.agi,
    required this.expReward, required this.spritePath,
  });

  double get hpPercent => maxHp > 0 ? hp / maxHp : 0;
}

class MonsterComponent extends PositionComponent with HasGameRef, CollisionCallbacks {
  MonsterData data;
  MonsterState state = MonsterState.idle;

  final Random _rng = Random();
  double _stateTimer = 0;
  Vector2 _patrolTarget = Vector2.zero();
  PositionComponent? _target;

  static const double detectionRadius = 150.0;
  static const double attackRadius    = 40.0;
  static const double patrolRadius    = 80.0;
  static const double monsterSpeed    = 50.0;

  late TextComponent _hpBar;
  late TextComponent _nameLabel;

  void Function(MonsterComponent monster)? onPlayerContact;
  void Function()? onDeath;

  MonsterComponent({
    required this.data,
    required Vector2 position,
  }) : super(
          position: position,
          size: Vector2(48, 48),
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    _nameLabel = TextComponent(
      text: '${data.name} Lv.${data.level}',
      position: Vector2(size.x / 2, -14),
      anchor: Anchor.topCenter,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 8,
          color: Color(0xFFFF4D4F),
          shadows: [Shadow(color: Colors.black, blurRadius: 2)],
        ),
      ),
    );
    add(_nameLabel);

    _hpBar = TextComponent(
      text: '♥',
      position: Vector2(size.x / 2, -6),
      anchor: Anchor.topCenter,
      textRenderer: TextPaint(
        style: const TextStyle(fontSize: 7, color: Color(0xFFFF4D4F)),
      ),
    );
    add(_hpBar);

    add(CircleHitbox(radius: 18, anchor: Anchor.center)
      ..position = size / 2);

    _patrolTarget = position.clone();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (state == MonsterState.dead) return;
    _stateTimer += dt;
    _updateAI(dt);
  }

  void _updateAI(double dt) {
    switch (state) {
      case MonsterState.idle:
        if (_stateTimer > 2.0) {
          _pickPatrolTarget();
          state = MonsterState.patrol;
          _stateTimer = 0;
        }
        break;

      case MonsterState.patrol:
        _moveTowards(_patrolTarget, monsterSpeed * 0.5, dt);
        if ((_patrolTarget - position).length < 5) {
          state = MonsterState.idle;
          _stateTimer = 0;
        }
        _checkForPlayer();
        break;

      case MonsterState.chase:
        if (_target != null && (_target!.position - position).length > detectionRadius * 1.5) {
          state = MonsterState.patrol;
          _target = null;
        } else if (_target != null) {
          _moveTowards(_target!.position, monsterSpeed, dt);
          if ((_target!.position - position).length < attackRadius) {
            state = MonsterState.attack;
            _stateTimer = 0;
          }
        }
        break;

      case MonsterState.attack:
        if (_stateTimer > 1.0) {
          onPlayerContact?.call(this);
          _stateTimer = 0;
        }
        if (_target != null && (_target!.position - position).length > attackRadius * 1.5) {
          state = MonsterState.chase;
        }
        break;

      case MonsterState.dead:
        break;
    }
  }

  void _moveTowards(Vector2 target, double speed, double dt) {
    final dir = (target - position);
    if (dir.length < 2) return;
    position.add(dir.normalized() * speed * dt);
  }

  void _pickPatrolTarget() {
    final angle = _rng.nextDouble() * 2 * pi;
    final radius = _rng.nextDouble() * patrolRadius;
    _patrolTarget = position + Vector2(cos(angle), sin(angle)) * radius;
  }

  void _checkForPlayer() {
    // Scan for player in detection radius (handled by XylosGame)
  }

  void alertToPlayer(PositionComponent player) {
    _target = player;
    if (state != MonsterState.attack) state = MonsterState.chase;
  }

  void takeDamage(int damage, {bool isCrit = false}) {
    parent?.add(DamageNumberComponent(
      damage: damage,
      position: position - Vector2(0, 30),
      isCrit: isCrit,
    ));
  }

  void die() {
    state = MonsterState.dead;
    opacity = 0.3;
    onDeath?.call();
  }
}
