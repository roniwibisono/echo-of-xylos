/// GameScreen — the main in-game view combining Flame + Flutter overlays
library;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xylos_mmorpg/core/constant/app_colors.dart';
import 'package:xylos_mmorpg/core/constant/app_spacing.dart';
import 'package:xylos_mmorpg/core/di/providers.dart';
import 'package:xylos_mmorpg/data/models/player_data.dart';
import 'package:xylos_mmorpg/game_engine/xylos_game.dart';
import 'package:xylos_mmorpg/ui_overlay/state/game_state.dart';
import 'package:xylos_mmorpg/ui_overlay/widgets/hud_overlay.dart';
import 'package:xylos_mmorpg/ui_overlay/widgets/chat_widget.dart';
import 'package:xylos_mmorpg/ui_overlay/widgets/stats_menu.dart';
import 'package:xylos_mmorpg/ui_overlay/widgets/faction_leaderboard.dart';

class GameScreen extends ConsumerStatefulWidget {
  final PlayerData playerData;
  const GameScreen({super.key, required this.playerData});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late XylosGame _game;
  final bool _fogEnabled = false; // true for Aethelgard map

  @override
  void initState() {
    super.initState();
    _game = XylosGame(
      playerData: widget.playerData,
      enableFog: _fogEnabled,
    );
    // Push player to state
    ref.read(playerDataProvider.notifier).state = widget.playerData;
    ref.read(gameStateProvider.notifier).setRegion(
      widget.playerData.currentRegionId,
      widget.playerData.currentRegionName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameStateProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: Stack(
        children: [
          // ── Flame game layer ────────────────────────────────
          GameWidget(game: _game),

          // ── Flutter HUD ─────────────────────────────────────
          HudOverlay(
            onJoystickMove: (delta) => _game.onJoystickMove(delta),
            onJoystickRelease: () => _game.onJoystickRelease(),
            onAttack: () {},   // hook combat trigger here
            onSkill: () {},
          ),

          // ── Chat panel ──────────────────────────────────────
          if (gameState.showChat)
            Positioned(
              bottom: 170,
              left: AppSpacing.md,
              child: _DismissOnTapOutside(
                onDismiss: ref.read(gameStateProvider.notifier).toggleChat,
                child: const ChatWidget(),
              ),
            ),

          // ── Stats panel ─────────────────────────────────────
          if (gameState.showStats)
            Positioned(
              top: MediaQuery.of(context).padding.top + 52,
              right: AppSpacing.md,
              child: _DismissOnTapOutside(
                onDismiss: ref.read(gameStateProvider.notifier).toggleStats,
                child: const StatsMenu(),
              ),
            ),

          // ── Leaderboard panel ────────────────────────────────
          if (gameState.showLeaderboard)
            Positioned(
              top: MediaQuery.of(context).padding.top + 52,
              right: AppSpacing.md,
              child: _DismissOnTapOutside(
                onDismiss: ref.read(gameStateProvider.notifier).toggleLeaderboard,
                child: const FactionLeaderboard(),
              ),
            ),

          // ── Inventory panel (placeholder) ────────────────────
          if (gameState.showInventory)
            Positioned(
              top: MediaQuery.of(context).padding.top + 52,
              left: AppSpacing.md,
              child: _DismissOnTapOutside(
                onDismiss: ref.read(gameStateProvider.notifier).toggleInventory,
                child: _InventoryPlaceholder(),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Dismiss overlay on tap outside ───────────────────────────
class _DismissOnTapOutside extends StatelessWidget {
  final Widget child;
  final VoidCallback onDismiss;
  const _DismissOnTapOutside({required this.child, required this.onDismiss});

  @override
  Widget build(BuildContext context) => child;
}

// ── Inventory placeholder ─────────────────────────────────────
class _InventoryPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.panelRadius),
        border: Border.all(color: AppColors.panelStroke),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            const Icon(Icons.backpack, color: AppColors.textSecondary, size: 16),
            const SizedBox(width: 6),
            Text('INVENTORY', style: const TextStyle(
                fontFamily: 'Orbitron', fontSize: 14, color: AppColors.textPrimary)),
          ]),
          const SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5, crossAxisSpacing: 4, mainAxisSpacing: 4,
            ),
            itemCount: 20,
            itemBuilder: (_, __) => Container(
              decoration: BoxDecoration(
                color: AppColors.backgroundPrimary,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.panelStroke),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
