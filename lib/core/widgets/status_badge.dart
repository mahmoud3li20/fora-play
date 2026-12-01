import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

enum BadgeKind { open, joined, paid, unpaid, waitlist, live, finished, warning, failed, refund }

/// Figma `Status Badge`. Status is always icon/dot + words, never colour only.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.kind, this.label, {super.key});

  final BadgeKind kind;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData? icon) = switch (kind) {
      BadgeKind.open => (AppColors.brandSoft, AppColors.brand, null),
      BadgeKind.joined => (AppColors.successSoft, AppColors.success, LucideIcons.check),
      BadgeKind.paid => (AppColors.successSoft, AppColors.success, LucideIcons.check),
      BadgeKind.unpaid => (AppColors.warningSoft, AppColors.warning, LucideIcons.wallet),
      BadgeKind.waitlist => (AppColors.warningSoft, AppColors.warning, LucideIcons.clock),
      BadgeKind.live => (AppColors.dangerSoft, AppColors.danger, null),
      BadgeKind.finished => (AppColors.overlay, AppColors.textSecondary, null),
      BadgeKind.warning => (AppColors.warningSoft, AppColors.warning, null),
      BadgeKind.failed => (AppColors.dangerSoft, AppColors.danger, LucideIcons.circleX),
      BadgeKind.refund => (AppColors.tealSoft, AppColors.teal, LucideIcons.history),
    };
    final hasDot = icon == null && kind != BadgeKind.finished;
    return Container(
      height: 24,
      padding: const EdgeInsetsDirectional.only(start: 8, end: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
          if (hasDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
          ],
          Text(label, style: AppText.labelS.c(fg)),
        ],
      ),
    );
  }
}
