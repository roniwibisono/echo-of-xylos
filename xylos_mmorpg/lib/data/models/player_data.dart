/// PlayerData — complete player profile, synced with Nakama storage
library;

import 'dart:convert';
import 'base_stats.dart';

class Equipment {
  final String slot;   // head, body, hands, legs, feet, weapon, offhand
  final String? itemId;
  final String? itemName;

  const Equipment({required this.slot, this.itemId, this.itemName});

  factory Equipment.fromJson(Map<String, dynamic> j) => Equipment(
    slot: j['slot'] ?? '', itemId: j['item_id'], itemName: j['item_name'],
  );
  Map<String, dynamic> toJson() =>
      {'slot': slot, 'item_id': itemId, 'item_name': itemName};

  bool get isEmpty => itemId == null;
}

class PlayerData {
  // ── Identity ─────────────────────────────────────────────────
  final String playerId;
  final String username;
  final int    raceId;
  final String raceCode;
  final int?   genusId;
  final String? genusCode;
  final int    factionId;
  final String factionName;
  final String factionCurrencyName;
  final String factionCurrencyCode;

  // ── Class System ─────────────────────────────────────────────
  List<String> classHistory;
  bool hasChosenClass;
  String get currentClassId =>
      classHistory.isNotEmpty ? classHistory.last : 'base_warrior';

  // ── Progression ──────────────────────────────────────────────
  int level;
  int currentExp;
  int expToNextLevel;
  int powerRating;

  // ── Stats ────────────────────────────────────────────────────
  int currentHp;
  int maxHp;
  int currentMp;
  int maxMp;
  BaseStats baseStats;

  // ── Skills ───────────────────────────────────────────────────
  final String passiveSkillId;
  final String activeSkillId;
  final String? genusPassiveSkillId;
  final String? genusActiveSkillId;
  List<String> learnedSkillIds;

  // ── Currency ─────────────────────────────────────────────────
  int factionCredits;
  int universalCredits;

  // ── Inventory & Equipment ────────────────────────────────────
  List<String> inventoryItemIds;
  Map<String, Equipment> equipped; // slot -> Equipment

  // ── Location ─────────────────────────────────────────────────
  String currentRegionId;
  String currentRegionName;
  double worldX;
  double worldY;

  // ── Timestamps ───────────────────────────────────────────────
  DateTime createdAt;
  DateTime lastOnline;
  DateTime lastSyncAt;

  // ── Quest ────────────────────────────────────────────────────
  List<String> completedQuestIds;
  Map<String, int> activeQuestProgress;

  PlayerData({
    required this.playerId,
    required this.username,
    required this.raceId,
    required this.raceCode,
    this.genusId,
    this.genusCode,
    required this.factionId,
    required this.factionName,
    this.factionCurrencyName = 'Credits',
    this.factionCurrencyCode = 'CR',
    this.classHistory = const [],
    this.hasChosenClass = false,
    this.level = 1,
    this.currentExp = 0,
    this.expToNextLevel = 100,
    this.powerRating = 0,
    required this.currentHp,
    required this.maxHp,
    required this.currentMp,
    required this.maxMp,
    required this.baseStats,
    required this.passiveSkillId,
    required this.activeSkillId,
    this.genusPassiveSkillId,
    this.genusActiveSkillId,
    this.learnedSkillIds = const [],
    this.factionCredits = 100,
    this.universalCredits = 0,
    this.inventoryItemIds = const [],
    Map<String, Equipment>? equipped,
    this.currentRegionId = 'NEXUS_CORE',
    this.currentRegionName = 'Nexus Core',
    this.worldX = 0,
    this.worldY = 0,
    DateTime? createdAt,
    DateTime? lastOnline,
    DateTime? lastSyncAt,
    this.completedQuestIds = const [],
    this.activeQuestProgress = const {},
  })  : equipped = equipped ?? {},
        createdAt = createdAt ?? DateTime.now(),
        lastOnline = lastOnline ?? DateTime.now(),
        lastSyncAt = lastSyncAt ?? DateTime.now();

  // ── Factory from character creation ──────────────────────────
  factory PlayerData.fromCharacterCreation({
    required String playerId,
    required String username,
    required int raceId,
    required String raceCode,
    int? genusId,
    String? genusCode,
    required int factionId,
    required String factionName,
    required BaseStats baseStats,
    required String passiveSkillId,
    required String activeSkillId,
    String? genusPassiveSkillId,
    String? genusActiveSkillId,
    String startingRegionId = 'NEXUS_CORE',
    String startingRegionName = 'Nexus Core',
    String factionCurrencyName = 'Credits',
    String factionCurrencyCode = 'CR',
  }) {
    return PlayerData(
      playerId: playerId,
      username: username,
      raceId: raceId,
      raceCode: raceCode,
      genusId: genusId,
      genusCode: genusCode,
      factionId: factionId,
      factionName: factionName,
      factionCurrencyName: factionCurrencyName,
      factionCurrencyCode: factionCurrencyCode,
      currentHp: baseStats.hp,
      maxHp: baseStats.hp,
      currentMp: baseStats.mp,
      maxMp: baseStats.mp,
      baseStats: baseStats,
      passiveSkillId: passiveSkillId,
      activeSkillId: activeSkillId,
      genusPassiveSkillId: genusPassiveSkillId,
      genusActiveSkillId: genusActiveSkillId,
      learnedSkillIds: [passiveSkillId, activeSkillId],
      factionCredits: 100,
      currentRegionId: startingRegionId,
      currentRegionName: startingRegionName,
    );
  }

