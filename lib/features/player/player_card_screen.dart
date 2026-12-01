import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/place_medal.dart';
import '../../data/sample_data.dart';
import '../../data/sport_profiles.dart';

/// Figma "Player card", one per sport. The sport picker (top right) switches
/// between the player's profiles; every sport uses the same layout.
class PlayerCardScreen extends StatefulWidget {
  const PlayerCardScreen({super.key, this.initialSport = 'Football'});
  final String initialSport;

  @override
  State<PlayerCardScreen> createState() => _PlayerCardScreenState();
}

class _PlayerCardScreenState extends State<PlayerCardScreen> {
  late String _sport = widget.initialSport;

  SportProfile get _p => sportProfiles.firstWhere((p) => p.sport == _sport);

  @override
  Widget build(BuildContext context) {
    final p = _p;
    return Scaffold(
      appBar: TopBar(
        title: 'Player card',
        trailing: _SportPicker(selected: _sport, onSelected: (s) => setState(() => _sport = s)),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: ListView(
          key: ValueKey(_sport),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: p.hasGames ? _stats(context, p) : [_Hero(p), const SizedBox(height: 16), _Empty(p.sport)],
        ),
      ),
    );
  }

  List<Widget> _stats(BuildContext context, SportProfile p) => [
        _Hero(p),
        const SizedBox(height: 20),
        Text('THIS SEASON', style: AppText.displayS),
        const SizedBox(height: 10),
        _ComboCard(p),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.75,
          children: [
            StatTile(icon: LucideIcons.trophy, value: '${p.wins} / ${p.games}', label: 'Games won'),
            StatTile(icon: LucideIcons.star, value: '${p.points}', label: 'Points · ${p.perGame(p.points)} per game'),
            StatTile(icon: p.statA!.icon, value: '${p.statA!.value}',
                label: '${p.statA!.label} · ${p.perGame(p.statA!.value)} per game'),
            StatTile(icon: p.statB!.icon, value: '${p.statB!.value}',
                label: '${p.statB!.label} · ${p.perGame(p.statB!.value)} per game'),
            StatTile(icon: LucideIcons.medal, value: '${p.potd}', label: 'Player of the day'),
            StatTile(icon: LucideIcons.trendingUp, value: p.streak, label: 'Current streak'),
          ],
        ),
        const SizedBox(height: 12),
        _Results(p),
        const SizedBox(height: 12),
        _Impact(p),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: AppButton('Share card', type: ButtonType.secondary, icon: LucideIcons.share,
                onPressed: () => showDemoSnack(context, 'Share ${p.sport} card (demo)')),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppButton('How I got ${p.points} pts', type: ButtonType.secondary,
                onPressed: () => showDemoSnack(context, 'Points breakdown (demo)')),
          ),
        ]),
      ];
}

/// Compact top-right dropdown: current sport icon + name + chevron.
class _SportPicker extends StatelessWidget {
  const _SportPicker({required this.selected, required this.onSelected});
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 6),
        child: PopupMenuButton<String>(
          tooltip: 'Switch sport',
          initialValue: selected,
          onSelected: onSelected,
          color: AppColors.raised,
          elevation: 8,
          position: PopupMenuPosition.under,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.borderSubtle),
          ),
          itemBuilder: (_) => [
            for (final p in sportProfiles)
              PopupMenuItem<String>(
                value: p.sport,
                height: 56,
                child: Row(children: [
                  SportIcon(p.sport, size: 22, color: p.hasGames ? AppColors.brand : AppColors.textTertiary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      Text(p.sport, style: AppText.bodyMStrong),
                      Text(p.hasGames ? '${p.games} games · #${p.rank} in ${p.group}' : 'No games yet',
                          style: AppText.caption.tertiary, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 18,
                    child: p.sport == selected ? Icon(LucideIcons.check, size: 18, color: AppColors.brand) : null,
                  ),
                ]),
              ),
          ],
          child: Container(
            height: 36,
            padding: const EdgeInsetsDirectional.only(start: 10, end: 8),
            decoration: BoxDecoration(
              color: AppColors.raised,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              SportIcon(selected, size: 18, color: AppColors.brand),
              const SizedBox(width: 6),
              Text(selected, style: AppText.labelS),
              const SizedBox(width: 2),
              Icon(LucideIcons.chevronDown, size: 16, color: AppColors.textSecondary),
            ]),
          ),
        ),
      );
}

