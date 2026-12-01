import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/l10n/locale_scope.dart';
import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/game_widgets.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/sample_data.dart';
import '../group/group_actions_sheet.dart';

/// Figma 04 · Screens → "Home" (and 05 · Arabic → "الرئيسية").
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenProfile});
  final VoidCallback onOpenProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _day = 3; // TUE 1

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final days = [
      (t('DAYS', 'الكل'), t('All', 'كل')),
      (t('SUN', 'أحد'), '29'),
      (t('MON', 'اثن'), '30'),
      (t('TUE', 'ثلا'), '1'),
      (t('WED', 'أرب'), '2'),
      (t('THU', 'خمي'), '3'),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Header
          Row(children: [
            Semantics(
              button: true,
              label: 'Your profile',
              child: GestureDetector(onTap: widget.onOpenProfile, child: const Avatar(People.me)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('HI OMAR', 'أهلاً عمر'), style: AppText.displayM),
                Text(t('2 games this week · Get in!', 'مباراتان هذا الأسبوع · يلا بينا!'),
                    style: AppText.caption.secondary),
              ]),
            ),
            CircleIconButton(LucideIcons.search, tooltip: 'Search',
                onPressed: () => showDemoSnack(context, 'Search isn’t part of this prototype')),
            const SizedBox(width: 8),
            CircleIconButton(LucideIcons.bell, tooltip: 'Notifications', badge: true,
                onPressed: () => Nav.notifications(context)),
          ]),
          const SizedBox(height: Space.s24),

          NextGameHero(
            title: t('Game Day 1', 'يوم المباراة 1'),
            subtitle: 'D5 Pickup & Play',
            onPay: () => Nav.checkout(context),
            onDetails: () => Nav.gameDay(context),
            labels: context.isArabic
                ? const HeroLabels(
                    eyebrow: 'مباراتك القادمة',
                    joined: 'أنت مشارك',
                    time: '9:00 م',
                    kickoff: 'ضربة البداية',
                    players: 'اللاعبين',
                    teams: 'الفرق',
                    where: 'الثلاثاء 1 ديسمبر · ديستريكت 5، القاهرة الجديدة',
                    countdown: 'تبدأ بعد يوم وساعتين · ادفع قبل الاثنين 9 م',
                    pay: 'ادفع 95 ج.م',
                    details: 'التفاصيل',
                  )
                : const HeroLabels(),
          ),
          const SizedBox(height: Space.s24),

          // Your groups
          SectionHeader(t('Your groups', 'مجموعاتك'), linkLabel: t('See all', 'عرض الكل'),
              onLink: () => Nav.group(context),
              action: _AddButton(tooltip: t('Join or create a group', 'انضم أو أنشئ مجموعة'),
                  onTap: () => showGroupActionsSheet(context))),
          const SizedBox(height: 12),
          SizedBox(
            height: 158,
            child: ListView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              children: [
                _GroupTile(person: People.groupD5, when: t('Tue 9 PM', 'الثلاثاء 9 م'), highlight: true,
                    onTap: () => Nav.group(context)),
                const SizedBox(width: 10),
                _GroupTile(person: People.groupPadel, when: t('Thu 8 PM', 'الخميس 8 م'),
                    onTap: () => showDemoSnack(context, 'Padel Crew isn’t designed in this prototype')),
              ],
            ),
          ),
          const SizedBox(height: Space.s24),

          // Drop-ins
          SectionHeader(t('Drop-in games', 'مباريات مفتوحة'), linkLabel: t('See all', 'عرض الكل'), onLink: () {}),
          const SizedBox(height: 12),
          Text(t('One-off games. No commitment — just show up and play.',
                  'مباريات لمرة واحدة. بدون التزام — احضر والعب.'),
              style: AppText.bodyM.secondary),
          const SizedBox(height: 12),
          DateChipRow(items: days, selected: _day, onSelect: (i) => setState(() => _day = i)),
          const SizedBox(height: 12),
          if (!context.isArabic) ...[
            GameCard(
              eyebrow: 'Football · Drop-in',
              title: 'D5 Pickup & Play',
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
            const SizedBox(height: 12),
          ],
          GameCard(
            eyebrow: t('Football · Drop-in', 'كرة قدم · مباراة مفتوحة'),
            title: t('Sunset 5-a-side', 'خماسي الغروب'),
            when: t('Wed, Dec 2 · 8:00 – 9:30 PM', 'الأربعاء 2 ديسمبر · 8:00 – 9:30 م'),
            where: t('Wadi Degla Club, Maadi', 'نادي وادي دجلة، المعادي'),
            joined: 12,
            capacity: 15,
            unitLabel: t('players', 'لاعب'),
            price: t('120 EGP', '120 ج.م'),
            fillColor: AppColors.warning,
            badge: StatusBadge(BadgeKind.warning, t('3 spots left', '3 أماكن متبقية')),
            ctaLabel: t('Join game', 'انضم للمباراة'),
            onCta: () => Nav.checkout(context),
          ),
          if (!context.isArabic) ...[
            const SizedBox(height: Space.s24),
            SectionHeader('Seasons & leagues', linkLabel: 'See all', onLink: () => Nav.standings(context)),
            const SizedBox(height: 12),
            GameCard(
              eyebrow: 'Football · 6 game days',
              title: 'Kas El Groupat · Season 3',
              when: 'Sundays · 8:00 PM · from Dec 6',
              where: 'District 5, New Cairo',
              joined: 18,
              capacity: 336,
              unitLabel: 'spots',
              price: '450 EGP',
              sportTint: AppColors.warningSoft,
              sportColor: AppColors.warning,
              badge: const StatusBadge(BadgeKind.open, 'Open'),
              ctaLabel: 'Apply to join',
              onCta: () => showDemoSnack(context, 'Application sent (demo)'),
              onTap: () => Nav.standings(context),
            ),
          ],
        ],
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({required this.person, required this.when, required this.onTap, this.highlight = false});
  final Person person;
  final String when;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 150,
        child: SurfaceCard(
          radius: 18,
          padding: const EdgeInsets.all(14),
          onTap: onTap,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Avatar(person, size: AvatarSize.l),
            const SizedBox(height: 10),
            Text(person.name, style: AppText.headingS, maxLines: 2, overflow: TextOverflow.ellipsis),
            const Spacer(),
            Row(children: [
              Icon(LucideIcons.calendar, size: 14, color: highlight ? AppColors.brand : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(when, style: AppText.caption.c(highlight ? AppColors.brand : AppColors.textSecondary)),
            ]),
          ]),
        ),
      );
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap, required this.tooltip});
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          label: tooltip,
          // 28px visual, 44px tap target.
          child: InkResponse(
            onTap: onTap,
            radius: 22,
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(color: AppColors.brandSoft, shape: BoxShape.circle),
                  child: Icon(LucideIcons.plus, size: 18, color: AppColors.brand),
                ),
              ),
            ),
          ),
        ),
      );
}