  // ── JSON ─────────────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'player_id': playerId,
    'username': username,
    'race_id': raceId,
    'race_code': raceCode,
    'genus_id': genusId,
    'genus_code': genusCode,
    'faction_id': factionId,
    'faction_name': factionName,
    'faction_currency_name': factionCurrencyName,
    'faction_currency_code': factionCurrencyCode,
    'class_history': classHistory,
    'has_chosen_class': hasChosenClass,
    'level': level,
    'current_exp': currentExp,
    'exp_to_next_level': expToNextLevel,
    'power_rating': powerRating,
    'current_hp': currentHp,
    'max_hp': maxHp,
    'current_mp': currentMp,
    'max_mp': maxMp,
    'base_stats': baseStats.toJson(),
    'passive_skill_id': passiveSkillId,
    'active_skill_id': activeSkillId,
    'genus_passive_skill_id': genusPassiveSkillId,
    'genus_active_skill_id': genusActiveSkillId,
    'learned_skill_ids': learnedSkillIds,
    'faction_credits': factionCredits,
    'universal_credits': universalCredits,
    'inventory_item_ids': inventoryItemIds,
    'equipped': equipped.map((k, v) => MapEntry(k, v.toJson())),
    'current_region_id': currentRegionId,
    'current_region_name': currentRegionName,
    'world_x': worldX,
    'world_y': worldY,
    'created_at': createdAt.toIso8601String(),
    'last_online': lastOnline.toIso8601String(),
    'last_sync_at': lastSyncAt.toIso8601String(),
    'completed_quest_ids': completedQuestIds,
    'active_quest_progress': activeQuestProgress,
  };

  factory PlayerData.fromJson(Map<String, dynamic> j) {
    final equippedRaw = j['equipped'] as Map<String, dynamic>? ?? {};
    return PlayerData(
      playerId: j['player_id'] ?? '',
      username: j['username'] ?? '',
      raceId: j['race_id'] ?? 0,
      raceCode: j['race_code'] ?? '',
      genusId: j['genus_id'],
      genusCode: j['genus_code'],
      factionId: j['faction_id'] ?? 0,
      factionName: j['faction_name'] ?? '',
      factionCurrencyName: j['faction_currency_name'] ?? 'Credits',
      factionCurrencyCode: j['faction_currency_code'] ?? 'CR',
      classHistory: List<String>.from(j['class_history'] ?? []),
      hasChosenClass: j['has_chosen_class'] ?? false,
      level: j['level'] ?? 1,
      currentExp: j['current_exp'] ?? 0,
      expToNextLevel: j['exp_to_next_level'] ?? 100,
      powerRating: j['power_rating'] ?? 0,
      currentHp: j['current_hp'] ?? 100,
      maxHp: j['max_hp'] ?? 100,
      currentMp: j['current_mp'] ?? 50,
      maxMp: j['max_mp'] ?? 50,
      baseStats: BaseStats.fromJson(j['base_stats'] ?? {}),
      passiveSkillId: j['passive_skill_id'] ?? '',
      activeSkillId: j['active_skill_id'] ?? '',
      genusPassiveSkillId: j['genus_passive_skill_id'],
      genusActiveSkillId: j['genus_active_skill_id'],
      learnedSkillIds: List<String>.from(j['learned_skill_ids'] ?? []),
      factionCredits: j['faction_credits'] ?? 0,
      universalCredits: j['universal_credits'] ?? 0,
      inventoryItemIds: List<String>.from(j['inventory_item_ids'] ?? []),
      equipped: equippedRaw.map((k, v) =>
          MapEntry(k, Equipment.fromJson(v as Map<String, dynamic>))),
      currentRegionId: j['current_region_id'] ?? 'NEXUS_CORE',
      currentRegionName: j['current_region_name'] ?? 'Nexus Core',
      worldX: (j['world_x'] as num?)?.toDouble() ?? 0,
      worldY: (j['world_y'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse(j['created_at'] ?? '') ?? DateTime.now(),
      lastOnline: DateTime.tryParse(j['last_online'] ?? '') ?? DateTime.now(),
      lastSyncAt: DateTime.tryParse(j['last_sync_at'] ?? '') ?? DateTime.now(),
      completedQuestIds: List<String>.from(j['completed_quest_ids'] ?? []),
      activeQuestProgress: Map<String, int>.from(j['active_quest_progress'] ?? {}),
    );
  }

  String toJsonString() => jsonEncode(toJson());
  factory PlayerData.fromJsonString(String s) =>
      PlayerData.fromJson(jsonDecode(s));

  double get hpPercent => maxHp > 0 ? currentHp / maxHp : 0;
  double get mpPercent => maxMp > 0 ? currentMp / maxMp : 0;
  double get expPercent => expToNextLevel > 0 ? currentExp / expToNextLevel : 0;
  bool   get isAlive   => currentHp > 0;
}