class _Hero extends StatelessWidget {
  const _Hero(this.p);
  final SportProfile p;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(Space.s20),
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.circular(Radii.xl),
          border: Border.all(color: AppColors.brand),
        ),
        child: Column(children: [
          Row(children: [
            Avatar(People.me, size: AvatarSize.xl, ring: AppColors.brand, ringWidth: 3),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('OMAR KHALED', style: AppText.displayM),
                Row(children: [
                  SportIcon(p.sport, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(p.hasGames ? '${p.group} · ${p.season}' : '${p.sport} · not ranked yet',
                        style: AppText.caption.secondary, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ]),
                const SizedBox(height: 6),
                Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                  Text(p.hasGames ? '#${p.rank}' : '–', style: AppText.displayXL.brand),
                  const SizedBox(width: 8),
                  Text(p.hasGames ? 'of ${p.ofPlayers} players' : 'Play a game to get ranked',
                      style: AppText.caption.secondary),
                ]),
              ]),
            ),
          ]),
          if (p.hasGames) ...[
            const SizedBox(height: 16),
            Row(children: [
              Text('Last 5', style: AppText.caption.secondary),
              const Spacer(),
              for (final place in p.last5)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: PlaceMedal(place, size: 30, ring: false),
                ),
            ]),
          ],
        ]),
      );
}

/// Full-width "Goals + assists" (or the sport's equivalent) card with a
/// split bar showing how the total is made up.
class _ComboCard extends StatelessWidget {
  const _ComboCard(this.p);
  final SportProfile p;

  @override
  Widget build(BuildContext context) {
    final a = p.statA!, b = p.statB!;
    return SurfaceCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(LucideIcons.sparkles, size: 18, color: AppColors.brand),
          const SizedBox(width: 8),
          Expanded(child: Text(p.comboLabel!.toUpperCase(), style: AppText.overline.secondary)),
          if (p.comboRank != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.brandSoft, borderRadius: BorderRadius.circular(999)),
              child: Text('#${p.comboRank} in group', style: AppText.labelS.brand),
            ),
        ]),
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text('${p.combo}', style: AppText.numberL),
          const SizedBox(width: 8),
          Text('${p.perGame(p.combo)} per game', style: AppText.caption.secondary),
        ]),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Row(children: [
            Expanded(flex: a.value, child: Container(height: 8, color: AppColors.brand)),
            const SizedBox(width: 3),
            Expanded(flex: b.value, child: Container(height: 8, color: AppColors.teal)),
          ]),
        ),
        const SizedBox(height: 8),
        Row(children: [
          for (final (c, s) in [(AppColors.brand, a), (AppColors.teal, b)]) ...[
            Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text('${s.value} ${s.label.toLowerCase()}', style: AppText.caption.secondary),
            const SizedBox(width: 16),
          ],
        ]),
      ]),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results(this.p);
  final SportProfile p;

  @override
  Widget build(BuildContext context) {
    final parts = [
      (AppColors.success, 'Won', p.wins),
      (AppColors.brand, '2nd', p.seconds),
      (AppColors.textTertiary, 'Lost', p.losses),
    ];
    return SurfaceCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('Match results', style: AppText.headingS)),
          Text('${p.games} games', style: AppText.caption.tertiary),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          for (final (i, (c, _, n)) in parts.where((x) => x.$3 > 0).indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              flex: n,
              child: Container(height: 8, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4))),
            ),
          ],
        ]),
        const SizedBox(height: 10),
        Row(children: [
          for (final (c, l, n) in parts) ...[
            Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text('$l $n', style: AppText.caption.secondary),
            const SizedBox(width: 16),
          ],
        ]),
      ]),
    );
  }
}

class _Impact extends StatelessWidget {
  const _Impact(this.p);
  final SportProfile p;

  @override
  Widget build(BuildContext context) {
    final locked = p.games < 5;
    return SurfaceCard(
      color: locked ? Colors.transparent : null,
      borderColor: locked ? AppColors.borderStrong : null,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(locked ? LucideIcons.lock : LucideIcons.activity, size: 20,
            color: locked ? AppColors.textSecondary : AppColors.brand),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(locked ? 'Impact rating' : 'Impact rating · ${(50 + p.wins * 40 / p.games).round()}',
                style: AppText.headingS),
            const SizedBox(height: 2),
            Text(
              locked
                  ? 'Unlocks after 5 games — ${5 - p.games} more to go. Measures how much your team wins when you play.'
                  : 'How much your team wins when you play, out of 100.',
              style: AppText.caption.secondary,
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.sport);
  final String sport;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
        child: Column(children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.brandSoft, shape: BoxShape.circle),
            child: SportIcon(sport, size: 30, color: AppColors.brand),
          ),
          const SizedBox(height: 14),
          Text('No $sport games yet', style: AppText.headingM),
          const SizedBox(height: 6),
          Text('Play your first $sport game and your stats, rank and last 5 will show up here.',
              textAlign: TextAlign.center, style: AppText.bodyM.secondary),
          const SizedBox(height: 20),
          AppButton('Find a $sport game', expand: true,
              onPressed: () => showDemoSnack(context, 'Search $sport games (demo)')),
          const SizedBox(height: 8),
          AppButton('Create a game', expand: true, type: ButtonType.secondary, icon: LucideIcons.plus,
              onPressed: () => Nav.createGame(context)),
        ]),
      );
}
