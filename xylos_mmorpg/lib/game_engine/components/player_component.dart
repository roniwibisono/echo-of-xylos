/// PlayerComponent — local player, controlled by joystick/keyboard
library;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/services.dart';
import 'package:xylos_mmorpg/core/config/game_config.dart';
import 'package:xylos_mmorpg/data/models/player_data.dart';
import 'package:xylos_mmorpg/game_engine/components/paper_doll_component.dart';
import 'package:xylos_mmorpg/game_engine/components/damage_number_component.dart';

class PlayerComponent extends PositionComponent
    with HasGameRef, CollisionCallbacks, KeyboardHandler {
  final PlayerData playerData;

  late PaperDollComponent _doll;
  late CircleHitbox _hitbox;

  Vector2 _velocity = Vector2.zero();
  Vector2 _joystickDelta = Vector2.zero();
  final Set<LogicalKeyboardKey> _keysHeld = {};

  bool isMoving = false;
  bool isAttacking = false;

  // Callbacks for game state
  void Function(String monsterId)? onMonsterContact;
  void Function(Vector2 pos)? onPositionUpdate;

  static const double speed = GameConfig.playerSpeed;

  PlayerComponent({
    required this.playerData,
    required Vector2 position,
  }) : super(
          position: position,
          size: Vector2(64, 64),
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    _doll = PaperDollComponent(
      raceCode: playerData.raceCode,
      position: size / 2,
    );
    await add(_doll);

    _hitbox = CircleHitbox(radius: 12, anchor: Anchor.center)
      ..position = size / 2;
    add(_hitbox);

    // Name label above character
    add(
      TextComponent(
        text: playerData.username,
        position: Vector2(size.x / 2, -12),
        anchor: Anchor.topCenter,
        textRenderer: TextPaint(
          style: const TextStyle(
            fontSize: 9,
            color: Color(0xFFE6EAF0),
            shadows: [Shadow(color: Colors.black, blurRadius: 3)],
          ),
        ),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _applyMovement(dt);
    _doll.setDirection(_velocity);
    onPositionUpdate?.call(position);
  }

  void _applyMovement(double dt) {
    // Keyboard input
    Vector2 keyDir = Vector2.zero();
    if (_keysHeld.contains(LogicalKeyboardKey.arrowUp) ||
        _keysHeld.contains(LogicalKeyboardKey.keyW)) keyDir.y -= 1;
    if (_keysHeld.contains(LogicalKeyboardKey.arrowDown) ||
        _keysHeld.contains(LogicalKeyboardKey.keyS)) keyDir.y += 1;
    if (_keysHeld.contains(LogicalKeyboardKey.arrowLeft) ||
        _keysHeld.contains(LogicalKeyboardKey.keyA)) keyDir.x -= 1;
    if (_keysHeld.contains(LogicalKeyboardKey.arrowRight) ||
        _keysHeld.contains(LogicalKeyboardKey.keyD)) keyDir.x += 1;

    // Joystick overrides keyboard if active
    if (_joystickDelta != Vector2.zero()) {
      _velocity = _joystickDelta.normalized() * speed;
    } else if (keyDir != Vector2.zero()) {
      _velocity = keyDir.normalized() * speed;
    } else {
      _velocity = Vector2.zero();
    }

    if (_velocity != Vector2.zero()) {
      position.add(_velocity * dt);
      isMoving = true;
    } else {
      isMoving = false;
    }
  }

  /// Called by VirtualJoystick overlay
  void onJoystickMoved(Vector2 delta) {
    _joystickDelta = delta;
  }

  void onJoystickReleased() {
    _joystickDelta = Vector2.zero();
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    _keysHeld
      ..clear()
      ..addAll(keysPressed);
    return false;
  }

  void showDamage(int amount, {bool isCrit = false}) {
    parent?.add(DamageNumberComponent(
      damage: amount,
      position: position - Vector2(0, 40),
      isCrit: isCrit,
    ));
  }

  void showHeal(int amount) {
    parent?.add(DamageNumberComponent(
      damage: amount,
      position: position - Vector2(0, 40),
      isCrit: false,
      isHeal: true,
    ));
  }
}

// ── Dart import shim (flame uses Flutter internals) ────────────
import 'package:flutter/material.dart' show Colors, Color, Shadow, TextStyle;
import 'package:flame/text.dart' show TextPaint;
