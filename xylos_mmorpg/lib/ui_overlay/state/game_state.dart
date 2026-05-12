/// GameState — Riverpod notifier for in-game state
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum GameScreen { login, characterCreation, mainMenu, world, battle }

class GameState {
  final GameScreen screen;
  final bool showChat;
  final bool showStats;
  final bool showLeaderboard;
  final bool showInventory;
  final String? currentRegionId;
  final String? currentRegionName;
  final bool fogEnabled;

  const GameState({
    this.screen = GameScreen.login,
    this.showChat = false,
    this.showStats = false,
    this.showLeaderboard = false,
    this.showInventory = false,
    this.currentRegionId,
    this.currentRegionName,
    this.fogEnabled = false,
  });

  GameState copyWith({
    GameScreen? screen,
    bool? showChat,
    bool? showStats,
    bool? showLeaderboard,
    bool? showInventory,
    String? currentRegionId,
    String? currentRegionName,
    bool? fogEnabled,
  }) =>
      GameState(
        screen: screen ?? this.screen,
        showChat: showChat ?? this.showChat,
        showStats: showStats ?? this.showStats,
        showLeaderboard: showLeaderboard ?? this.showLeaderboard,
        showInventory: showInventory ?? this.showInventory,
        currentRegionId: currentRegionId ?? this.currentRegionId,
        currentRegionName: currentRegionName ?? this.currentRegionName,
        fogEnabled: fogEnabled ?? this.fogEnabled,
      );
}

class GameStateNotifier extends StateNotifier<GameState> {
  GameStateNotifier() : super(const GameState());

  void goTo(GameScreen screen) => state = state.copyWith(screen: screen);
  void toggleChat()         => state = state.copyWith(showChat: !state.showChat);
  void toggleStats()        => state = state.copyWith(showStats: !state.showStats);
  void toggleLeaderboard()  => state = state.copyWith(showLeaderboard: !state.showLeaderboard);
  void toggleInventory()    => state = state.copyWith(showInventory: !state.showInventory);
  void closeAllPanels()     => state = state.copyWith(
      showChat: false, showStats: false,
      showLeaderboard: false, showInventory: false);
  void setRegion(String id, String name) =>
      state = state.copyWith(currentRegionId: id, currentRegionName: name);
  void setFog(bool v) => state = state.copyWith(fogEnabled: v);
}
