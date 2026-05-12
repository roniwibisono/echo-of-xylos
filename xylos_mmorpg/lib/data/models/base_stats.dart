/// BaseStats — HP, MP, ATK, DEF, AGI, PER
library;

class BaseStats {
  final int hp;
  final int mp;
  final int atk;
  final int def;
  final int agi;
  final int per;

  const BaseStats({
    required this.hp, required this.mp, required this.atk,
    required this.def, required this.agi, required this.per,
  });

  factory BaseStats.fromJson(Map<String, dynamic> j) => BaseStats(
    hp: j['hp'] ?? 0, mp: j['mp'] ?? 0, atk: j['atk'] ?? 0,
    def: j['def'] ?? 0, agi: j['agi'] ?? 0, per: j['per'] ?? 0,
  );

  Map<String, dynamic> toJson() =>
      {'hp': hp, 'mp': mp, 'atk': atk, 'def': def, 'agi': agi, 'per': per};

  int operator [](String key) {
    switch (key.toLowerCase()) {
      case 'hp': return hp; case 'mp': return mp;
      case 'atk': return atk; case 'def': return def;
      case 'agi': return agi; case 'per': return per;
      default: return 0;
    }
  }

  BaseStats copyWith({int? hp, int? mp, int? atk, int? def, int? agi, int? per}) =>
      BaseStats(
        hp: hp ?? this.hp, mp: mp ?? this.mp, atk: atk ?? this.atk,
        def: def ?? this.def, agi: agi ?? this.agi, per: per ?? this.per,
      );

  BaseStats operator +(BaseStats o) => BaseStats(
    hp: hp + o.hp, mp: mp + o.mp, atk: atk + o.atk,
    def: def + o.def, agi: agi + o.agi, per: per + o.per,
  );

  int get total => hp + mp + atk + def + agi + per;

  List<MapEntry<String, int>> get asList => [
    MapEntry('HP', hp), MapEntry('MP', mp), MapEntry('ATK', atk),
    MapEntry('DEF', def), MapEntry('AGI', agi), MapEntry('PER', per),
  ];

  int getStat(String code) => this[code];

  BaseStats fillZerosFrom(BaseStats parent) => BaseStats(
    hp: hp > 0 ? hp : parent.hp, mp: mp > 0 ? mp : parent.mp,
    atk: atk > 0 ? atk : parent.atk, def: def > 0 ? def : parent.def,
    agi: agi > 0 ? agi : parent.agi, per: per > 0 ? per : parent.per,
  );

  static const BaseStats zero =
      BaseStats(hp: 0, mp: 0, atk: 0, def: 0, agi: 0, per: 0);

  @override
  String toString() =>
      'BaseStats(hp:$hp mp:$mp atk:$atk def:$def agi:$agi per:$per)';
}
