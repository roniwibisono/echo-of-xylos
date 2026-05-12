/// RaceRepository — loads race data (hardcoded lore + Nakama CDN)
library;

import 'package:xylos_mmorpg/data/models/race.dart';
import 'package:xylos_mmorpg/data/models/base_stats.dart';
import 'package:xylos_mmorpg/data/models/skill.dart';

class RaceRepository {
  final List<Race> _races = [];
  bool _loaded = false;

  List<Race> get races {
    if (!_loaded) _loadDefaults();
    return List.unmodifiable(_races);
  }

  Race? getRaceByCode(String code) {
    if (!_loaded) _loadDefaults();
    try {
      return _races.firstWhere((r) => r.code == code.toUpperCase());
    } catch (_) {
      return null;
    }
  }

  Race? getRaceById(int id) {
    if (!_loaded) _loadDefaults();
    try {
      return _races.firstWhere((r) => r.raceId == id);
    } catch (_) {
      return null;
    }
  }

  void _loadDefaults() {
    _races.addAll([
      Race(
        raceId: 1, code: 'SOLAN', name: 'Solan Human',
        briefBackgroundStory:
            'Survivors of the Collapse, Solan Humans rebuilt civilization in the shadow of Xylos ruins. '
            'Adaptable and versatile, they form the backbone of every faction.',
        placeOfOrigin: 'Nexus Core',
        baseStats: const BaseStats(hp: 120, mp: 60, atk: 25, def: 20, agi: 22, per: 18),
        passiveSkill: const SkillReference(skillId: 'solan_resilience', name: 'Resilience'),
        activeSkill: const SkillReference(skillId: 'solan_rally', name: 'Rally'),
        spritePath: 'sprites/solan/',
        spriteFrameWidth: 32, spriteFrameHeight: 32,
      ),
      Race(
        raceId: 2, code: 'PROGENOI', name: 'Progenoi',
        briefBackgroundStory:
            'Ancient engineered humanoids, the Progenoi wield psionic abilities beyond normal comprehension. '
            'Their genus variants each carry unique mutations.',
        placeOfOrigin: 'The Cradle',
        baseStats: const BaseStats(hp: 90, mp: 120, atk: 20, def: 15, agi: 25, per: 30),
        passiveSkill: const SkillReference(skillId: 'progenoi_resonance', name: 'Psionic Resonance'),
        activeSkill: const SkillReference(skillId: 'progenoi_warp', name: 'Mind Warp'),
        spritePath: 'sprites/progenoi/',
        spriteFrameWidth: 32, spriteFrameHeight: 32,
      ),
      Race(
        raceId: 3, code: 'DRAKONID', name: 'Drakonid',
        briefBackgroundStory:
            'Descendants of engineered draconic soldiers, the Drakonid are the most feared warriors in Xylos. '
            'Their scales deflect blades and their rage burns like plasma.',
        placeOfOrigin: 'Bastion Core',
        baseStats: const BaseStats(hp: 150, mp: 40, atk: 40, def: 35, agi: 14, per: 12),
        passiveSkill: const SkillReference(skillId: 'drakonid_scales', name: 'Tempered Scales'),
        activeSkill: const SkillReference(skillId: 'drakonid_inferno', name: 'Inferno Breath'),
        spritePath: 'sprites/drakonid/',
        spriteFrameWidth: 32, spriteFrameHeight: 32,
      ),
      Race(
        raceId: 4, code: 'NORDARI', name: 'Nordari',
        briefBackgroundStory:
            'Mountain-born warriors of the frozen wastes, the Nordari combine brutal strength with survivalist cunning.',
        placeOfOrigin: 'Fortress Kaelen',
        baseStats: const BaseStats(hp: 140, mp: 50, atk: 35, def: 30, agi: 16, per: 15),
        passiveSkill: const SkillReference(skillId: 'nordari_endurance', name: 'Iron Endurance'),
        activeSkill: const SkillReference(skillId: 'nordari_berserker', name: 'Berserker Charge'),
        spritePath: 'sprites/nordari/',
        spriteFrameWidth: 32, spriteFrameHeight: 32,
      ),
      Race(
        raceId: 5, code: 'FELYNE', name: 'Felyne',
        briefBackgroundStory:
            'Cat-kin traders and smugglers, the Felyne thrive in the grey markets of Port Meridian. '
            'Lightning reflexes and silver tongues make them exceptional scouts.',
        placeOfOrigin: 'Port Meridian',
        baseStats: const BaseStats(hp: 80, mp: 70, atk: 22, def: 15, agi: 40, per: 28),
        passiveSkill: const SkillReference(skillId: 'felyne_shadowstep', name: 'Shadow Step'),
        activeSkill: const SkillReference(skillId: 'felyne_claw', name: 'Raking Claws'),
        spritePath: 'sprites/felyne/',
        spriteFrameWidth: 32, spriteFrameHeight: 32,
      ),
      Race(
        raceId: 6, code: 'MACHINAE', name: 'Machinae',
        briefBackgroundStory:
            'Cybernetically augmented humans who merged with OmniCorp technology. '
            'Half flesh, half machine — cold logic drives their every move.',
        placeOfOrigin: 'The Spire',
        baseStats: const BaseStats(hp: 100, mp: 80, atk: 30, def: 28, agi: 20, per: 22),
        passiveSkill: const SkillReference(skillId: 'machinae_overclock', name: 'Overclock'),
        activeSkill: const SkillReference(skillId: 'machinae_railgun', name: 'Railgun Burst'),
        spritePath: 'sprites/shared/',
        spriteFrameWidth: 32, spriteFrameHeight: 32,
      ),
      Race(
        raceId: 7, code: 'LUMINARY', name: 'Luminary',
        briefBackgroundStory:
            'Children of the Shard who absorbed crystalline energy from Aethelgard. '
            'They glow with inner light and channel ancient healing powers.',
        placeOfOrigin: 'Sanctum',
        baseStats: const BaseStats(hp: 95, mp: 110, atk: 18, def: 18, agi: 22, per: 35),
        passiveSkill: const SkillReference(skillId: 'luminary_aura', name: 'Crystal Aura'),
        activeSkill: const SkillReference(skillId: 'luminary_radiance', name: 'Holy Radiance'),
        spritePath: 'sprites/shared/',
        spriteFrameWidth: 32, spriteFrameHeight: 32,
      ),
    ]);
    _loaded = true;
  }

  Future<void> load() async => _loadDefaults();
}
