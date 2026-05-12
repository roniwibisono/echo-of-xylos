/// StatsMenu — full character stats panel
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xylos_mmorpg/core/constant/app_colors.dart';
import 'package:xylos_mmorpg/core/constant/app_spacing.dart';
import 'package:xylos_mmorpg/core/constant/app_typography.dart';
import 'package:xylos_mmorpg/core/di/providers.dart';
import 'package:xylos_mmorpg/data/models/player_data.dart';

class StatsMenu extends ConsumerWidget {
  const StatsMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerDataProvider);
    if (player == null) return const SizedBox.shrink();

    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.panelRadius),
        border: Border.all(color: AppColors.panelStroke),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PanelHeader('CHARACTER STATS'),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(children: [
              _IdentityRow(player),
              const Divider(color: AppColors.dividerLine, height: AppSpacing.xl),
              _StatSection(player),
              const Divider(color: AppColors.dividerLine, height: AppSpacing.xl),
              _ProgressSection(player),
              const Divider(color: AppColors.dividerLine, height: AppSpacing.xl),
              _SkillsSection(player),
            ]),
          ),
        ],
      ),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  final String title;
  const _PanelHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.panelStroke)),
      ),
      child: Row(children: [
        Text(title, style: AppTypography.titleSmall),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
          ),
          child: const Text('STATS', style: TextStyle(
              fontSize: 9, color: AppColors.info, fontFamily: 'Orbitron')),
        ),
      ]),
    );
  }
}

class _IdentityRow extends StatelessWidget {
  final PlayerData p;
  const _IdentityRow(this.p);

  @override
  Widget build(BuildContext context) {
    final factionColor = AppColors.getFactionColor(p.factionId);
    return Row(children: [
      Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: factionColor.withValues(alpha: 0.12),
          border: Border.all(color: factionColor.withValues(alpha: 0.4), width: 2),
        ),
        child: Center(child: Text(
          p.raceCode[0],
          style: TextStyle(fontFamily: 'Orbitron', fontSize: 22,
              color: factionColor, fontWeight: FontWeight.bold),
        )),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.username, style: AppTypography.titleSmall),
        Text('${p.raceCode} • ${p.factionName}',
            style: AppTypography.caption.copyWith(color: factionColor.withValues(alpha: 0.8))),
        Text('Level ${p.level} • Power ${p.powerRating}',
            style: AppTypography.caption),
      ])),
    ]);
  }
}

class _StatSection extends StatelessWidget {
  final PlayerData p;
  const _StatSection(this.p);

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('HP', p.currentHp, p.maxHp, AppColors.statHp),
      ('MP', p.currentMp, p.maxMp, AppColors.statMp),
      ('ATK', p.baseStats.atk, p.baseStats.atk, AppColors.statAtk),
      ('DEF', p.baseStats.def, p.baseStats.def, AppColors.statDef),
      ('AGI', p.baseStats.agi, p.baseStats.agi, AppColors.statAgi),
      ('PER', p.baseStats.per, p.baseStats.per, AppColors.statPer),
    ];
    return Column(
      children: stats.map((s) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: _StatRow(label: s.$1, current: s.$2, max: s.$3, color: s.$4),
      )).toList(),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final int current, max;
  final Color color;
  const _StatRow({required this.label, required this.current,
      required this.max, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = max > 0 ? current / max : 1.0;
    return Row(children: [
      SizedBox(width: 30, child: Text(label,
          style: AppTypography.hudLabel.copyWith(color: color, fontSize: 10))),
      const SizedBox(width: 6),
      Expanded(
        child: Stack(children: [
          Container(height: 10,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          FractionallySizedBox(
            widthFactor: pct.clamp(0.0, 1.0),
            child: Container(
              height: 10,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(5),
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4)],
              ),
            ),
          ),
        ]),
      ),
      const SizedBox(width: 6),
      Text('$current', style: AppTypography.caption.copyWith(
          color: color, fontWeight: FontWeight.bold, fontSize: 10)),
    ]);
  }
}

class _ProgressSection extends StatelessWidget {
  final PlayerData p;
  const _ProgressSection(this.p);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PROGRESSION', style: AppTypography.hudLabel),
        const SizedBox(height: AppSpacing.sm),
        _KVRow('EXP', '${p.currentExp} / ${p.expToNextLevel}'),
        _KVRow('Class', p.currentClassId.replaceAll('_', ' ').toUpperCase()),
        _KVRow('Region', p.currentRegionName),
        _KVRow('Currency', '${p.factionCredits} ${p.factionCurrencyCode}'),
      ],
    );
  }
}

class _SkillsSection extends StatelessWidget {
  final PlayerData p;
  const _SkillsSection(this.p);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SKILLS', style: AppTypography.hudLabel),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 4, runSpacing: 4,
          children: p.learnedSkillIds.take(6).map((id) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.statMp.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.statMp.withValues(alpha: 0.3)),
            ),
            child: Text(id.replaceAll('_', ' '), style: const TextStyle(
                fontSize: 9, color: AppColors.statMp)),
          )).toList(),
        ),
      ],
    );
  }
}

class _KVRow extends StatelessWidget {
  final String k, v;
  const _KVRow(this.k, this.v);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(children: [
        Text('$k:', style: AppTypography.caption),
        const Spacer(),
        Text(v, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
