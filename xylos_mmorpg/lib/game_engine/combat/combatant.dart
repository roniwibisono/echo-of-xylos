/// Combatant — runtime entity in battle (player or monster)
library;

import 'package:xylos_mmorpg/data/models/base_stats.dart';

enum StatusEffectType { buff, debuff, dot, hot }

class StatusEffect {
  final String id;
  final String name;
  final StatusEffectType type;
  final double periodicScale;
  int remainingTurns;

  StatusEffect({
    required this.id,
    required this.name,
    required this.type,
    this.periodicScale = 0,
    this.remainingTurns = 1,
  });

  bool get isExpired => remainingTurns <= 0;
  void tick() => remainingTurns--;
}

class Combatant {
  final String id;
  final String name;
  final bool isPlayer;
  final int level;

  int currentHp;
  int maxHp;
  int currentMp;
  int maxMp;
  int atk;
  int def;
  int agi;
  int per;

  int shield = 0;
  List<String> skillIds;
  List<StatusEffect> statusEffects;

  bool isDefeated = false;
  bool isDefending = false;
  int  lastDamageTaken = 0;
  bool hasActedThisTurn = false;

  Combatant? redirectDamageTo;
  bool nextAttackGuaranteedCrit = false;

  Combatant({
    required this.id,
    required this.name,
    required this.isPlayer,
    required this.level,
    required this.currentHp,
    required this.maxHp,
    required this.currentMp,
    required this.maxMp,
    required this.atk,
    required this.def,
    required this.agi,
    required this.per,
    this.skillIds = const [],
    List<StatusEffect>? statusEffects,
  }) : statusEffects = statusEffects ?? [];

  // ── Effective stats (after buffs/debuffs) ────────────────────
  int get effectiveAtk {
    double m = 1.0;
    for (final e in statusEffects) {
      if (e.id.contains('buff_atk'))  m += e.periodicScale;
      if (e.id.contains('debuff_atk')) m -= e.periodicScale;
    }
    return (atk * m).round();
  }

  int get effectiveDef {
    double m = 1.0;
    for (final e in statusEffects) {
      if (e.id.contains('buff_def'))  m += e.periodicScale;
      if (e.id.contains('debuff_def')) m -= e.periodicScale;
    }
    int base = (def * m).round();
    return isDefending ? (base * 1.5).round() : base;
  }

  int get effectiveAgi {
    double m = 1.0;
    for (final e in statusEffects) {
      if (e.id.contains('buff_agi'))  m += e.periodicScale;
      if (e.id.contains('debuff_agi')) m -= e.periodicScale;
    }
    return (agi * m).round();
  }

  bool get isAlive => currentHp > 0 && !isDefeated;
  double get hpPercent => maxHp > 0 ? currentHp / maxHp : 0;

  void applyDamage(int dmg) {
    // Absorb shield first
    if (shield > 0) {
      final absorbed = dmg.clamp(0, shield);
      shield -= absorbed;
      dmg -= absorbed;
    }
    currentHp = (currentHp - dmg).clamp(0, maxHp);
    lastDamageTaken = dmg;
    if (currentHp <= 0) isDefeated = true;
  }

  void applyHeal(int amount) {
    currentHp = (currentHp + amount).clamp(0, maxHp);
  }

  void addStatus(StatusEffect effect) {
    // Replace existing same-id effect
    statusEffects.removeWhere((e) => e.id == effect.id);
    statusEffects.add(effect);
  }

  void tickStatusEffects() {
    for (final e in statusEffects) {
      e.tick();
    }
    statusEffects.removeWhere((e) => e.isExpired);
  }

  bool hasStatus(String id) => statusEffects.any((e) => e.id == id);

  factory Combatant.fromBaseStats({
    required String id,
    required String name,
    required bool isPlayer,
    required int level,
    required BaseStats stats,
    List<String> skillIds = const [],
  }) =>
      Combatant(
        id: id, name: name, isPlayer: isPlayer, level: level,
        currentHp: stats.hp, maxHp: stats.hp,
        currentMp: stats.mp, maxMp: stats.mp,
        atk: stats.atk, def: stats.def, agi: stats.agi, per: stats.per,
        skillIds: skillIds,
      );
}
