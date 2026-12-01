import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/l10n/locale_scope.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'dev/screen_tour.dart';
import 'features/shell/main_shell.dart';
import 'features/splash/splash_screen.dart';

class ForaApp extends StatefulWidget {
  const ForaApp({super.key});

  @override
  State<ForaApp> createState() => _ForaAppState();
}

class _ForaAppState extends State<ForaApp> with WidgetsBindingObserver {
  final _locale = LocaleController();
  final _theme = ThemeController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _theme.addListener(_syncPalette);
    if (kScreenTour) startScreenTour(_theme);
  }

  @override
  void didChangePlatformBrightness() => _syncPalette();

  void _syncPalette() {
    final platform = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    applyPalette(_theme.resolve(platform) == Brightness.dark ? Palette.dark : Palette.light);
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _locale.dispose();
    _theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _theme,
      child: LocaleScope(
        controller: _locale,
        child: ListenableBuilder(
          listenable: _locale,
          builder: (context, _) => MaterialApp(
            title: 'Fora Play',
            debugShowCheckedModeBanner: false,
            navigatorKey: tourNavigatorKey,
            theme: buildAppTheme(),
            themeAnimationDuration: Duration.zero,
            builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: AppColors.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
              // Flip the whole UI for Arabic.
              child: Directionality(
                textDirection: _locale.isArabic ? TextDirection.rtl : TextDirection.ltr,
                child: child!,
              ),
            ),
            home: kScreenTour ? const MainShell() : const SplashScreen(),
          ),
        ),
      ),
    );
  }
}
