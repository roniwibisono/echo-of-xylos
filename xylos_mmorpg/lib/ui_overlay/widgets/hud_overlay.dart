/// HudOverlay — in-game HUD: HP/MP bars, minimap, region name, action buttons
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xylos_mmorpg/core/constant/app_colors.dart';
import 'package:xylos_mmorpg/core/constant/app_spacing.dart';
import 'package:xylos_mmorpg/core/constant/app_typography.dart';
import 'package:xylos_mmorpg/core/di/providers.dart';
import 'package:xylos_mmorpg/data/models/player_data.dart';
import 'package:xylos_mmorpg/ui_overlay/state/game_state.dart';
import 'package:xylos_mmorpg/game_engine/input/virtual_joystick.dart';

class HudOverlay extends ConsumerWidget {
  final void Function(Offset)? onJoystickMove;
  final void Function()? onJoystickRelease;
  final void Function()? onAttack;
  final void Function()? onSkill;

  const HudOverlay({
    super.key,
    this.onJoystickMove,
    this.onJoystickRelease,
    this.onAttack,
    this.onSkill,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player  = ref.watch(playerDataProvider);
    final state   = ref.watch(gameStateProvider);
    final notifier = ref.read(gameStateProvider.notifier);

    if (player == null) return const SizedBox.shrink();

    return Stack(
      children: [
        // ── Top-left: HP/MP bars + player info ──────────────────
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: AppSpacing.md,
          child: _PlayerInfo(player: player),
        ),

        // ── Top-right: Menu buttons ──────────────────────────────
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          right: AppSpacing.md,
          child: _MenuButtons(notifier: notifier, state: state),
        ),

        // ── Bottom: Region name ─────────────────────────────────
        Positioned(
          bottom: 170,
          left: 0, right: 0,
          child: Center(
            child: _RegionBadge(name: state.currentRegionName ?? player.currentRegionName),
          ),
        ),

        // ── Bottom-left: Virtual Joystick ────────────────────────
        Positioned(
          bottom: 24,
          left: 24,
          child: VirtualJoystick(
            size: 130,
            knobSize: 52,
            onMove: (delta) => onJoystickMove?.call(delta),
            onRelease: () => onJoystickRelease?.call(),
          ),
        ),

        // ── Bottom-right: Action buttons ─────────────────────────
        Positioned(
          bottom: 30,
          right: 24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GameActionButton(
                label: 'SKILL',
                color: AppColors.statMp,
                onTap: onSkill ?? () {},
                size: 56,
              ),
              const SizedBox(height: AppSpacing.md),
              GameActionButton(
                label: 'ATK',
                color: AppColors.statAtk,
                onTap: onAttack ?? () {},
                size: 64,
              ),
            ],
          ),
        ),

        // ── EXP bar at very bottom ───────────────────────────────
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: _ExpBar(player: player),
        ),
      ],
    );
  }
}

class _PlayerInfo extends StatelessWidget {
  final PlayerData player;
  const _PlayerInfo({required this.player});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.hudBackground,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.hudBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text(player.username, style: AppTypography.hudValue.copyWith(fontSize: 12)),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: AppColors.info.withValues(alpha: 0.4)),
              ),
              child: Text('Lv.${player.level}',
                  style: AppTypography.caption.copyWith(color: AppColors.info)),
            ),
          ]),
          const SizedBox(height: 4),
          _StatBar(label: 'HP', current: player.currentHp, max: player.maxHp, color: AppColors.statHp),
          const SizedBox(height: 3),
          _StatBar(label: 'MP', current: player.currentMp, max: player.maxMp, color: AppColors.statMp),
        ],
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  final String label;
  final int current, max;
  final Color color;
  const _StatBar({required this.label, required this.current, required this.max, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = max > 0 ? current / max : 0.0;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(label, style: AppTypography.hudLabel.copyWith(fontSize: 9, color: color)),
      const SizedBox(width: 4),
      Container(
        width: 90, height: 8,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: FractionallySizedBox(
          widthFactor: pct.clamp(0.0, 1.0),
          alignment: Alignment.centerLeft,
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 4)],
            ),
          ),
        ),
      ),
      const SizedBox(width: 4),
      Text('$current/$max',
          style: AppTypography.caption.copyWith(fontSize: 8, color: color.withValues(alpha: 0.8))),
    ]);
  }
}

class _MenuButtons extends StatelessWidget {
  final GameStateNotifier notifier;
  final GameState state;
  const _MenuButtons({required this.notifier, required this.state});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _HudButton(icon: Icons.chat_bubble, active: state.showChat, onTap: notifier.toggleChat),
      const SizedBox(width: 4),
      _HudButton(icon: Icons.bar_chart, active: state.showStats, onTap: notifier.toggleStats),
      const SizedBox(width: 4),
      _HudButton(icon: Icons.leaderboard, active: state.showLeaderboard, onTap: notifier.toggleLeaderboard),
      const SizedBox(width: 4),
      _HudButton(icon: Icons.backpack, active: state.showInventory, onTap: notifier.toggleInventory),
    ]);
  }
}

class _HudButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _HudButton({required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: active ? AppColors.info.withValues(alpha: 0.25) : AppColors.hudBackground,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: active ? AppColors.info.withValues(alpha: 0.6) : AppColors.hudBorder,
          ),
        ),
        child: Icon(icon, size: 18,
            color: active ? AppColors.info : AppColors.textSecondary),
      ),
    );
  }
}

class _RegionBadge extends StatelessWidget {
  final String name;
  const _RegionBadge({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.hudBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hudBorder),
      ),
      child: Text(name, style: AppTypography.hudLabel),
    );
  }
}

class _ExpBar extends StatelessWidget {
  final PlayerData player;
  const _ExpBar({required this.player});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      color: AppColors.backgroundSecondary,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: player.expPercent.clamp(0.0, 1.0),
        child: Container(color: AppColors.warning),
      ),
    );
  }
}
