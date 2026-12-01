import 'package:flutter/material.dart';

import '../../core/l10n/locale_scope.dart';
import '../../core/navigation.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/game_widgets.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/status_badge.dart';

/// "Games" tab. Not designed in Figma, so it only lists the games you've
/// joined, using the existing Game Card component.
class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(context.tr('MY GAMES', 'مبارياتي'), style: AppText.displayL),
          const SizedBox(height: 16),
          const GroupLabel('Upcoming'),
          GameCard(
            eyebrow: 'Football · Season 3',
            title: 'Game Day 1',
            when: 'Tue, Dec 1 · 9:00 – 11:00 PM',
            where: 'District 5, New Cairo',
            joined: 9,
            capacity: 15,
            price: '95 EGP',
            badge: const StatusBadge(BadgeKind.joined, "You're in"),
            ctaLabel: 'View game',
            ctaPrimary: false,
            onCta: () => Nav.gameDay(context),
            onTap: () => Nav.gameDay(context),
          ),
          const SizedBox(height: 24),
          const GroupLabel('Past'),
          SurfaceCard(
            onTap: () => Nav.matches(context),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Game Day 9 · White won', style: AppText.headingS),
                  const SizedBox(height: 2),
                  Text('Tue, Nov 24 · Matches & table', style: AppText.caption.secondary),
                ]),
              ),
              Icon(forwardIcon(context), size: 18),
            ]),
          ),
        ],
      ),
    );
  }
}
