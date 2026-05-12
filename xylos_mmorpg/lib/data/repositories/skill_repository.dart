/// SkillRepository — in-memory skill definitions
library;

import 'package:xylos_mmorpg/data/models/skill.dart';

class SkillRepository {
  final Map<String, Skill> _skills = {};
  bool _loaded = false;

  Skill? getSkill(String id) {
    if (!_loaded) _load();
    return _skills[id];
  }

  List<Skill> getSkillsForIds(List<String> ids) {
    if (!_loaded) _load();
    return ids.map((id) => _skills[id]).whereType<Skill>().toList();
  }

  void _load() {
    final defs = [
      // ── Solan ──────────────────────────────────────────────
      Skill(skillId: 'solan_resilience', name: 'Resilience', type: 'passive',
          description: 'Recover 5% max HP at the start of each turn.',
          effects: [SkillEffect(type: 'regen_hp', target: 'self', scale: 0.05)]),
      Skill(skillId: 'solan_rally', name: 'Rally', type: 'active', mpCost: 20,
          description: 'Boost party ATK by 20% for 2 turns.',
          effects: [SkillEffect(type: 'buff_atk', target: 'party', scale: 0.2, duration: 2)]),
      // ── Progenoi ───────────────────────────────────────────
      Skill(skillId: 'progenoi_resonance', name: 'Psionic Resonance', type: 'passive',
          description: 'PER increases MP regen by 1 per PER point.',
          effects: [SkillEffect(type: 'mp_regen_per', target: 'self', scale: 1.0)]),
      Skill(skillId: 'progenoi_warp', name: 'Mind Warp', type: 'active', mpCost: 35, cooldown: 2,
          description: 'Deals 150% ATK psionic damage and silences target for 1 turn.',
          effects: [
            SkillEffect(type: 'damage', target: 'enemy', scale: 1.5),
            SkillEffect(type: 'debuff_silence', target: 'enemy', duration: 1),
          ]),
      // ── Drakonid ──────────────────────────────────────────
      Skill(skillId: 'drakonid_scales', name: 'Tempered Scales', type: 'passive',
          description: 'Reduce all incoming physical damage by 10%.',
          effects: [SkillEffect(type: 'dmg_reduction_phys', target: 'self', scale: 0.1)]),
      Skill(skillId: 'drakonid_inferno', name: 'Inferno Breath', type: 'active', mpCost: 30, cooldown: 3,
          description: 'Deals 200% ATK fire damage to all enemies.',
          effects: [SkillEffect(type: 'damage_aoe', target: 'all_enemies', scale: 2.0)]),
      // ── Nordari ───────────────────────────────────────────
      Skill(skillId: 'nordari_endurance', name: 'Iron Endurance', type: 'passive',
          description: 'HP regeneration +15% when below 50% HP.',
          effects: [SkillEffect(type: 'regen_hp_low', target: 'self', scale: 0.15)]),
      Skill(skillId: 'nordari_berserker', name: 'Berserker Charge', type: 'active', mpCost: 25,
          description: 'Deal 180% ATK damage with +30% crit chance.',
          effects: [SkillEffect(type: 'damage_crit', target: 'enemy', scale: 1.8)]),
      // ── Felyne ────────────────────────────────────────────
      Skill(skillId: 'felyne_shadowstep', name: 'Shadow Step', type: 'passive',
          description: 'Evasion +15% based on AGI.',
          effects: [SkillEffect(type: 'evasion_bonus', target: 'self', scale: 0.15)]),
      Skill(skillId: 'felyne_claw', name: 'Raking Claws', type: 'active', mpCost: 15,
          description: 'Deal 3 hits of 60% ATK each with bleed effect.',
          effects: [
            SkillEffect(type: 'damage_multi', target: 'enemy', scale: 0.6, flatValue: 3),
            SkillEffect(type: 'debuff_bleed', target: 'enemy', duration: 2),
          ]),
      // ── Machinae ──────────────────────────────────────────
      Skill(skillId: 'machinae_overclock', name: 'Overclock', type: 'passive',
          description: 'AGI +20% but MP regen reduced by 5.',
          effects: [SkillEffect(type: 'buff_agi', target: 'self', scale: 0.2)]),
      Skill(skillId: 'machinae_railgun', name: 'Railgun Burst', type: 'active', mpCost: 40, cooldown: 2,
          description: 'Pierce through DEF — deals 160% pure damage.',
          effects: [SkillEffect(type: 'damage_pierce', target: 'enemy', scale: 1.6)]),
      // ── Luminary ──────────────────────────────────────────
      Skill(skillId: 'luminary_aura', name: 'Crystal Aura', type: 'passive',
          description: 'Party members within range gain +10 DEF.',
          effects: [SkillEffect(type: 'buff_def_party', target: 'party', flatValue: 10)]),
      Skill(skillId: 'luminary_radiance', name: 'Holy Radiance', type: 'active', mpCost: 30,
          description: 'Heal all party members for 80% PER as HP.',
          effects: [SkillEffect(type: 'heal_party', target: 'party', scale: 0.8)]),
    ];
    for (final s in defs) { _skills[s.skillId] = s; }
    _loaded = true;
  }

  Future<void> loadSkills() async => _load();
}
