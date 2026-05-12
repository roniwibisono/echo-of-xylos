/// DamageNumberComponent — floating damage / heal number
library;

import 'package:flame/components.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart' show Color, Colors;

class DamageNumberComponent extends TextComponent with HasGameRef {
  final int damage;
  final bool isCrit;
  final bool isHeal;

  double _lifetime = 0;
  static const double _maxLifetime = 1.2;
  static const double _riseSpeed = 40.0;

  DamageNumberComponent({
    required this.damage,
    required Vector2 position,
    this.isCrit = false,
    this.isHeal = false,
  }) : super(
          text: isHeal ? '+$damage' : (isCrit ? '💥$damage!' : '$damage'),
          position: position,
          anchor: Anchor.center,
          textRenderer: TextPaint(
            style: TextStyle(
              fontSize: isCrit ? 20 : 14,
              fontWeight: FontWeight.w900,
              color: isHeal
                  ? const Color(0xFF4CD964)
                  : (isCrit
                      ? const Color(0xFFFF7A18)
                      : const Color(0xFFFF4D4F)),
              shadows: [
                Shadow(color: Colors.black, blurRadius: 4, offset: Offset(1, 1)),
              ],
            ),
          ),
        );

  @override
  void update(double dt) {
    super.update(dt);
    _lifetime += dt;
    position.y -= _riseSpeed * dt;
    opacity = 1 - (_lifetime / _maxLifetime);
    if (_lifetime >= _maxLifetime) removeFromParent();
  }
}

// ignore: non_constant_identifier_names
Offset Offset(double dx, double dy) => Offset(dx, dy);
