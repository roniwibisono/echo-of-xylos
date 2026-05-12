/// Faction model
library;

class FactionCurrency {
  final String name;
  final String code;
  final String symbol;

  const FactionCurrency({required this.name, required this.code, required this.symbol});

  factory FactionCurrency.fromJson(Map<String, dynamic> j) => FactionCurrency(
    name: j['name'] ?? '', code: j['code'] ?? '', symbol: j['symbol'] ?? '',
  );
  Map<String, dynamic> toJson() => {'name': name, 'code': code, 'symbol': symbol};
}

class Faction {
  final int id;
  final String tag;
  final String name;
  final String description;
  final String ideology;
  final String capital;
  final FactionCurrency currency;
  final String leaderTitle;

  // Active leader info (from Nakama leaderboard)
  String? leaderUsername;
  int?    leaderUserId;

  Faction({
    required this.id, required this.tag, required this.name,
    required this.description, required this.ideology,
    required this.capital, required this.currency,
    this.leaderTitle = 'Leader',
    this.leaderUsername, this.leaderUserId,
  });

  factory Faction.fromJson(Map<String, dynamic> j) => Faction(
    id: j['id'] ?? 0,
    tag: j['tag'] ?? '',
    name: j['name'] ?? '',
    description: j['description'] ?? '',
    ideology: j['ideology'] ?? '',
    capital: j['capital'] ?? '',
    currency: FactionCurrency.fromJson(j['currency'] ?? {}),
    leaderTitle: j['leader_title'] ?? 'Leader',
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'tag': tag, 'name': name,
    'description': description, 'ideology': ideology,
    'capital': capital, 'currency': currency.toJson(),
    'leader_title': leaderTitle,
  };
}
