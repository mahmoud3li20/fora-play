import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';

/// Back chevron that points the right way in RTL.
IconData backIcon(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft;

IconData forwardIcon(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight;

/// Figma `Top Bar`: ghost leading button, centred title, optional trailing.
class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({super.key, this.title = '', this.leading, this.onLeading, this.trailing});

  final String title;
  final IconData? leading;
  final VoidCallback? onLeading;
  final Widget? trailing;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 56,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          // Title is centred on the screen; trailing may be wider than 44
          // (e.g. a sport picker) without pushing the title off-centre.
          child: Stack(alignment: Alignment.center, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 56),
              child: Text(title, textAlign: TextAlign.center, style: AppText.headingM,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            Row(children: [
              CircleIconButton(
                leading ?? backIcon(context),
                ghost: true,
                tooltip: 'Back',
                onPressed: onLeading ?? () => Navigator.of(context).maybePop(),
              ),
              const Spacer(),
              ConstrainedBox(constraints: const BoxConstraints(minWidth: 44), child: trailing),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Rounded surface card with subtle border.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.s16),
    this.color,
    this.borderColor,
    this.radius = Radii.card,
    this.onTap,
    this.gradient,
    this.dashed = false,
    this.borderWidth = 1,
  });

  final double borderWidth;

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor ?? AppColors.borderSubtle, width: borderWidth),
    );
    Widget body = Padding(padding: padding, child: child);
    if (onTap != null) body = InkWell(onTap: onTap, customBorder: shape, child: body);
    return Ink(
      decoration: ShapeDecoration(
        color: gradient == null ? (color ?? AppColors.surface) : null,
        gradient: gradient,
        shape: shape,
      ),
      child: body,
    );
  }
}

/// Figma `Section Header`: Barlow italic uppercase title + optional "See all".
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.linkLabel, this.onLink, this.action});

  final String title;

  /// Optional compact control shown right after the title (e.g. a "+").
  final Widget? action;
  final String? linkLabel;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 28),
      child: Row(
        children: [
          Expanded(
            child: Row(children: [
              Flexible(child: Text(title.toUpperCase(), style: AppText.displayS)),
              if (action != null) ...[const SizedBox(width: 8), action!],
            ]),
          ),
          if (linkLabel != null)
            InkWell(
              onTap: onLink,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Row(children: [
                  Text(linkLabel!, style: AppText.labelS.brand),
                  const SizedBox(width: 2),
                  Icon(forwardIcon(context), size: 16, color: AppColors.brand),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small grey uppercase label above a list group ("ACCOUNT", "TODAY").
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Text(text.toUpperCase(), style: AppText.overline.tertiary),
      );
}

/// Rounded square tile behind an icon.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.size = 36, this.bg, this.fg, this.iconSize = 18, this.radius = 10});

  final Widget icon;
  final double size;
  final Color? bg;
  final Color? fg;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: (bg ?? AppColors.raised), borderRadius: BorderRadius.circular(radius)),
        alignment: Alignment.center,
        child: IconTheme(data: IconThemeData(color: (fg ?? AppColors.textPrimary), size: iconSize), child: icon),
      );
}

/// Figma `Settings Row`.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              IconTile(Icon(icon), fg: danger ? AppColors.danger : AppColors.textPrimary),
              const SizedBox(width: 14),
              Expanded(
                child: Text(title, style: AppText.bodyM.c(danger ? AppColors.danger : AppColors.textPrimary)),
              ),
              if (value != null) ...[
                Text(value!, style: AppText.bodyM.tertiary),
                const SizedBox(width: 8),
              ],
              Icon(forwardIcon(context), size: 18, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

/// A grouped list in a surface card.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup(this.children, {super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        padding: const EdgeInsets.all(4),
        radius: Radii.lg,
        child: Column(children: children),
      );
}

/// Figma `Stat Tile`.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.icon, required this.value, required this.label, this.big = false});

  final IconData icon;
  final String value;
  final String label;
  final bool big;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.brand),
          const SizedBox(height: 8),
          Text(value, style: big ? AppText.numberL : AppText.numberM.copyWith(fontSize: 24, height: 1.1)),
          const SizedBox(height: 2),
          Text(label, style: AppText.caption.secondary, maxLines: 2),
        ],
      ),
    );
  }
}

/// Figma `Segmented Control` (3 tabs).
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({super.key, required this.labels, required this.index, required this.onChanged});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(Radii.md)),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == index,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == index ? AppColors.raised : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.labelS.copyWith(
                        fontWeight: i == index ? FontWeight.w600 : FontWeight.w500,
                        color: i == index ? AppColors.textPrimary : AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Figma `Filter Chip`.
class PillChip extends StatelessWidget {
  const PillChip(this.label, {super.key, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: selected ? AppColors.textPrimary : AppColors.raised,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            child: Text(label, style: AppText.labelS.c(selected ? AppColors.onBrand : AppColors.textPrimary)),
          ),
        ),
      );
}

/// Bottom bar pinned above the home indicator.
class StickyActionBar extends StatelessWidget {
  const StickyActionBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.borderSubtle)),
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 12),
          child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: child),
        ),
      );
}

/// Info / note callout with leading icon.
class InfoNote extends StatelessWidget {
  const InfoNote(this.text, {super.key, this.icon = LucideIcons.info, this.bg, this.fg, this.iconColor});

  final String text;
  final IconData icon;
  final Color? bg;
  final Color? fg;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: (bg ?? AppColors.raised), borderRadius: BorderRadius.circular(Radii.md)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: iconColor ?? (fg ?? AppColors.textSecondary)),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: AppText.labelS.copyWith(fontWeight: FontWeight.w400, height: 1.4).c((fg ?? AppColors.textSecondary)))),
          ],
        ),
      );
}

/// Sport icons: Lucide where it exists, custom SVG (from Figma) otherwise.
class SportIcon extends StatelessWidget {
  const SportIcon(this.sport, {super.key, this.size = 24, this.color});
  final String sport;
  final double size;
  final Color? color;

  static const sports = ['Football', 'Padel', 'Basketball', 'Volleyball', 'Spike', 'Baseball'];

  @override
  Widget build(BuildContext context) {
    final file = switch (sport) {
      'Football' => 'ball',
      'Padel' => 'padel',
      'Basketball' => 'basketball',
      'Volleyball' => 'volleyball',
      'Spike' => 'spike',
      _ => 'baseball',
    };
    return SvgPicture.asset(
      'assets/icons/$file.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode((color ?? AppColors.textPrimary), BlendMode.srcIn),
    );
  }
}

void showDemoSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
}
