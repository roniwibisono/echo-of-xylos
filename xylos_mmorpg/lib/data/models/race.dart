/// Race model — Solan, Progenoi, Drakonid, Nordari, Felyne, Machinae, Luminary
library;

import 'base_stats.dart';
import 'skill.dart';

class Genus {
  final int genusId;
  final String code;
  final String name;
  final String description;
  final BaseStats statOverride;
  final SkillReference passiveSkill;
  final SkillReference activeSkill;

  const Genus({
    required this.genusId, required this.code, required this.name,
    required this.description, required this.statOverride,
    required this.passiveSkill, required this.activeSkill,
  });

  factory Genus.fromJson(Map<String, dynamic> j) => Genus(
    genusId: j['genus_id'] ?? 0,
    code: j['code'] ?? '',
    name: j['name'] ?? '',
    description: j['description'] ?? '',
    statOverride: BaseStats.fromJson(j['stat_override'] ?? {}),
    passiveSkill: SkillReference.fromJson(j['passive_skill'] ?? {}),
    activeSkill: SkillReference.fromJson(j['active_skill'] ?? {}),
  );

  Map<String, dynamic> toJson() => {
    'genus_id': genusId, 'code': code, 'name': name,
    'description': description, 'stat_override': statOverride.toJson(),
    'passive_skill': passiveSkill.toJson(), 'active_skill': activeSkill.toJson(),
  };
}

class Race {
  final int raceId;
  final String code;
  final String name;
  final String briefBackgroundStory;
  final String placeOfOrigin;
  final BaseStats baseStats;
  final SkillReference passiveSkill;
  final SkillReference activeSkill;
  final List<Genus>? genus;

  // Sprite sheet info
  final String spritePath;       // e.g. 'assets/images/sprites/solan/'
  final int spriteFrameWidth;
  final int spriteFrameHeight;

  const Race({
    required this.raceId, required this.code, required this.name,
    required this.briefBackgroundStory, required this.placeOfOrigin,
    required this.baseStats, required this.passiveSkill,
    required this.activeSkill, this.genus,
    this.spritePath = '', this.spriteFrameWidth = 32, this.spriteFrameHeight = 32,
  });

  factory Race.fromJson(Map<String, dynamic> j) => Race(
    raceId: j['race_id'] ?? 0,
    code: j['code'] ?? '',
    name: j['name'] ?? '',
    briefBackgroundStory: j['brief_background_story'] ?? '',
    placeOfOrigin: j['place_of_origin'] ?? '',
    baseStats: BaseStats.fromJson(j['base_stats'] ?? {}),
    passiveSkill: SkillReference.fromJson(j['passive_skill'] ?? {}),
    activeSkill: SkillReference.fromJson(j['active_skill'] ?? {}),
    genus: j['genus'] != null
        ? (j['genus'] as List).map((g) => Genus.fromJson(g)).toList()
        : null,
    spritePath: j['sprite_path'] ?? '',
    spriteFrameWidth: j['sprite_frame_width'] ?? 32,
    spriteFrameHeight: j['sprite_frame_height'] ?? 32,
  );

  Map<String, dynamic> toJson() => {
    'race_id': raceId, 'code': code, 'name': name,
    'brief_background_story': briefBackgroundStory,
    'place_of_origin': placeOfOrigin,
    'base_stats': baseStats.toJson(),
    'passive_skill': passiveSkill.toJson(),
    'active_skill': activeSkill.toJson(),
    if (genus != null) 'genus': genus!.map((g) => g.toJson()).toList(),
    'sprite_path': spritePath,
    'sprite_frame_width': spriteFrameWidth,
    'sprite_frame_height': spriteFrameHeight,
  };

  bool get hasGenus  => genus != null && genus!.isNotEmpty;
  bool get isProgenoi => code == 'PROGENOI';

  String get loreTagline {
    final s = briefBackgroundStory.split('.');
    return s.isNotEmpty ? '${s.first.trim()}.' : briefBackgroundStory;
  }

  String get spriteBasePath {
    if (spritePath.isNotEmpty) return spritePath;
    return 'assets/images/sprites/${code.toLowerCase()}/';
  }
}
