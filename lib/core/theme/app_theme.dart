import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text.dart';

/// Spacing & radius tokens (Figma `Layout` collection).
abstract final class Space {
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;
}

abstract final class Radii {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const card = 20.0;
  static const xl = 24.0;
}

ThemeData buildAppTheme() {
  final dark = AppColors.isDark;
  final base = ThemeData(brightness: dark ? Brightness.dark : Brightness.light, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.base,
    colorScheme: (dark ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
      primary: AppColors.brand,
      onPrimary: AppColors.onBrand,
      secondary: AppColors.teal,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
    ),
    splashFactory: InkSparkle.splashFactory,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.brand,
      selectionColor: AppColors.brandSoft,
      selectionHandleColor: AppColors.brand,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.overlay,
      contentTextStyle: AppText.bodyMStrong,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      dragHandleColor: AppColors.borderStrong,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
      ),
    ),
    dialogTheme: DialogThemeData(backgroundColor: AppColors.surface),
  );
}
