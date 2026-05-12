/// FactionLeaderboard — real-time faction power rankings + leader election
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xylos_mmorpg/core/constant/app_colors.dart';
import 'package:xylos_mmorpg/core/constant/app_spacing.dart';
import 'package:xylos_mmorpg/core/constant/app_typography.dart';
import 'package:xylos_mmorpg/core/di/providers.dart';
import 'package:xylos_mmorpg/core/services/nakama_service.dart';
import 'package:xylos_mmorpg/data/models/player_data.dart';

class FactionLeaderboard extends ConsumerWidget {
  const FactionLeaderboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboard = ref.watch(factionLeaderboardProvider);
    final player = ref.watch(playerDataProvider);

    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.panelRadius),
        border: Border.all(color: AppColors.panelStroke),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.panelStroke)),
            ),
            child: Row(children: [
              const Icon(Icons.leaderboard, color: AppColors.warning, size: 16),
              const SizedBox(width: 6),
              Text('FACTION RANKINGS', style: AppTypography.titleSmall),
              const Spacer(),
              _RefreshButton(onTap: () => ref.invalidate(factionLeaderboardProvider)),
            ]),
          ),

          // My faction highlight
          if (player != null)
            _MyFactionBanner(player: player),

          // Leaderboard list
          SizedBox(
            height: 320,
            child: leaderboard.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.info, strokeWidth: 2)),
              error: (e, _) => Center(
                  child: Text('No data available', style: AppTypography.bodySecondary)),
              data: (entries) => entries.isEmpty
                  ? Center(child: Text('No rankings yet', style: AppTypography.bodySecondary))
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      itemCount: entries.length,
                      separatorBuilder: (_, __) =>
                          const Divider(color: AppColors.dividerLine, height: 8),
                      itemBuilder: (_, i) => _LeaderboardRow(
                        entry: entries[i],
                        isMyFaction: player?.factionId ==
                            _factionTagToId(entries[i].factionName),
                      ),
                    ),
            ),
          ),

          // Election button
          if (player != null)
            _ElectionBar(player: player),
        ],
      ),
    );
  }

  int _factionTagToId(String name) {
    // Simple reverse lookup by faction name prefix
    const nameToId = {
      'Concordium': 1, 'Arcanum': 2, 'Hegemony': 3,
      'Meridian': 4, 'OmniCorp': 5, 'Children': 6, 'Starforged': 7,
    };
    for (final entry in nameToId.entries) {
      if (name.contains(entry.key)) return entry.value;
    }
    return 0;
  }
}

class _MyFactionBanner extends StatelessWidget {
  final PlayerData player;
  const _MyFactionBanner({required this.player});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.getFactionColor(player.factionId);
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        border: Border(bottom: BorderSide(color: color.withValues(alpha: 0.2))),
      ),
      child: Row(children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 8),
        Text('Your Faction: ', style: AppTypography.caption),
        Text(player.factionName,
            style: AppTypography.caption.copyWith(
                color: color, fontWeight: FontWeight.bold)),
        const Spacer(),
        Text('${player.factionCredits} ${player.factionCurrencyCode}',
            style: AppTypography.caption.copyWith(color: color)),
      ]),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final FactionLeaderboardEntry entry;
  final bool isMyFaction;
  const _LeaderboardRow({required this.entry, this.isMyFaction = false});

  @override
  Widget build(BuildContext context) {
    final rankColor = entry.rank == 1
        ? AppColors.rarityLegendary
        : entry.rank == 2
            ? AppColors.rarityEpic
            : entry.rank == 3
                ? AppColors.rarityRare
                : AppColors.textMuted;

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: isMyFaction
          ? BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
            )
          : null,
      child: Row(children: [
        // Rank
        SizedBox(
          width: 24,
          child: Text('#${entry.rank}',
              style: AppTypography.button.copyWith(color: rankColor, fontSize: 12)),
        ),
        const SizedBox(width: 8),
        // Medal for top 3
        if (entry.rank <= 3)
          Text(['👑', '⭐', '🔥'][entry.rank - 1], style: const TextStyle(fontSize: 14))
        else
          const SizedBox(width: 20),
        const SizedBox(width: 6),
        // Username + faction
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.username, style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600)),
            Text(entry.factionName,
                style: AppTypography.caption, maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        )),
        // Score
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: rankColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: rankColor.withValues(alpha: 0.3)),
          ),
          child: Text('${entry.score}',
              style: TextStyle(fontSize: 10, color: rankColor,
                  fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }
}

class _ElectionBar extends StatelessWidget {
  final PlayerData player;
  const _ElectionBar({required this.player});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.panelStroke)),
      ),
      child: GestureDetector(
        onTap: () => _nominateSelf(context, player),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.how_to_vote, color: AppColors.warning, size: 14),
            const SizedBox(width: 6),
            Text('NOMINATE FOR FACTION LEADER',
                style: AppTypography.button.copyWith(color: AppColors.warning, fontSize: 11)),
          ]),
        ),
      ),
    );
  }

  Future<void> _nominateSelf(BuildContext context, PlayerData player) async {
    try {
      await NakamaService.instance.submitFactionScore(
        player.level * 100 + player.factionCredits,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nomination submitted! Score updated.'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
  }
}

class _RefreshButton extends StatelessWidget {
  final VoidCallback onTap;
  const _RefreshButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: AppColors.backgroundPrimary,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.panelStroke),
        ),
        child: const Icon(Icons.refresh, size: 14, color: AppColors.textSecondary),
      ),
    );
  }
}
