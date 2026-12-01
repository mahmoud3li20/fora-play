import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Text styles from the Figma file. Barlow Condensed is used for display
/// headings and numbers, Plus Jakarta Sans for body text, and Cairo as the
/// fallback for Arabic glyphs.
abstract final class AppText {
  static final List<String> _arabic = [GoogleFonts.cairo().fontFamily!];

  static TextStyle _jakarta(double size, FontWeight w, double height,
          [double spacing = 0]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: w,
        height: height / size,
        letterSpacing: spacing,
      ).copyWith(fontFamilyFallback: _arabic);

  static TextStyle _barlow(double size, FontWeight w, double height,
          {bool italic = false, double spacing = 0}) =>
      GoogleFonts.barlowCondensed(
        fontSize: size,
        fontWeight: w,
        height: height / size,
        letterSpacing: spacing,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      ).copyWith(fontFamilyFallback: _arabic);

  // Display (uppercase is applied by callers)
  static final _displayXL = _barlow(40, FontWeight.w800, 42, italic: true);
  static TextStyle get displayXL => _displayXL.copyWith(color: AppColors.textPrimary);
  static final _displayL = _barlow(32, FontWeight.w800, 34, italic: true);
  static TextStyle get displayL => _displayL.copyWith(color: AppColors.textPrimary);
  static final _displayM = _barlow(24, FontWeight.w700, 26, italic: true, spacing: 0.2);
  static TextStyle get displayM => _displayM.copyWith(color: AppColors.textPrimary);
  static final _displayS = _barlow(18, FontWeight.w700, 20, italic: true, spacing: 0.4);
  static TextStyle get displayS => _displayS.copyWith(color: AppColors.textPrimary);

  // Numbers
  static final _numberXL = _barlow(36, FontWeight.w700, 38);
  static TextStyle get numberXL => _numberXL.copyWith(color: AppColors.textPrimary);
  static final _numberL = _barlow(28, FontWeight.w600, 30);
  static TextStyle get numberL => _numberL.copyWith(color: AppColors.textPrimary);
  static final _numberM = _barlow(20, FontWeight.w600, 22);
  static TextStyle get numberM => _numberM.copyWith(color: AppColors.textPrimary);

  // Body
  static final _headingM = _jakarta(17, FontWeight.w700, 22, -0.1);
  static TextStyle get headingM => _headingM.copyWith(color: AppColors.textPrimary);
  static final _headingS = _jakarta(15, FontWeight.w600, 20);
  static TextStyle get headingS => _headingS.copyWith(color: AppColors.textPrimary);
  static final _bodyL = _jakarta(16, FontWeight.w400, 22);
  static TextStyle get bodyL => _bodyL.copyWith(color: AppColors.textPrimary);
  static final _bodyM = _jakarta(14, FontWeight.w400, 20);
  static TextStyle get bodyM => _bodyM.copyWith(color: AppColors.textPrimary);
  static final _bodyMStrong = _jakarta(14, FontWeight.w600, 20);
  static TextStyle get bodyMStrong => _bodyMStrong.copyWith(color: AppColors.textPrimary);
  static final _labelM = _jakarta(15, FontWeight.w700, 20, 0.1);
  static TextStyle get labelM => _labelM.copyWith(color: AppColors.textPrimary);
  static final _labelS = _jakarta(13, FontWeight.w600, 16, 0.1);
  static TextStyle get labelS => _labelS.copyWith(color: AppColors.textPrimary);
  static final _caption = _jakarta(12, FontWeight.w500, 16, 0.1);
  static TextStyle get caption => _caption.copyWith(color: AppColors.textPrimary);
  static final _overline = _jakarta(11, FontWeight.w700, 14, 0.8);
  static TextStyle get overline => _overline.copyWith(color: AppColors.textPrimary);
}

extension TextStyleX on TextStyle {
  TextStyle c(Color color) => copyWith(color: color);
  TextStyle get secondary => copyWith(color: AppColors.textSecondary);
  TextStyle get tertiary => copyWith(color: AppColors.textTertiary);
  TextStyle get brand => copyWith(color: AppColors.brand);
}
