import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/sample_data.dart';
import 'teams_screen.dart';

/// Figma "Game Day — Matches" + "Game Day — Table" (same screen, tabs).
class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopBar(title: 'Game Day 1'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SegmentedTabs(
            labels: const ['Matches', 'Table', 'Top players'],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: KeyedSubtree(
              key: ValueKey(_tab),
              child: switch (_tab) {
                0 => const _MatchList(),
                1 => const _TableTab(),
                _ => const _TopPlayers(),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchList extends StatelessWidget {
  const _MatchList();

  @override
  Widget build(BuildContext context) => Column(children: [
        for (final m in matches) ...[_MatchCard(m), const SizedBox(height: 12)],
      ]);
}

class _MatchCard extends StatelessWidget {
  const _MatchCard(this.m);
  final MatchData m;

  Widget _team(String name, {required bool end}) {
    final dot = Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: kitColor(name), shape: BoxShape.circle),
    );
    return Expanded(
      child: Row(
        mainAxisAlignment: end ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: end
            ? [Text(name, style: AppText.headingS), const SizedBox(width: 8), dot]
            : [dot, const SizedBox(width: 8), Text(name, style: AppText.headingS)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      borderColor: m.live ? AppColors.danger : AppColors.borderSubtle,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(m.title.toUpperCase(), style: AppText.overline.secondary)),
          m.live ? const StatusBadge(BadgeKind.live, 'Live') : const StatusBadge(BadgeKind.finished, 'Finished'),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          _team(m.home, end: false),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: AppColors.raised, borderRadius: BorderRadius.circular(Radii.sm)),
            // Scores stay left-to-right in Arabic too.
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text('${m.homeScore} – ${m.awayScore}', style: AppText.numberL),
            ),
          ),
          _team(m.away, end: true),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          SportIcon('Football', size: 16, color: AppColors.textTertiary),
          const SizedBox(width: 6),
          Expanded(child: Text(m.events, style: AppText.caption.secondary)),
        ]),
      ]),
    );
  }
}

class _TableTab extends StatelessWidget {
  const _TableTab();

  static const _rows = [
    ['1', 'White', '4', '3', '1', '+4', '9'],
    ['2', 'Navy', '4', '2', '2', '0', '6'],
    ['3', 'Blue', '4', '1', '3', '-4', '3'],
  ];

  @override
  Widget build(BuildContext context) {
    Widget cell(String s, {int flex = 1, TextStyle? style, bool start = false}) => Expanded(
          flex: flex,
          child: Text(s, textAlign: start ? TextAlign.start : TextAlign.center, style: style ?? AppText.bodyM),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              for (final (i, h) in ['#', 'Team', 'P', 'W', 'L', 'GD', 'Pts'].indexed)
                cell(h, flex: i == 1 ? 3 : 1, start: i == 1, style: AppText.overline.tertiary),
            ]),
          ),
          for (final r in _rows) ...[
            Divider(height: 1, color: AppColors.borderSubtle),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(children: [
                cell(r[0], style: AppText.numberM),
                Expanded(
                  flex: 3,
                  child: Row(children: [
                    Container(width: 10, height: 10,
                        decoration: BoxDecoration(color: kitColor(r[1]), shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text(r[1], style: AppText.headingS),
                  ]),
                ),
                for (var i = 2; i < 6; i++) cell(r[i], style: AppText.bodyM.secondary),
                cell(r[6], style: AppText.numberM.brand),
              ]),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 8),
      Text('3 pts for a win · ties broken by goal difference', style: AppText.caption.tertiary),
      const SizedBox(height: 16),
      const _TopPlayers(),
    ]);
  }
}

class _TopPlayers extends StatelessWidget {
  const _TopPlayers();

  @override
  Widget build(BuildContext context) => Column(children: [
        _RankList(
          icon: Icon(LucideIcons.sparkles, size: 18, color: AppColors.brand),
          title: 'Goals + assists',
          rows: [(People.ahmedSamir, '6 G+A'), (People.me, '5 G+A'), (People.farida, '5 G+A')],
          details: const ['4 goals · 2 assists', '3 goals · 2 assists', '4 goals · 1 assist'],
        ),
        SizedBox(height: 12),
        _RankList(
          icon: SportIcon('Football', size: 18, color: AppColors.brand),
          title: 'Top scorers',
          rows: [(People.ahmedSamir, '4 goals'), (People.farida, '4 goals'), (People.me, '3 goals')],
        ),
        SizedBox(height: 12),
        _RankList(
          icon: Icon(LucideIcons.star, size: 18, color: AppColors.brand),
          title: 'Top assists',
          rows: [(People.adel, '3 assists'), (People.ziad, '3 assists'), (People.hossam, '2 assists')],
        ),
      ]);
}

class _RankList extends StatelessWidget {
  const _RankList({required this.icon, required this.title, required this.rows, this.details});
  final Widget icon;
  final String title;
  final List<(Person, String)> rows;

  /// Optional second line per row (e.g. the goals/assists split).
  final List<String>? details;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        child: Column(children: [
          Row(children: [
            icon,
            const SizedBox(width: 8),
            Text(title, style: AppText.headingS),
          ]),
          const SizedBox(height: 8),
          for (final (i, r) in rows.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                SizedBox(width: 20, child: Text('${i + 1}', style: AppText.numberM.tertiary)),
                const SizedBox(width: 8),
                Avatar(r.$1),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.$1 == People.me ? '${r.$1.name} (you)' : r.$1.name,
                        style: AppText.bodyMStrong.c(r.$1 == People.me ? AppColors.brand : AppColors.textPrimary)),
                    if (details != null) Text(details![i], style: AppText.caption.tertiary),
                  ]),
                ),
                Text(r.$2, style: details != null ? AppText.labelS : AppText.caption.secondary),
              ]),
            ),
        ]),
      );
}
