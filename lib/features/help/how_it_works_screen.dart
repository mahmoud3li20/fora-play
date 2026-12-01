import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';

/// "How to use Fora" (redesign): a 4-step timeline with full explanations
/// instead of truncated cards, and one clear next step.
class HowItWorksScreen extends StatefulWidget {
  const HowItWorksScreen({super.key});

  @override
  State<HowItWorksScreen> createState() => _HowItWorksScreenState();
}

class _HowItWorksScreenState extends State<HowItWorksScreen> {
  int _open = 0;

  static const _steps = <(IconData, String, String, String)>[
    (LucideIcons.users, 'Join or create a group', 'Fora starts with your squad.',
        'Join with the invite code your organiser shares, or create a group and send its code to your friends. Everything — games, chats and standings — lives inside the group.'),
    (LucideIcons.calendarPlus, 'Set up games and teams', 'Admins schedule, Fora balances.',
        'Admins create a game with the time, place, price and player limit. When sign-ups close, Fora builds balanced teams from season rankings.'),
    (LucideIcons.vote, 'Predict and vote', 'Have your say before and after.',
        'Before kick-off, predict which team wins. After the final whistle, vote for the player of the day.'),
    (LucideIcons.trophy, 'Track standings', 'Every result counts.',
        'Wins, goals, assists and votes add up on the group leaderboard across the season. Check your player card to see how you’re trending.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopBar(title: 'How Fora works'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text('FOUR STEPS TO GAME DAY', style: AppText.displayL),
          const SizedBox(height: 4),
          Text('Tap a step to read more.', style: AppText.bodyM.secondary),
          const SizedBox(height: 20),
          for (var i = 0; i < _steps.length; i++) _step(i),
        ],
      ),
      bottomNavigationBar: StickyActionBar(
        child: Row(children: [
          Expanded(
            child: AppButton('Ask Tutler', type: ButtonType.secondary, icon: LucideIcons.bot,
                onPressed: () => Nav.assistant(context)),
          ),
          const SizedBox(width: 8),
          Expanded(child: AppButton('Got it', onPressed: () => Navigator.maybePop(context))),
        ]),
      ),
    );
  }

  Widget _step(int i) {
    final (icon, title, lead, body) = _steps[i];
    final open = _open == i;
    final last = i == _steps.length - 1;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 40,
          child: Column(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: open ? AppColors.brand : AppColors.raised,
                border: Border.all(color: open ? AppColors.brand : AppColors.borderStrong),
              ),
              child: Text('${i + 1}', style: AppText.numberM.c(open ? AppColors.onBrand : AppColors.textPrimary)),
            ),
            if (!last) Expanded(child: Container(width: 2, color: AppColors.borderStrong)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 12),
            child: SurfaceCard(
              onTap: () => setState(() => _open = open ? -1 : i),
              borderColor: open ? AppColors.brand : AppColors.borderSubtle,
              radius: Radii.lg,
              child: AnimatedSize(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.topCenter,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(icon, size: 20, color: AppColors.brand),
                    const SizedBox(width: 10),
                    Expanded(child: Text(title, style: AppText.headingM)),
                    Icon(open ? LucideIcons.chevronUp : LucideIcons.chevronDown, size: 18, color: AppColors.textTertiary),
                  ]),
                  const SizedBox(height: 4),
                  Text(lead, style: AppText.bodyM.secondary),
                  if (open) ...[
                    const SizedBox(height: 8),
                    Text(body, style: AppText.bodyM),
                  ],
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
