import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

enum ButtonType { primary, secondary, tertiary, destructive }

enum ButtonSize { l, s }

/// Figma `Button` component (Type × Size).
class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.size = ButtonSize.l,
    this.icon,
    this.expand = false,
    this.foreground,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonType type;
  final ButtonSize size;
  final IconData? icon;
  final bool expand;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final isL = size == ButtonSize.l;
    final disabled = onPressed == null;
    var (bg, fg, border) = switch (type) {
      ButtonType.primary => (AppColors.brand, AppColors.onBrand, null),
      ButtonType.secondary => (AppColors.raised, AppColors.textPrimary, AppColors.borderStrong),
      ButtonType.tertiary => (Colors.transparent, AppColors.brand, null),
      ButtonType.destructive => (AppColors.dangerSoft, AppColors.danger, null),
    };
    if (disabled) (bg, fg, border) = (AppColors.overlay, AppColors.textTertiary, null);
    final color = disabled ? fg : (foreground ?? fg);
    final radius = BorderRadius.circular(isL ? Radii.md : 999);
    final style = (isL ? AppText.labelM : AppText.labelS).c(color);

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: isL ? 20 : 16, color: color),
          const SizedBox(width: Space.s8),
        ],
        Flexible(child: Text(label, style: style, maxLines: 1, overflow: TextOverflow.ellipsis)),
      ],
    );

    return Semantics(
      button: true,
      enabled: !disabled,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: border == null ? BorderSide.none : BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          highlightColor: type == ButtonType.primary ? AppColors.brandPressed : null,
          child: Container(
            height: isL ? 52 : 36,
            padding: EdgeInsets.symmetric(horizontal: isL ? Space.s20 : Space.s16),
            child: Center(widthFactor: expand ? null : 1, child: content),
          ),
        ),
      ),
    );
  }
}

/// Figma `Icon Button` (Filled = raised circle, Ghost = transparent). 44pt.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton(
    this.icon, {
    super.key,
    required this.onPressed,
    this.ghost = false,
    this.tooltip,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool ghost;
  final String? tooltip;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: ghost ? Colors.transparent : AppColors.raised,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: ghost ? 24 : 20, color: AppColors.textPrimary),
        ),
      ),
    );
    return Tooltip(
      message: tooltip ?? '',
      child: badge
          ? Stack(clipBehavior: Clip.none, children: [
              button,
              PositionedDirectional(
                top: 4,
                end: 4,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.brand,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.base, width: 2),
                  ),
                ),
              ),
            ])
          : button,
    );
  }
}
