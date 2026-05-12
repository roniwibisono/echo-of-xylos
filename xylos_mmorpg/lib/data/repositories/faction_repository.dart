/// FactionRepository — loads all 7 factions
library;

import 'package:xylos_mmorpg/data/models/faction.dart';

class FactionRepository {
  final List<Faction> _factions = [];
  bool _loaded = false;

  List<Faction> get factions {
    if (!_loaded) _loadDefaults();
    return List.unmodifiable(_factions);
  }

  Faction? getById(int id) {
    if (!_loaded) _loadDefaults();
    try { return _factions.firstWhere((f) => f.id == id); } catch (_) { return null; }
  }

  Faction? getByTag(String tag) {
    if (!_loaded) _loadDefaults();
    try { return _factions.firstWhere((f) => f.tag == tag.toUpperCase()); }
    catch (_) { return null; }
  }

  void _loadDefaults() {
    _factions.addAll([
      Faction(
        id: 1, tag: 'CONCORDIUM', name: 'The Concordium',
        description: 'A democratic federation committed to law, order, and equal rights across Xylos.',
        ideology: 'Democracy & Stability',
        capital: 'Nexus Core',
        currency: const FactionCurrency(name: 'Concordium Credits', code: 'CC', symbol: '©'),
        leaderTitle: 'Chancellor',
      ),
      Faction(
        id: 2, tag: 'THE_ARCANUM_SEEKERS', name: 'The Arcanum Seekers',
        description: 'Scholars and mages who believe knowledge is the ultimate power. '
            'They excavate Aethelgard for lost Progenoi technology.',
        ideology: 'Knowledge & Arcane Mastery',
        capital: 'Observatory Spire',
        currency: const FactionCurrency(name: 'Arcane Shards', code: 'AS', symbol: '✦'),
        leaderTitle: 'Archmagister',
      ),
      Faction(
        id: 3, tag: 'IRON_HEGEMONY', name: 'Iron Hegemony',
        description: 'Military supremacists who believe only the strong deserve to lead. '
            'Their legions march under the iron standard.',
        ideology: 'Military Supremacy',
        capital: 'Bastion Core',
        currency: const FactionCurrency(name: 'Iron Marks', code: 'IM', symbol: '⚒'),
        leaderTitle: 'High Marshal',
      ),
      Faction(
        id: 4, tag: 'MERIDIAN_CARTEL', name: 'Meridian Cartel',
        description: 'Trade empire controlling the sea lanes. If it can be bought or sold, '
            'the Cartel already owns the ledger.',
        ideology: 'Mercantile Capitalism',
        capital: 'Port Meridian',
        currency: const FactionCurrency(name: 'Meridian Coins', code: 'MC', symbol: '₿'),
        leaderTitle: 'Grand Merchant',
      ),
      Faction(
        id: 5, tag: 'OMNICORP', name: 'OmniCorp',
        description: 'Technocratic megacorporation that treats citizens as human capital. '
            'Efficiency above all — sentiment is a vulnerability.',
        ideology: 'Corporate Technocracy',
        capital: 'The Spire',
        currency: const FactionCurrency(name: 'OmniTokens', code: 'OT', symbol: 'Ω'),
        leaderTitle: 'Executive Director',
      ),
      Faction(
        id: 6, tag: 'CHILDREN_OF_THE_SHARD', name: 'Children of the Shard',
        description: 'Zealots who worship the Crystal Shards of Aethelgard. '
            'They believe the Shards hold the key to transcendence.',
        ideology: 'Spiritual Zealotry',
        capital: 'Sanctum',
        currency: const FactionCurrency(name: 'Shard Gems', code: 'SG', symbol: '◈'),
        leaderTitle: 'High Seer',
      ),
      Faction(
        id: 7, tag: 'STARFORGED_LEGION', name: 'Starforged Legion',
        description: 'Honour-bound warriors who vow to protect the weak and uphold an ancient warrior code. '
            'Their blades are forged from fallen stars.',
        ideology: 'Honour & Protection',
        capital: 'Fortress Kaelen',
        currency: const FactionCurrency(name: 'Star Coins', code: 'SC', symbol: '★'),
        leaderTitle: 'High Commander',
      ),
    ]);
    _loaded = true;
  }

  Future<void> load() async => _loadDefaults();
}
