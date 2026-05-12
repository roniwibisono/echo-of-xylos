/// CharacterCreationScreen — Race → Faction → Username → Confirm
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xylos_mmorpg/core/constant/app_colors.dart';
import 'package:xylos_mmorpg/core/constant/app_spacing.dart';
import 'package:xylos_mmorpg/core/constant/app_typography.dart';
import 'package:xylos_mmorpg/core/di/providers.dart';
import 'package:xylos_mmorpg/data/models/race.dart';
import 'package:xylos_mmorpg/data/models/faction.dart';
import 'package:xylos_mmorpg/data/models/player_data.dart';
import 'package:xylos_mmorpg/core/services/nakama_service.dart';
import 'package:xylos_mmorpg/core/constant/faction_constants.dart';

class CharacterCreationScreen extends ConsumerStatefulWidget {
  final void Function(PlayerData) onCharacterCreated;
  const CharacterCreationScreen({super.key, required this.onCharacterCreated});

  @override
  ConsumerState<CharacterCreationScreen> createState() =>
      _CharacterCreationScreenState();
}

class _CharacterCreationScreenState
    extends ConsumerState<CharacterCreationScreen> {
  int _step = 0; // 0=Race, 1=Faction, 2=Username, 3=Confirm
  Race? _selectedRace;
  Faction? _selectedFaction;
  final _usernameCtrl = TextEditingController();
  bool _isCreating = false;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundSecondary,
        elevation: 0,
        leading: _step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textSecondary),
                onPressed: () => setState(() => _step--),
              )
            : null,
        title: Text(
          ['Select Race', 'Choose Faction', 'Your Name', 'Confirm'][_step],
          style: AppTypography.titleM,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: _StepBar(current: _step, total: 4),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: [
          _RaceSelector(
            key: const ValueKey('race'),
            onSelect: (r) => setState(() { _selectedRace = r; _step = 1; }),
          ),
          _FactionSelector(
            key: const ValueKey('faction'),
            onSelect: (f) => setState(() { _selectedFaction = f; _step = 2; }),
          ),
          _UsernameStep(
            key: const ValueKey('username'),
            controller: _usernameCtrl,
            onNext: () => setState(() => _step = 3),
          ),
          _ConfirmStep(
            key: const ValueKey('confirm'),
            race: _selectedRace,
            faction: _selectedFaction,
            username: _usernameCtrl.text,
            isLoading: _isCreating,
            onConfirm: _createCharacter,
          ),
        ][_step],
      ),
    );
  }

  Future<void> _createCharacter() async {
    if (_selectedRace == null || _selectedFaction == null ||
        _usernameCtrl.text.trim().isEmpty) return;

    setState(() => _isCreating = true);
    try {
      final uid = NakamaService.instance.session.userId;
      final capitalId  = FactionConstants.factionCapitals[_selectedFaction!.id] ?? 'NEXUS_CORE';
      final capitalName= FactionConstants.factionCapitalNames[_selectedFaction!.id] ?? 'Nexus Core';

      final player = PlayerData.fromCharacterCreation(
        playerId: uid,
        username: _usernameCtrl.text.trim(),
        raceId: _selectedRace!.raceId,
        raceCode: _selectedRace!.code,
        factionId: _selectedFaction!.id,
        factionName: _selectedFaction!.name,
        baseStats: _selectedRace!.baseStats,
        passiveSkillId: _selectedRace!.passiveSkill.skillId,
        activeSkillId: _selectedRace!.activeSkill.skillId,
        startingRegionId: capitalId,
        startingRegionName: capitalName,
        factionCurrencyName: _selectedFaction!.currency.name,
        factionCurrencyCode: _selectedFaction!.currency.code,
      );

      // Persist to Nakama
      await NakamaService.instance.writeObject(
        collection: 'players',
        key: 'profile',
        value: player.toJson(),
      );

      ref.read(playerDataProvider.notifier).state = player;
      widget.onCharacterCreated(player);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }
}

// ── Step Progress Bar ──────────────────────────────────────────
class _StepBar extends StatelessWidget {
  final int current, total;
  const _StepBar({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) => Expanded(
        child: Container(
          height: 3,
          color: i <= current ? AppColors.info : AppColors.panelStroke,
        ),
      )),
    );
  }
}

// ── Race Selector ─────────────────────────────────────────────
class _RaceSelector extends ConsumerWidget {
  final void Function(Race) onSelect;
  const _RaceSelector({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final races = ref.watch(raceRepositoryProvider).races;
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, childAspectRatio: 0.8,
        crossAxisSpacing: AppSpacing.md, mainAxisSpacing: AppSpacing.md,
      ),
      itemCount: races.length,
      itemBuilder: (_, i) => _RaceCard(race: races[i], onTap: () => onSelect(races[i])),
    );
  }
}

