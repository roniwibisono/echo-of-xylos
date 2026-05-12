/// Riverpod providers — global state injection
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xylos_mmorpg/core/services/nakama_service.dart';
import 'package:xylos_mmorpg/data/models/player_data.dart';
import 'package:xylos_mmorpg/data/repositories/race_repository.dart';
import 'package:xylos_mmorpg/data/repositories/faction_repository.dart';
import 'package:xylos_mmorpg/data/repositories/skill_repository.dart';
import 'package:xylos_mmorpg/ui_overlay/state/game_state.dart';

// ── Nakama ─────────────────────────────────────────────────────
final nakamaServiceProvider = Provider<NakamaService>(
  (ref) => NakamaService.instance,
);

// ── Repositories ───────────────────────────────────────────────
final raceRepositoryProvider = Provider<RaceRepository>(
  (ref) => RaceRepository(),
);
final factionRepositoryProvider = Provider<FactionRepository>(
  (ref) => FactionRepository(),
);
final skillRepositoryProvider = Provider<SkillRepository>(
  (ref) => SkillRepository(),
);

// ── Auth / Session ─────────────────────────────────────────────
final isAuthenticatedProvider = StateProvider<bool>((ref) => false);

// ── Player ─────────────────────────────────────────────────────
final playerDataProvider = StateProvider<PlayerData?>((ref) => null);

// ── In-game state ──────────────────────────────────────────────
final gameStateProvider =
    StateNotifierProvider<GameStateNotifier, GameState>(
  (ref) => GameStateNotifier(),
);

// ── Chat ───────────────────────────────────────────────────────
final chatMessagesProvider =
    StateNotifierProvider<ChatNotifier, List<ChatMessage>>(
  (ref) => ChatNotifier(ref.watch(nakamaServiceProvider)),
);

// ── Leaderboard ────────────────────────────────────────────────
final factionLeaderboardProvider =
    FutureProvider<List<FactionLeaderboardEntry>>((ref) async {
  final nakama = ref.watch(nakamaServiceProvider);
  if (!nakama.isConnected) return [];
  final records = await nakama.getFactionLeaderboard();
  return records.records
      .map((r) => FactionLeaderboardEntry(
            rank: r.rank.toInt(),
            username: r.username,
            factionName: r.metadata ?? '',
            score: r.score.toInt(),
          ))
      .toList();
});

// ─────────────────────────────────────────────────────────────────
// Simple models used by providers
// ─────────────────────────────────────────────────────────────────
class ChatMessage {
  final String username;
  final String text;
  final String channel;
  final DateTime timestamp;
  final int factionId;

  const ChatMessage({
    required this.username,
    required this.text,
    required this.channel,
    required this.timestamp,
    this.factionId = 0,
  });
}

class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  final NakamaService _nakama;
  ChatNotifier(this._nakama) : super([]) {
    _nakama.chatStream.listen(_onMessage);
  }

  void _onMessage(dynamic msg) {
    try {
      final content = msg.content as Map<String, dynamic>;
      final message = ChatMessage(
        username: msg.username ?? 'Unknown',
        text: content['text'] as String? ?? '',
        channel: msg.channelId ?? 'world',
        timestamp: DateTime.now(),
      );
      state = [...state.take(199), message];
    } catch (_) {}
  }

  void addLocalMessage(ChatMessage msg) {
    state = [...state.take(199), msg];
  }
}

class FactionLeaderboardEntry {
  final int rank;
  final String username;
  final String factionName;
  final int score;
  const FactionLeaderboardEntry({
    required this.rank,
    required this.username,
    required this.factionName,
    required this.score,
  });
}
