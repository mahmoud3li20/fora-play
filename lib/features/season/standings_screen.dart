import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/l10n/locale_scope.dart';
import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/layout.dart';
import '../../data/sample_data.dart';

/// Figma "Season — Standings" (and 05 · Arabic → "الترتيب").
class StandingsScreen extends StatefulWidget {
  const StandingsScreen({super.key});

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen> {
  int _tab = 0;

  void _howPoints() => showModalBottomSheet<void>(
        context: context,
        builder: (c) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('HOW POINTS WORK', style: AppText.displayM),
            const SizedBox(height: 12),
            for (final (a, b) in const [
              ('Win a match day', '+3 pts'),
              ('Player of the day', '+2 pts'),
              ('Tie-breaker', 'Goal difference'),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [
                  Expanded(child: Text(a, style: AppText.bodyM)),
                  Text(b, style: AppText.bodyMStrong.brand),
                ]),
              ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return Scaffold(
      appBar: TopBar(title: t('Standings', 'الترتيب')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            radius: Radii.lg,
            onTap: () => showDemoSnack(context, 'Season picker (demo)'),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('Season 3 · current', 'الموسم 3 · الحالي'), style: AppText.headingS),
                  Text(t('D5 Pickup & Play · Nov 26 – Mar 3', 'D5 Pickup & Play · 26 نوفمبر – 3 مارس'),
                      style: AppText.caption.secondary),
                ]),
              ),
              const Icon(LucideIcons.chevronDown, size: 20),
            ]),
          ),
          const SizedBox(height: 12),
          SegmentedTabs(
            labels: [t('Standings', 'الترتيب'), t('Stats', 'إحصائيات'), t('Badges', 'شارات')],
            index: _tab,
            onChanged: (i) {
              setState(() => _tab = i);
              if (i != 0) showDemoSnack(context, 'Only Standings is designed so far');
            },
          ),
          const SizedBox(height: 16),
          _Podium(points: t('pts', 'نقطة')),
          const SizedBox(height: 16),
          // Your position
          Material(
            color: AppColors.brandSoft,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radii.lg),
              side: BorderSide(color: AppColors.brand),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Nav.playerCard(context),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Text('#9', style: AppText.displayL.brand),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t('You · 8 pts', 'أنت · 8 نقاط'), style: AppText.headingS),
                      Text(t('3 pts behind #6 · next game Tue', 'متأخر 3 نقاط عن المركز 6 · المباراة القادمة الثلاثاء'),
                          style: AppText.caption.secondary),
                    ]),
                  ),
                  Icon(LucideIcons.chevronUp, size: 16, color: AppColors.success),
                  const SizedBox(width: 2),
                  Text('2', style: AppText.labelS.c(AppColors.success)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(children: [
              for (final r in leaderboard)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(children: [
                    SizedBox(
                      width: 24,
                      child: Column(children: [
                        Text('${r.rank}', style: AppText.numberM),
                        Icon(r.up ? LucideIcons.chevronUp : LucideIcons.chevronDown, size: 14,
                            color: r.up ? AppColors.success : AppColors.danger),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    Avatar(r.person),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.person.name, style: AppText.headingS),
                        Text(r.detail, style: AppText.caption.tertiary),
                      ]),
                    ),
                    Column(children: [
                      Text('${r.points}', style: AppText.numberM),
                      Text(t('pts', 'نقطة'), style: AppText.caption.tertiary),
                    ]),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 16),
          SettingsGroup([
            SettingsRow(icon: LucideIcons.info, title: t('How points work', 'كيف تُحسب النقاط'),
                value: t('Win 3 · POTD 2', 'فوز 3 · نجم اليوم 2'), onTap: _howPoints),
          ]),
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.points});
  final String points;

  @override
  Widget build(BuildContext context) {
    Widget column(Person p, int rank, int pts, double block, AvatarSize size) {
      final first = rank == 1;
      return Expanded(
        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          if (first) Icon(LucideIcons.trophy, color: AppColors.warning, size: 22),
          if (first) const SizedBox(height: 6),
          Avatar(p, size: size, ring: first ? AppColors.warning : AppColors.borderStrong, ringWidth: first ? 3 : 2),
          const SizedBox(height: 8),
          Text(p.short ?? p.name, style: AppText.labelS, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          Container(
            height: block,
            width: double.infinity,
            decoration: BoxDecoration(
              color: first ? AppColors.brandSoft : AppColors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.md)),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('$rank', style: AppText.displayL.c(first ? AppColors.brand : AppColors.textSecondary)),
              Text('$pts $points', style: AppText.caption.secondary),
            ]),
          ),
        ]),
      );
    }

    return SizedBox(
      height: 266,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        column(People.marwan, 2, 16, 74, AvatarSize.l),
        const SizedBox(width: 8),
        column(People.ahmedSamir, 1, 18, 100, AvatarSize.xl),
        const SizedBox(width: 8),
        column(People.hamdy, 3, 14, 60, AvatarSize.l),
      ]),
    );
  }
}
