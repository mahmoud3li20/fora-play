import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/place_medal.dart';
import '../../core/widgets/strength_gauge.dart';
import '../../data/sample_data.dart';

Color kitColor(String team) => switch (team) {
      'Navy' => AppColors.kitNavy,
      'White' => AppColors.kitWhite,
      _ => AppColors.kitBlue,
    };

/// Figma "Game Day — Teams".
class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopBar(title: 'Teams'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Plain explanatory label — not a card, so it doesn't read as a button.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(LucideIcons.shuffle, size: 16, color: AppColors.textTertiary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: 'Balanced automatically. ', style: AppText.caption.c(AppColors.textSecondary).copyWith(fontWeight: FontWeight.w600)),
                    TextSpan(text: 'Built from season rankings so every team has a similar strength.',
                        style: AppText.caption.tertiary),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          for (final team in [...teams]..sort((a, b) => a.place.compareTo(b.place))) ...[
            const SizedBox(height: 8), // room for the corner medal
            _TeamCard(team),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          Text('ADMIN ONLY', style: AppText.overline.tertiary),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: AppButton('Re-shuffle', type: ButtonType.secondary, icon: LucideIcons.shuffle,
                  onPressed: () => showDemoSnack(context, 'Teams re-shuffled (demo)')),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton('Publish teams',
                  onPressed: () => showDemoSnack(context, 'Teams published — players notified (demo)')),
            ),
          ]),
        ],
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard(this.team);
  final TeamData team;

  @override
  Widget build(BuildContext context) {
    final kit = kitColor(team.name);
    final medal = medalColor(team.place);
    final card = SurfaceCard(
      borderColor: medal ?? AppColors.borderSubtle,
      borderWidth: medal == null ? 1 : 1.5,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconTile(const Icon(LucideIcons.shirt), size: 40, bg: kit,
              fg: team.name == 'White' ? const Color(0xFF1A1517) : Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(team.name.toUpperCase(), style: AppText.displayM),
              Text('5 players', style: AppText.caption.tertiary),
            ]),
          ),
          StrengthGauge(team.strength.toDouble()),
          // Keep the gauge clear of the corner medal.
          if (medal != null) const SizedBox(width: 8),
        ]),
        const SizedBox(height: 8),
        for (final p in team.players)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              Avatar(p, size: AvatarSize.s),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  p == People.me ? '${p.name} (you)' : p.name,
                  style: AppText.bodyM.c(p == People.me ? AppColors.brand : AppColors.textPrimary),
                ),
              ),
              if (team.winner && p == People.ahmedSamir) ...[
                Icon(LucideIcons.medal, size: 14, color: AppColors.warning),
                const SizedBox(width: 4),
                Text('Player of the day', style: AppText.caption.c(AppColors.warning)),
              ],
            ]),
          ),
      ]),
    );
    if (medal == null) return card;
    return Stack(clipBehavior: Clip.none, children: [
      card,
      // Centre the medal on the rounded corner's midpoint (radius 20 → ~6pt in).
      PositionedDirectional(top: -11, end: -11, child: PlaceMedal(team.place, cupForWinner: true)),
    ]);
  }
}
