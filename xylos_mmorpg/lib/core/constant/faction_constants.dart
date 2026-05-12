/// FactionConstants — single source of truth for faction tag ↔ ID
library;

class FactionConstants {
  FactionConstants._();

  static const Map<String, int> _tagToId = {
    'CONCORDIUM':            1,
    'THE_ARCANUM_SEEKERS':   2,
    'IRON_HEGEMONY':         3,
    'MERIDIAN_CARTEL':       4,
    'OMNICORP':              5,
    'CHILDREN_OF_THE_SHARD': 6,
    'STARFORGED_LEGION':     7,
  };

  static const Map<int, String> _idToTag = {
    1: 'CONCORDIUM',
    2: 'THE_ARCANUM_SEEKERS',
    3: 'IRON_HEGEMONY',
    4: 'MERIDIAN_CARTEL',
    5: 'OMNICORP',
    6: 'CHILDREN_OF_THE_SHARD',
    7: 'STARFORGED_LEGION',
  };

  static const Map<int, String> factionCapitals = {
    1: 'NEXUS_CORE',
    2: 'OBSERVATORY_SPIRE',
    3: 'BASTION_CORE',
    4: 'PORT_MERIDIAN',
    5: 'THE_SPIRE',
    6: 'SANCTUM',
    7: 'FORTRESS_KAELEN',
  };

  static const Map<int, String> factionCapitalNames = {
    1: 'Nexus Core',
    2: 'Observatory Spire',
    3: 'Bastion Core',
    4: 'Port Meridian',
    5: 'The Spire',
    6: 'Sanctum',
    7: 'Fortress Kaelen',
  };

  static int tagToId(String tag) => _tagToId[tag] ?? 0;
  static String idToTag(int id) => _idToTag[id] ?? 'NONE';
  static bool tagMatchesId(String tag, int id) => _tagToId[tag] == id;
  static Set<String> get allTags => _tagToId.keys.toSet();
  static Set<int>    get allIds  => _idToTag.keys.toSet();
  static int         get count   => _tagToId.length;
}
