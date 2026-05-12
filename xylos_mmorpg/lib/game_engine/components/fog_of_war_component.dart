/// FogOfWarComponent — canvas-based fog of war for Aethelgard ruins
/// Renders a dark overlay with a circular clear zone around the player.
library;

import 'dart:ui';
import 'package:flame/components.dart';

class FogOfWarComponent extends PositionComponent with HasGameRef {
  final int revealRadiusTiles;
  final int tileSize;

  Vector2 _playerPos = Vector2.zero();
  bool _enabled = true;

  FogOfWarComponent({
    this.revealRadiusTiles = 6,
    this.tileSize = 32,
  }) : super(priority: 100); // render above tilemap but below HUD

  void updatePlayerPosition(Vector2 pos) => _playerPos = pos;
  void setEnabled(bool v) => _enabled = v;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }

  @override
  void render(Canvas canvas) {
    if (!_enabled) return;
    super.render(canvas);

    final gameSize = gameRef.size;
    final camPos  = gameRef.camera.viewfinder.position;

    // Player position in screen space
    final screenCenter = gameSize / 2;
    final playerScreen = screenCenter + (_playerPos - camPos);

    final revealRadius = revealRadiusTiles * tileSize * gameRef.camera.viewfinder.zoom;

    // 1. Draw full fog
    final fogPaint = Paint()..color = const Color(0xCC000000);
    canvas.drawRect(Rect.fromLTWH(0, 0, gameSize.x, gameSize.y), fogPaint);

    // 2. Cut out circular reveal zone using blend mode
    final clearPaint = Paint()
      ..blendMode = BlendMode.clear;

    // Soft gradient edge for reveal circle
    final gradientPaint = Paint()
      ..blendMode = BlendMode.clear
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF000000), // fully clear center
          const Color(0x00000000), // fade to nothing at edge
        ],
        stops: const [0.6, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(playerScreen.x, playerScreen.y),
        radius: revealRadius,
      ));

    canvas.saveLayer(
      Rect.fromLTWH(0, 0, gameSize.x, gameSize.y),
      Paint(),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, gameSize.x, gameSize.y),
      fogPaint,
    );
    canvas.drawCircle(
      Offset(playerScreen.x, playerScreen.y),
      revealRadius,
      gradientPaint,
    );
    canvas.restore();
  }
}
