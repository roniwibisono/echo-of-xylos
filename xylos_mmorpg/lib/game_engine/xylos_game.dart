/// XylosGame — main FlameGame entry point
/// Hosts the world, player, camera, fog-of-war, and real-time sync.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flame/camera.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart' show BuildContext;

import 'package:xylos_mmorpg/core/config/game_config.dart';
import 'package:xylos_mmorpg/core/services/nakama_service.dart';
import 'package:xylos_mmorpg/data/models/player_data.dart';
import 'package:xylos_mmorpg/game_engine/components/fog_of_war_component.dart';
import 'package:xylos_mmorpg/game_engine/components/player_component.dart';
import 'package:xylos_mmorpg/game_engine/components/remote_player_component.dart';
import 'package:xylos_mmorpg/game_engine/components/monster_component.dart';
import 'package:xylos_mmorpg/game_engine/combat/combat_engine.dart';
import 'package:xylos_mmorpg/game_engine/world/xylos_world.dart';

// ── Op-codes for Nakama match state ─────────────────────────────
const int kOpMove      = 1;
const int kOpCombat    = 2;
const int kOpChat      = 3;
const int kOpSync      = 4;

class XylosGame extends FlameGame
    with HasKeyboardHandlerComponents {

  final PlayerData playerData;
  final bool enableFog;
  final String mapAsset;

  late PlayerComponent _player;
  late XylosWorld _world;
  late FogOfWarComponent _fog;
  late CameraComponent _cam;

  final CombatEngine _combatEngine = CombatEngine();
  final Map<String, RemotePlayerComponent> _remotePlayers = {};

  String? _matchId;
  StreamSubscription? _matchSub;
  StreamSubscription? _presenceSub;

  double _syncTimer = 0;

  // Callbacks for Flutter UI
  void Function(int hp, int maxHp, int mp, int maxMp)? onStatsUpdate;
  void Function(int damage, bool isCrit)? onCombatEvent;

  XylosGame({
    required this.playerData,
    this.enableFog = false,
    this.mapAsset = 'world_xylos.tmx',
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // ── World ────────────────────────────────────────────────
    _world = XylosWorld(mapAsset: mapAsset, enableFog: enableFog);
    await _world.onLoad();

    // ── Player ───────────────────────────────────────────────
    _player = PlayerComponent(
      playerData: playerData,
      position: Vector2(
        playerData.worldX > 0 ? playerData.worldX : 512,
        playerData.worldY > 0 ? playerData.worldY : 512,
      ),
    );
    _player.onMonsterContact = _onMonsterContact;
    _player.onPositionUpdate = _onPlayerMoved;
    _world.add(_player);

    // ── Camera — smooth follow ────────────────────────────────
    _cam = CameraComponent.withFixedResolution(
      width: 320, height: 240,
      world: _world,
    );
    _cam.viewfinder.zoom = GameConfig.cameraZoom;
    _cam.follow(_player, maxSpeed: 200);

    // ── Fog of War (for Aethelgard map) ──────────────────────
    _fog = FogOfWarComponent(
      revealRadiusTiles: GameConfig.fogRadius,
      tileSize: GameConfig.tileSize,
    );
    _fog.setEnabled(enableFog);

    await addAll([_world, _cam]);
    _cam.viewport.add(_fog);

    // ── Monster awareness: alert monsters to player ───────────
    _setupMonsterDetection();

    // ── Nakama real-time ──────────────────────────────────────
    _connectToMatch();
  }

  // ── Monster detection ────────────────────────────────────────
  void _setupMonsterDetection() {
    for (final monster in _world.monsters) {
      monster.onPlayerContact = (m) => _engageCombat(m);
    }
  }

  // ── Combat ───────────────────────────────────────────────────
  void _onMonsterContact(String monsterId) {
    final monster = _world.monsters.firstWhere(
      (m) => m.data.monsterId == monsterId,
      orElse: () => _world.monsters.first,
    );
    _engageCombat(monster);
  }

  void _engageCombat(MonsterComponent monster) {
    if (!monster.data.hp.isNaN && monster.state == MonsterState.dead) return;

    final attacker = Combatant.fromBaseStats(
      id: playerData.playerId,
      name: playerData.username,
      isPlayer: true,
      level: playerData.level,
      stats: playerData.baseStats,
      skillIds: playerData.learnedSkillIds,
    );

    final defender = Combatant(
      id: monster.data.monsterId,
      name: monster.data.name,
      isPlayer: false,
      level: monster.data.level,
      currentHp: monster.data.hp, maxHp: monster.data.maxHp,
      currentMp: 0, maxMp: 0,
      atk: monster.data.atk, def: monster.data.def,
      agi: monster.data.agi, per: 10,
    );

    final result = _combatEngine.resolveAttack(
      attacker: attacker,
      defender: defender,
      raceCode: playerData.raceCode,
    );

    if (result.type == ResultType.hit || result.type == ResultType.critical) {
      _player.showDamage(result.damage, isCrit: result.isCrit);
      monster.takeDamage(result.damage, isCrit: result.isCrit);
      onCombatEvent?.call(result.damage, result.isCrit);

      if (!defender.isAlive) {
        monster.die();
        final expGain = _combatEngine.calculateExpReward(
          monster.data.level, playerData.level,
        );
        playerData.currentExp += expGain;
      }
    }
  }

  // ── Position sync ─────────────────────────────────────────────
  void _onPlayerMoved(Vector2 pos) {
    playerData.worldX = pos.x;
    playerData.worldY = pos.y;
    _fog.updatePlayerPosition(pos);

    // Alert nearby monsters
    for (final monster in _world.monsters) {
      if ((monster.position - pos).length < MonsterComponent.detectionRadius) {
        monster.alertToPlayer(_player);
      }
    }
  }

  // ── Nakama match ─────────────────────────────────────────────
  Future<void> _connectToMatch() async {
    final nakama = NakamaService.instance;
    if (!nakama.isConnected) return;

    try {
      final match = await nakama.createOrJoinMatch();
      _matchId = match.matchId;

      _matchSub = nakama.matchDataStream.listen(_onMatchData);
      _presenceSub = nakama.presenceStream.listen(_onPresence);
    } catch (_) {}
  }

  void _onMatchData(dynamic data) {
    try {
      final opCode = (data.opCode as int?) ?? 0;
      final raw = utf8.decode(data.data as List<int>);
      final payload = jsonDecode(raw) as Map<String, dynamic>;

      switch (opCode) {
        case kOpMove:
          _handleRemoteMove(payload);
          break;
        case kOpCombat:
          // Handle remote combat broadcast
          break;
      }
    } catch (_) {}
  }

  void _handleRemoteMove(Map<String, dynamic> payload) {
    final userId    = payload['uid'] as String? ?? '';
    final x         = (payload['x'] as num?)?.toDouble() ?? 0;
    final y         = (payload['y'] as num?)?.toDouble() ?? 0;
    final raceCode  = payload['race'] as String? ?? 'SOLAN';
    final username  = payload['name'] as String? ?? 'Player';
    final factionId = (payload['faction'] as num?)?.toInt() ?? 1;

    if (userId == playerData.playerId) return;

    if (_remotePlayers.containsKey(userId)) {
      _remotePlayers[userId]!.updateFromNetwork(x, y);
    } else {
      final remote = RemotePlayerComponent(
        userId: userId,
        username: username,
        raceCode: raceCode,
        factionId: factionId,
        position: Vector2(x, y),
      );
      _remotePlayers[userId] = remote;
      _world.add(remote);
    }
  }

  void _onPresence(dynamic event) {
    // Remove disconnected players
    for (final leave in (event.leaves ?? [])) {
      final uid = leave.userId as String? ?? '';
      _remotePlayers.remove(uid)?.removeFromParent();
    }
  }

  // ── Periodic position broadcast ──────────────────────────────
  @override
  void update(double dt) {
    super.update(dt);
    _syncTimer += dt;
    if (_syncTimer >= GameConfig.syncInterval.inMilliseconds / 1000) {
      _syncTimer = 0;
      _broadcastPosition();
    }
  }

  void _broadcastPosition() {
    if (_matchId == null) return;
    NakamaService.instance.sendMatchState(
      matchId: _matchId!,
      opCode: kOpMove,
      data: {
        'uid': playerData.playerId,
        'x': playerData.worldX,
        'y': playerData.worldY,
        'race': playerData.raceCode,
        'name': playerData.username,
        'faction': playerData.factionId,
      },
    );
  }

  // ── Joystick input from Flutter overlay ──────────────────────
  void onJoystickMove(Offset delta) {
    _player.onJoystickMoved(Vector2(delta.dx, delta.dy));
  }

  void onJoystickRelease() {
    _player.onJoystickReleased();
  }

  // ── Cleanup ──────────────────────────────────────────────────
  @override
  void onRemove() {
    _matchSub?.cancel();
    _presenceSub?.cancel();
    if (_matchId != null) {
      NakamaService.instance.leaveMatch(_matchId!);
    }
    super.onRemove();
  }
}

// Shim imports for Vector2 when used as Offset
import 'package:flame/components.dart' show Vector2;
import 'package:flutter/material.dart' show Offset;
