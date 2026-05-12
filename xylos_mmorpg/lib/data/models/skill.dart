/// Skill model — active/passive skills for races & classes
library;

class SkillEffect {
  final String type;       // damage, heal, buff, debuff, summon …
  final String target;     // self, enemy, party, all
  final double scale;      // ATK multiplier or flat value
  final int flatValue;
  final int duration;      // turns (0 = instant)
  final String? statusId;

  const SkillEffect({
    required this.type, required this.target,
    this.scale = 1.0, this.flatValue = 0,
    this.duration = 0, this.statusId,
  });

  factory SkillEffect.fromJson(Map<String, dynamic> j) => SkillEffect(
    type: j['type'] ?? '', target: j['target'] ?? 'enemy',
    scale: (j['scale'] as num?)?.toDouble() ?? 1.0,
    flatValue: j['flat_value'] ?? 0, duration: j['duration'] ?? 0,
    statusId: j['status_id'],
  );
}

class Skill {
  final String skillId;
  final String name;
  final String description;
  final String type;       // active | passive
  final int mpCost;
  final int cooldown;
  final List<SkillEffect> effects;
  final String? iconAsset;

  const Skill({
    required this.skillId, required this.name,
    required this.description, required this.type,
    this.mpCost = 0, this.cooldown = 0,
    this.effects = const [], this.iconAsset,
  });

  factory Skill.fromJson(Map<String, dynamic> j) => Skill(
    skillId: j['skill_id'] ?? '',
    name: j['name'] ?? '',
    description: j['description'] ?? '',
    type: j['type'] ?? 'active',
    mpCost: j['mp_cost'] ?? 0,
    cooldown: j['cooldown'] ?? 0,
    effects: (j['effects'] as List? ?? [])
        .map((e) => SkillEffect.fromJson(e))
        .toList(),
    iconAsset: j['icon_asset'],
  );

  bool get isPassive => type == 'passive';
  bool get isActive  => type == 'active';
}

class SkillReference {
  final String skillId;
  final String name;

  const SkillReference({required this.skillId, required this.name});

  factory SkillReference.fromJson(Map<String, dynamic> j) =>
      SkillReference(skillId: j['skill_id'] ?? '', name: j['name'] ?? '');

  Map<String, dynamic> toJson() => {'skill_id': skillId, 'name': name};
}
