import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Gold / silver / bronze for places 1–3.
Color? medalColor(int place) => switch (place) {
      1 => const Color(0xFFF2B705),
      2 => const Color(0xFFB4BCC6),
      3 => const Color(0xFFCD7F45),
      _ => null,
    };

String ordinal(int place) => switch (place) { 1 => '1st', 2 => '2nd', 3 => '3rd', _ => '${place}th' };

/// Round gold/silver/bronze medal. Shows "1st"/"2nd"/"3rd"; with
/// [cupForWinner] the 1st-place medal shows a cup instead.
class PlaceMedal extends StatelessWidget {
  const PlaceMedal(this.place, {super.key, this.size = 34, this.cupForWinner = false, this.ring = true});
  final int place;
  final double size;
  final bool cupForWinner;

  /// Surface-coloured ring so the medal reads when it overlaps a border.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1A1517);
    final color = medalColor(place) ?? AppColors.overlay;
    return Semantics(
      label: place == 1 ? 'First place' : place == 2 ? 'Second place' : place == 3 ? 'Third place' : ordinal(place),
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(color, Colors.white, 0.35)!, color],
          ),
          border: ring ? Border.all(color: AppColors.surface, width: 2) : null,
          boxShadow: ring ? [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 10)] : null,
        ),
        child: place == 1 && cupForWinner
            ? Icon(LucideIcons.trophy, size: size * 0.47, color: ink)
            : Text(ordinal(place),
                style: AppText.labelS.copyWith(color: ink, fontSize: size * 0.32, fontWeight: FontWeight.w800, height: 1)),
      ),
    );
  }
}
