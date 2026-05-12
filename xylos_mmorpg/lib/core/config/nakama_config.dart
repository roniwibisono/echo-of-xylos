/// NakamaConfig — Connection settings for Nakama backend
library;

class NakamaConfig {
  NakamaConfig._();

  // Override these via --dart-define at build time:
  //   flutter run --dart-define=NAKAMA_HOST=your-server.com
  static const String host = String.fromEnvironment(
    'NAKAMA_HOST', defaultValue: 'localhost',
  );
  static const int httpPort = int.fromEnvironment(
    'NAKAMA_HTTP_PORT', defaultValue: 7350,
  );
  static const int grpcPort = int.fromEnvironment(
    'NAKAMA_GRPC_PORT', defaultValue: 7349,
  );
  static const String serverKey = String.fromEnvironment(
    'NAKAMA_SERVER_KEY', defaultValue: 'defaultkey',
  );
  static const bool ssl = bool.fromEnvironment(
    'NAKAMA_SSL', defaultValue: false,
  );

  // ── Nakama collections / channels ───────────────────────────
  static const String collectionPlayers  = 'players';
  static const String collectionFactions = 'factions';
  static const String collectionItems    = 'items';
  static const String leaderboardFaction = 'faction_power';

  static const String chatWorldChannel   = 'world';
  static const String chatFactionPrefix  = 'faction_';

  // ── Match ────────────────────────────────────────────────────
  static const String matchLabel         = 'xylos_world';
  static const int    maxMatchPlayers    = 100;

  /// Build the HTTP base URL
  static String get httpBaseUrl {
    final scheme = ssl ? 'https' : 'http';
    return '$scheme://$host:$httpPort';
  }
}