class _RaceCard extends StatelessWidget {
  final Race race;
  final VoidCallback onTap;
  const _RaceCard({required this.race, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: AppColors.panelStroke),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.08),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSpacing.cardRadius)),
                ),
                child: Center(
                  child: Text(
                    race.code[0],
                    style: const TextStyle(fontFamily: 'Orbitron', fontSize: 40,
                        color: AppColors.info, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(race.name, style: AppTypography.titleSmall, maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(race.loreTagline, style: AppTypography.caption, maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: AppSpacing.xs),
                    _StatChips(stats: race.baseStats),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChips extends StatelessWidget {
  final dynamic stats;
  const _StatChips({required this.stats});

  @override
  Widget build(BuildContext context) {
    final entries = [
      ('HP', stats.hp, AppColors.statHp),
      ('ATK', stats.atk, AppColors.statAtk),
      ('AGI', stats.agi, AppColors.statAgi),
    ];
    return Row(
      children: entries.map((e) => Padding(
        padding: const EdgeInsets.only(right: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: (e.$3 as Color).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Text('${e.$1}:${e.$2}',
              style: TextStyle(fontSize: 8, color: e.$3 as Color, fontWeight: FontWeight.bold)),
        ),
      )).toList(),
    );
  }
}

// ── Faction Selector ──────────────────────────────────────────
class _FactionSelector extends ConsumerWidget {
  final void Function(Faction) onSelect;
  const _FactionSelector({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final factions = ref.watch(factionRepositoryProvider).factions;
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: factions.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, i) => _FactionCard(
          faction: factions[i], onTap: () => onSelect(factions[i])),
    );
  }
}

class _FactionCard extends StatelessWidget {
  final Faction faction;
  final VoidCallback onTap;
  const _FactionCard({required this.faction, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.getFactionColor(faction.id);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(width: 48, height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.15),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Center(
                child: Text(faction.currency.symbol,
                    style: TextStyle(color: color, fontSize: 20)),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(faction.name, style: AppTypography.titleSmall.copyWith(color: color)),
                const SizedBox(height: 2),
                Text(faction.ideology,
                    style: AppTypography.caption.copyWith(color: color.withValues(alpha: 0.7))),
                const SizedBox(height: 4),
                Text(faction.description, style: AppTypography.bodySmall, maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ]),
            ),
            Icon(Icons.chevron_right, color: color.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }
}

// ── Username Step ─────────────────────────────────────────────
class _UsernameStep extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onNext;
  const _UsernameStep({super.key, required this.controller, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Choose your name in Xylos', style: AppTypography.titleM),
          const SizedBox(height: AppSpacing.xxl),
          TextField(
            controller: controller,
            maxLength: 20,
            style: AppTypography.bodyPrimary,
            decoration: InputDecoration(
              hintText: 'Your character name',
              hintStyle: AppTypography.bodySecondary,
              filled: true, fillColor: AppColors.backgroundSecondary,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                borderSide: const BorderSide(color: AppColors.panelStroke),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                borderSide: const BorderSide(color: AppColors.info, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _PrimaryButton(label: 'CONTINUE', onTap: onNext),
        ],
      ),
    );
  }
}

// ── Confirm Step ──────────────────────────────────────────────
class _ConfirmStep extends StatelessWidget {
  final Race? race;
  final Faction? faction;
  final String username;
  final bool isLoading;
  final VoidCallback onConfirm;

  const _ConfirmStep({super.key, this.race, this.faction,
      required this.username, required this.isLoading, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Text('Ready to enter Xylos?', style: AppTypography.titleM),
          const SizedBox(height: AppSpacing.xl),
          _SummaryRow('Name', username),
          _SummaryRow('Race', race?.name ?? '-'),
          _SummaryRow('Origin', race?.placeOfOrigin ?? '-'),
          _SummaryRow('Faction', faction?.name ?? '-'),
          _SummaryRow('Capital', faction?.capital ?? '-'),
          _SummaryRow('Currency', faction?.currency.name ?? '-'),
          const SizedBox(height: AppSpacing.xl),
          if (race != null) ...[
            Text('Base Stats', style: AppTypography.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            _StatGrid(stats: race!.baseStats),
          ],
          const SizedBox(height: AppSpacing.xxl),
          _PrimaryButton(label: isLoading ? '...' : 'ENTER XYLOS', onTap: isLoading ? () {} : onConfirm),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  const _SummaryRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Text('$label:', style: AppTypography.bodySecondary),
          const Spacer(),
          Text(value, style: AppTypography.bodyPrimary),
        ],
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  final dynamic stats;
  const _StatGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('HP', stats.hp, AppColors.statHp),
      ('MP', stats.mp, AppColors.statMp),
      ('ATK', stats.atk, AppColors.statAtk),
      ('DEF', stats.def, AppColors.statDef),
      ('AGI', stats.agi, AppColors.statAgi),
      ('PER', stats.per, AppColors.statPer),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, childAspectRatio: 2.5,
        crossAxisSpacing: AppSpacing.sm, mainAxisSpacing: AppSpacing.sm,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final (label, value, color) = items[i];
        return Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: (color as Color).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(label, style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.8))),
            Text('$value', style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.bold)),
          ]),
        );
      },
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _PrimaryButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.info.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: AppColors.info.withValues(alpha: 0.6)),
        ),
        child: Text(label, textAlign: TextAlign.center,
            style: AppTypography.button.copyWith(color: AppColors.info)),
      ),
    );
  }
}
