/// RemotePlayerComponent — other players received via Nakama match state
library;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart' show Colors, Color, Shadow, TextStyle;
import 'package:xylos_mmorpg/game_engine/components/paper_doll_component.dart';

class RemotePlayerComponent extends PositionComponent with HasGameRef {
  final String userId;
  final String username;
  final String raceCode;
  final int factionId;

  late PaperDollComponent _doll;
  Vector2 _targetPosition;
  bool _interpolating = false;

  static const double lerpSpeed = 8.0;

  RemotePlayerComponent({
    required this.userId,
    required this.username,
    required this.raceCode,
    required this.factionId,
    required Vector2 position,
  })  : _targetPosition = position.clone(),
        super(
          position: position,
          size: Vector2(64, 64),
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    _doll = PaperDollComponent(raceCode: raceCode, position: size / 2);
    await add(_doll);

    add(
      TextComponent(
        text: username,
        position: Vector2(size.x / 2, -12),
        anchor: Anchor.topCenter,
        textRenderer: TextPaint(
          style: const TextStyle(
            fontSize: 9,
            color: Color(0xFFAAB2C0),
            shadows: [Shadow(color: Colors.black, blurRadius: 3)],
          ),
        ),
      ),
    );

    add(CircleHitbox(radius: 12, anchor: Anchor.center)
      ..position = size / 2);
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Smooth interpolation towards server position
    if (_interpolating) {
      final diff = _targetPosition - position;
      if (diff.length < 1) {
        position.setFrom(_targetPosition);
        _interpolating = false;
        _doll.setDirection(Vector2.zero());
      } else {
        final step = diff.normalized() * lerpSpeed * 60 * dt;
        position.add(step);
        _doll.setDirection(diff);
      }
    }
  }

  /// Update from server match state packet
  void updateFromNetwork(double x, double y) {
    _targetPosition = Vector2(x, y);
    _interpolating = true;
  }
}
