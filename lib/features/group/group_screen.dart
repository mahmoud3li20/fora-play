import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/game_widgets.dart';
import '../../core/widgets/layout.dart';
import '../../data/sample_data.dart';

/// Figma "Group — D5 Pickup & Play".
class GroupScreen extends StatelessWidget {
  const GroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopBar(
        trailing: CircleIconButton(LucideIcons.settings, ghost: true, tooltip: 'Group settings',
            onPressed: () => showDemoSnack(context, 'Group settings (demo)')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Row(children: [
            Avatar(People.groupD5, size: AvatarSize.xl, background: AppColors.success, foreground: AppColors.onBrand),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('D5 PICKUP & PLAY', style: AppText.displayM),
                const SizedBox(height: 2),
                Text('245 members · Football · Weekly', style: AppText.caption.secondary),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: AppButton('Invite players', size: ButtonSize.s, icon: LucideIcons.plus,
                  onPressed: () => showDemoSnack(context, 'Invite link copied (demo)')),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton('Share code', size: ButtonSize.s, type: ButtonType.secondary,
                  onPressed: () => showDemoSnack(context, 'Group code: D5-PLAY (demo)')),
            ),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              children: [
                _Recap(icon: Icon(LucideIcons.plus, color: AppColors.brand), label: 'Your card', ring: AppColors.brand,
                    onTap: () => Nav.playerCard(context)),
                _Recap(icon: Icon(LucideIcons.trophy, color: AppColors.warning), label: 'Finale', ring: AppColors.warning,
                    onTap: () => Nav.standings(context)),
                _Recap(icon: SportIcon('Football', color: AppColors.warning), label: 'Game Day 4', ring: AppColors.warning,
                    onTap: () => Nav.matches(context)),
                _Recap(icon: SportIcon('Football', color: AppColors.textTertiary), label: 'Game Day 3',
                    onTap: () => Nav.matches(context)),
                _Recap(icon: SportIcon('Football', color: AppColors.textTertiary), label: 'Game Day 2',
                    onTap: () => Nav.matches(context)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SegmentedTabs(
            labels: const ['Events', 'Chat', 'Standings'],
            index: 0,
            onChanged: (i) {
              if (i == 1) Nav.gameChat(context);
              if (i == 2) Nav.standings(context);
            },
          ),
          const SizedBox(height: 16),
          NextGameHero(
            title: 'Game Day 1',
            subtitle: 'Season 3 · Game Day 1 of 8',
            onPay: () => Nav.checkout(context),
            onDetails: () => Nav.gameDay(context),
          ),
          const SizedBox(height: 24),
          const SectionHeader('Recent game days'),
          const SizedBox(height: 12),
          SurfaceCard(
            padding: const EdgeInsets.all(4),
            child: Column(children: [
              for (final (t, s) in const [
                ('Game Day 9 · White won', 'Tue, Nov 24 · POTD · Ali A.'),
                ('Game Day 8 · Navy won', 'Tue, Nov 17 · POTD · Bahaa N.'),
                ('Game Day 7 · Draw', 'Tue, Nov 10 · POTD · Karim F.'),
              ])
                InkWell(
                  onTap: () => Nav.matches(context),
                  borderRadius: BorderRadius.circular(Radii.md),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      IconTile(Icon(LucideIcons.trophy), size: 36, bg: AppColors.warningSoft, fg: AppColors.warning),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(t, style: AppText.headingS),
                          Text(s, style: AppText.caption.tertiary),
                        ]),
                      ),
                      Icon(forwardIcon(context), size: 18, color: AppColors.textTertiary),
                    ]),
                  ),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Recap extends StatelessWidget {
  const _Recap({required this.icon, required this.label, required this.onTap, this.ring});
  final Widget icon;
  final String label;
  final VoidCallback onTap;
  final Color? ring;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ring == null ? AppColors.raised : AppColors.brandSoft.withValues(alpha: 0.6),
                border: Border.all(color: ring ?? AppColors.borderStrong, width: 2),
              ),
              alignment: Alignment.center,
              child: IconTheme(data: const IconThemeData(size: 24), child: icon),
            ),
            const SizedBox(height: 8),
            Text(label, style: AppText.caption.c(ring == null ? AppColors.textTertiary : AppColors.textPrimary)),
          ]),
        ),
      );
}
