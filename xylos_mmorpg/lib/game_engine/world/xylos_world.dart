/// XylosWorld — loads the Tiled map and populates monsters
library;

import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:xylos_mmorpg/core/config/game_config.dart';
import 'package:xylos_mmorpg/game_engine/components/monster_component.dart';

class XylosWorld extends World with HasGameRef {
  final String mapAsset;          // e.g. 'aethelgard.tmx'
  final bool enableFog;

  TiledComponent? _tiledMap;
  final List<MonsterComponent> monsters = [];

  XylosWorld({
    this.mapAsset = 'world_xylos.tmx',
    this.enableFog = false,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadMap();
    _spawnDefaultMonsters();
  }

  Future<void> _loadMap() async {
    try {
      _tiledMap = await TiledComponent.load(
        mapAsset,
        Vector2.all(GameConfig.tileSize.toDouble()),
      );
      add(_tiledMap!);
    } catch (e) {
      // Map not present yet — show placeholder ground
      add(_PlaceholderGround());
    }
  }

  void _spawnDefaultMonsters() {
    // Placeholder spawn list — replace with Nakama-sourced data
    final spawnPoints = [
      (Vector2(200, 300), 'Ruin Shade',    1, 80,  12, 8,  10, 50),
      (Vector2(450, 200), 'Glitch Hound',  2, 120, 18, 10, 14, 80),
      (Vector2(600, 500), 'Iron Sentry',   3, 200, 25, 20, 8,  130),
      (Vector2(150, 600), 'Void Crawler',  2, 100, 15, 8,  16, 70),
      (Vector2(700, 350), 'Arcane Wraith', 4, 150, 22, 12, 20, 110),
    ];

    for (final (pos, name, lvl, hp, atk, def, agi, exp) in spawnPoints) {
      final monster = MonsterComponent(
        data: MonsterData(
          monsterId: 'mob_${name.replaceAll(' ', '_').toLowerCase()}',
          name: name,
          level: lvl,
          hp: hp, maxHp: hp,
          atk: atk, def: def, agi: agi,
          expReward: exp,
          spritePath: 'sprites/shared/monster_placeholder.png',
        ),
        position: pos,
      );
      monsters.add(monster);
      add(monster);
    }
  }

  /// Returns tile collision layers from Tiled for hitbox setup
  List<TileLayer> get collisionLayers {
    if (_tiledMap == null) return [];
    return _tiledMap!.tileMap.renderableLayers
        .whereType<TileLayer>()
        .where((l) => l.layer.name == 'Obstacle' || l.layer.name == 'collision')
        .toList();
  }

  Vector2 get worldSize {
    if (_tiledMap == null) return Vector2(1024, 1024);
    return Vector2(
      _tiledMap!.tileMap.map.width  * GameConfig.tileSize.toDouble(),
      _tiledMap!.tileMap.map.height * GameConfig.tileSize.toDouble(),
    );
  }
}

/// Temporary ground while no .tmx is present
class _PlaceholderGround extends PositionComponent with HasGameRef {
  @override
  void render(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 2048, 2048),
      Paint()..color = const Color(0xFF1A2030),
    );
    // Grid lines
    final gridPaint = Paint()
      ..color = const Color(0x22AABBCC)
      ..strokeWidth = 1;
    for (var x = 0; x < 2048; x += 32) {
      canvas.drawLine(Offset(x.toDouble(), 0), Offset(x.toDouble(), 2048), gridPaint);
    }
    for (var y = 0; y < 2048; y += 32) {
      canvas.drawLine(Offset(0, y.toDouble()), Offset(2048, y.toDouble()), gridPaint);
    }
  }
}

import 'dart:ui';
import 'dart:ui' show Canvas, Rect, Paint, Color, Offset;
