import 'package:flutter/material.dart';

/// One full set of colour tokens. Mirrors the Figma `Color` collection
/// (file jLMlxo9G75OgaQLdTRiGCF) — Dark and Light modes.
class Palette {
  const Palette({
    required this.brightness,
    required this.base,
    required this.surface,
    required this.raised,
    required this.overlay,
    required this.borderSubtle,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.onBrand,
    required this.brand,
    required this.brandPressed,
    required this.brandSoft,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.teal,
    required this.tealSoft,
    required this.kitWhite,
    required this.heroGradient,
  });

  final Brightness brightness;
  final Color base, surface, raised, overlay, borderSubtle, borderStrong;
  final Color textPrimary, textSecondary, textTertiary, onBrand;
  final Color brand, brandPressed, brandSoft;
  final Color success, successSoft, warning, warningSoft, danger, dangerSoft;
  final Color teal, tealSoft, kitWhite;
  final Gradient heroGradient;

  /// "Cairo sunset" — dark (default).
  static const dark = Palette(
    brightness: Brightness.dark,
    base: Color(0xFF121012),
    surface: Color(0xFF1B181A),
    raised: Color(0xFF252124),
    overlay: Color(0xFF2F2A2D),
    borderSubtle: Color(0xFF2A2528),
    borderStrong: Color(0xFF3A3437),
    textPrimary: Color(0xFFF7F3F2),
    textSecondary: Color(0xFFC9C1C3),
    textTertiary: Color(0xFF9A9195),
    onBrand: Color(0xFF121012),
    brand: Color(0xFFFF7A3D),
    brandPressed: Color(0xFFE5662C),
    brandSoft: Color(0xFF382119),
    success: Color(0xFF3DD68C),
    successSoft: Color(0xFF193026),
    warning: Color(0xFFFFC23D),
    warningSoft: Color(0xFF382C19),
    danger: Color(0xFFFF4D6D),
    dangerSoft: Color(0xFF381A21),
    teal: Color(0xFF22C7C2),
    tealSoft: Color(0xFF15302F),
    kitWhite: Color(0xFFEDEAE8),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF753317), Color(0xFF161213)],
      stops: [0, 0.71],
    ),
  );

  /// "Cairo sunset" — light. Deeper orange so white text on it passes AA.
  static const light = Palette(
    brightness: Brightness.light,
    base: Color(0xFFFAF6F4),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFF2ECE9),
    overlay: Color(0xFFE7DFDB),
    borderSubtle: Color(0xFFEDE6E2),
    borderStrong: Color(0xFFD8CEC9),
    textPrimary: Color(0xFF1A1517),
    textSecondary: Color(0xFF4D4447),
    textTertiary: Color(0xFF6E6468),
    onBrand: Color(0xFFFFFFFF),
    brand: Color(0xFFC24A12),
    brandPressed: Color(0xFFA33D0D),
    brandSoft: Color(0xFFFCE6DA),
    success: Color(0xFF138A55),
    successSoft: Color(0xFFDDF3E8),
    warning: Color(0xFF9A6200),
    warningSoft: Color(0xFFFBF0D4),
    danger: Color(0xFFC91F44),
    dangerSoft: Color(0xFFFBE1E6),
    teal: Color(0xFF0B827E),
    tealSoft: Color(0xFFDDF2F1),
    kitWhite: Color(0xFFDAD5D2),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFD9C4), Color(0xFFFFF8F4)],
      stops: [0, 0.75],
    ),
  );
}

/// Active colour tokens. Read through getters so the whole app follows the
/// current light/dark palette (see `ThemeController`).
abstract final class AppColors {
  static Palette current = Palette.dark;
  static bool get isDark => current.brightness == Brightness.dark;

  static Color get base => current.base;
  static Color get surface => current.surface;
  static Color get raised => current.raised;
  static Color get overlay => current.overlay;
  static Color get borderSubtle => current.borderSubtle;
  static Color get borderStrong => current.borderStrong;
  static Color get textPrimary => current.textPrimary;
  static Color get textSecondary => current.textSecondary;
  static Color get textTertiary => current.textTertiary;
  static Color get onBrand => current.onBrand;
  static Color get brand => current.brand;
  static Color get brandPressed => current.brandPressed;
  static Color get brandSoft => current.brandSoft;
  static Color get success => current.success;
  static Color get successSoft => current.successSoft;
  static Color get warning => current.warning;
  static Color get warningSoft => current.warningSoft;
  static Color get danger => current.danger;
  static Color get dangerSoft => current.dangerSoft;
  static Color get teal => current.teal;
  static Color get tealSoft => current.tealSoft;
  static Gradient get heroGradient => current.heroGradient;

  // Team kits (same in both modes, except white needs contrast on light).
  static const kitNavy = Color(0xFF4166F5);
  static Color get kitWhite => current.kitWhite;
  static const kitBlue = Color(0xFF38B6F2);
}
