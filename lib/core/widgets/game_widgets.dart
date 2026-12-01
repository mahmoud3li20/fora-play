import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/sample_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';
import 'avatar.dart';
import 'buttons.dart';
import 'layout.dart';
import 'status_badge.dart';

/// Icon + text meta line used across cards.
class MetaLine extends StatelessWidget {
  const MetaLine(this.icon, this.text, {super.key, this.color, this.style});
  final IconData icon;
  final String text;
  final Color? color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 16, color: (color ?? AppColors.textSecondary) == AppColors.textSecondary ? AppColors.textTertiary : (color ?? AppColors.textSecondary)),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: style ?? AppText.bodyM.c((color ?? AppColors.textSecondary)), overflow: TextOverflow.ellipsis)),
        ],
      );
}

/// Figma `Date Chip`.
class DateChip extends StatelessWidget {
  const DateChip({super.key, required this.weekday, required this.day, required this.selected, required this.onTap});
  final String weekday;
  final String day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.onBrand : AppColors.textPrimary;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.brand : AppColors.raised,
        borderRadius: BorderRadius.circular(Radii.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(weekday, style: AppText.overline.c(selected ? fg : AppColors.textSecondary)),
                const SizedBox(height: 2),
                Text(day, style: AppText.numberM.c(fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DateChipRow extends StatelessWidget {
  const DateChipRow({super.key, required this.items, required this.selected, required this.onSelect});
  final List<(String, String)> items;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: DateChip(
                weekday: items[i].$1,
                day: items[i].$2,
                selected: i == selected,
                onTap: () => onSelect(i),
              ),
            ),
          ],
        ],
      );
}

class _KeyFact extends StatelessWidget {
  const _KeyFact(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: AppColors.base, borderRadius: BorderRadius.circular(Radii.md)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: AppText.numberM),
              const SizedBox(height: 2),
              Text(label, style: AppText.caption.secondary),
            ],
          ),
        ),
      );
}

/// Figma `Next Game Hero`.
class NextGameHero extends StatelessWidget {
  const NextGameHero({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onPay,
    required this.onDetails,
    this.labels = const HeroLabels(),
  });

  final String title;
  final String subtitle;
  final VoidCallback onPay;
  final VoidCallback onDetails;
  final HeroLabels labels;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Space.s20),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(Radii.xl),
        border: Border.all(color: AppColors.brand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(labels.eyebrow.toUpperCase(), style: AppText.overline.brand)),
            StatusBadge(BadgeKind.joined, labels.joined),
          ]),
          const SizedBox(height: 14),
          Text(title.toUpperCase(), style: AppText.displayL),
          const SizedBox(height: 2),
          Text(subtitle, style: AppText.bodyMStrong.secondary),
          const SizedBox(height: 14),
          Row(children: [
            _KeyFact(labels.time, labels.kickoff),
            const SizedBox(width: 8),
            _KeyFact('9/15', labels.players),
            const SizedBox(width: 8),
            _KeyFact('3', labels.teams),
          ]),
          const SizedBox(height: 14),
          MetaLine(LucideIcons.mapPin, labels.where, color: AppColors.textPrimary),
          const SizedBox(height: 14),
          Row(children: [
            Icon(LucideIcons.clock, size: 16, color: AppColors.warning),
            const SizedBox(width: 8),
            Expanded(child: Text(labels.countdown, style: AppText.labelS.c(AppColors.warning))),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: AppButton(labels.pay, onPressed: onPay)),
            const SizedBox(width: 8),
            AppButton(labels.details, type: ButtonType.secondary, onPressed: onDetails),
          ]),
        ],
      ),
    );
  }
}

/// Copy for the hero, so the Arabic Home can pass its own strings.
class HeroLabels {
  const HeroLabels({
    this.eyebrow = 'Your next game',
    this.joined = "You're in",
    this.time = '9:00 PM',
    this.kickoff = 'Kick-off',
    this.players = 'Players',
    this.teams = 'Teams',
    this.where = 'Tue, Dec 1 · District 5, New Cairo',
    this.countdown = 'Starts in 1 day 2 hrs · Pay by Mon 9 PM',
    this.pay = 'Pay 95 EGP',
    this.details = 'Details',
  });
  final String eyebrow, joined, time, kickoff, players, teams, where, countdown, pay, details;
}

/// Figma `Game Card`.
class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.when,
    required this.where,
    required this.joined,
    required this.capacity,
    required this.price,
    required this.ctaLabel,
    required this.onCta,
    this.badge,
    this.unitLabel = 'players',
    this.fillColor,
    this.sportTint,
    this.sportColor,
    this.ctaPrimary = true,
    this.stack = gameStack,
    this.extraCount = 5,
    this.onTap,
  });

  final String eyebrow, title, when, where, price, ctaLabel, unitLabel;
  final int joined, capacity;
  final StatusBadge? badge;
  final VoidCallback onCta;
  final VoidCallback? onTap;
  final Color? fillColor, sportTint, sportColor;
  final bool ctaPrimary;
  final List<Person> stack;
  final int extraCount;

  @override
  Widget build(BuildContext context) {
    final fill = capacity == 0 ? 0.0 : (joined / capacity).clamp(0.0, 1.0);
    return SurfaceCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            IconTile(SportIcon('Football', color: (sportColor ?? AppColors.brand)), size: 44, bg: (sportTint ?? AppColors.brandSoft), radius: Radii.md),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(eyebrow.toUpperCase(), style: AppText.overline.tertiary),
                const SizedBox(height: 2),
                Text(title, style: AppText.headingM),
              ]),
            ),
            ?badge,
          ]),
          const SizedBox(height: 14),
          MetaLine(LucideIcons.calendar, when),
          const SizedBox(height: 8),
          MetaLine(LucideIcons.mapPin, where),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$joined', style: AppText.numberM),
              const SizedBox(width: 4),
              Expanded(child: Text('/ $capacity $unitLabel', style: AppText.bodyM.secondary)),
              Text(price, style: AppText.numberM),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: fill,
              minHeight: 6,
              backgroundColor: AppColors.overlay,
              color: (fillColor ?? AppColors.brand),
            ),
          ),
          const SizedBox(height: 14),
          Row(children: [
            if (stack.isNotEmpty) ...[
              AvatarStack(stack),
              const SizedBox(width: 8),
              Text('+$extraCount', style: AppText.caption.secondary),
            ],
            const Spacer(),
            AppButton(
              ctaLabel,
              size: ButtonSize.s,
              type: ctaPrimary ? ButtonType.primary : ButtonType.secondary,
              onPressed: onCta,
            ),
          ]),
        ],
      ),
    );
  }
}
