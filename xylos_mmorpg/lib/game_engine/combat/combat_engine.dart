/// CombatEngine — turn-based combat resolver
/// Formula: Total_Damage = (Base_Atk × Ras_Modifier) - (Target_Def × 0.5)
library;

import 'dart:math';
import 'package:xylos_mmorpg/core/config/game_config.dart';
import 'combatant.dart';

enum ResultType { hit, miss, dodged, critical, blocked }

class AttackResult {
  final ResultType type;
  final int damage;
  final bool isCrit;
  final String? statusApplied;

  const AttackResult({
    required this.type,
    required this.damage,
    this.isCrit = false,
    this.statusApplied,
  });
}

class CombatEngine {
  final Random _rng;
  CombatEngine([Random? rng]) : _rng = rng ?? Random();

  // ── Turn order: AGI + random(0-20) ──────────────────────────
  List<Combatant> determineTurnOrder(List<Combatant> combatants) {
    final alive = combatants.where((c) => c.isAlive).toList();
    alive.sort((a, b) {
      final scoreA = a.effectiveAgi + _rng.nextInt(21);
      final scoreB = b.effectiveAgi + _rng.nextInt(21);
      return scoreB.compareTo(scoreA);
    });
    return alive;
  }

  // ── Main attack resolution ───────────────────────────────────
  AttackResult resolveAttack({
    required Combatant attacker,
    required Combatant defender,
    double skillScaling = 1.0,
    int skillFlat = 0,
    String raceCode = 'SOLAN',
    bool forceCrit = false,
    int? baseDamageOverride,
  }) {
    // Redirect check
    if (defender.redirectDamageTo != null && defender.redirectDamageTo!.isAlive) {
      defender = defender.redirectDamageTo!;
    }

    // Hit chance
    final hitChance = _calcHitChance(attacker, defender);
    if (_rng.nextDouble() * 100 > hitChance) {
      return const AttackResult(type: ResultType.miss, damage: 0);
    }

    // Dodge check
    final dodgeChance = _calcDodgeChance(attacker, defender);
    if (_rng.nextDouble() * 100 < dodgeChance) {
      return const AttackResult(type: ResultType.dodged, damage: 0);
    }

    // Base damage using game formula
    final raceModifier = GameConfig.getRaceModifier(raceCode);
    int baseDmg = baseDamageOverride ??
        skillFlat + (attacker.effectiveAtk * skillScaling).round();

    // Apply race modifier
    final rawDmg = GameConfig.calcDamage(
      baseAtk: baseDmg,
      raceModifier: raceModifier,
      targetDef: defender.effectiveDef,
    );

    // Crit check
    final critChance = 5.0 + (attacker.per * 0.1);
    final isCrit = forceCrit || attacker.nextAttackGuaranteedCrit ||
        (_rng.nextDouble() * 100 < critChance);
    final finalDmg = isCrit ? (rawDmg * 1.5).round() : rawDmg.round();

    attacker.nextAttackGuaranteedCrit = false;
    defender.applyDamage(finalDmg);

    return AttackResult(
      type: isCrit ? ResultType.critical : ResultType.hit,
      damage: finalDmg,
      isCrit: isCrit,
    );
  }

  // ── Skill damage (AOE) ───────────────────────────────────────
  List<AttackResult> resolveSkillAoe({
    required Combatant attacker,
    required List<Combatant> targets,
    double skillScaling = 1.0,
    String raceCode = 'SOLAN',
  }) {
    return targets
        .where((t) => t.isAlive)
        .map((t) => resolveAttack(
              attacker: attacker,
              defender: t,
              skillScaling: skillScaling,
              raceCode: raceCode,
            ))
        .toList();
  }

  // ── Healing ──────────────────────────────────────────────────
  int resolveHeal({
    required Combatant healer,
    required Combatant target,
    double scale = 0.8,
  }) {
    final amount = (healer.per * scale).round().clamp(1, 9999);
    target.applyHeal(amount);
    return amount;
  }

  // ── Private helpers ──────────────────────────────────────────
  double _calcHitChance(Combatant atk, Combatant def) {
    final base = 85.0 + (atk.effectiveAgi - def.effectiveAgi) * 0.5;
    return base.clamp(30.0, 99.0);
  }

  double _calcDodgeChance(Combatant atk, Combatant def) {
    final base = 5.0 + (def.effectiveAgi - atk.effectiveAgi) * 0.3;
    return base.clamp(0.0, 50.0);
  }

  // ── EXP & rewards ────────────────────────────────────────────
  int calculateExpReward(int monsterLevel, int playerLevel) {
    final diff = monsterLevel - playerLevel;
    final base = monsterLevel * 10;
    final bonus = (diff > 0) ? (diff * 5) : 0;
    return GameConfig.applyExp(base + bonus);
  }
}
