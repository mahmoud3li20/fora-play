import 'package:flutter/widgets.dart';

import 'app_colors.dart';

enum ThemePref { system, light, dark }

/// Light / dark / follow-system switch. Updates [AppColors.current] and
/// asks the app to repaint every widget, so screens keep their state.
class ThemeController extends ChangeNotifier {
  ThemePref _pref = ThemePref.dark;
  ThemePref get pref => _pref;

  Brightness resolve(Brightness platform) => switch (_pref) {
        ThemePref.system => platform,
        ThemePref.light => Brightness.light,
        ThemePref.dark => Brightness.dark,
      };

  void set(ThemePref value) {
    if (value == _pref) return;
    _pref = value;
    notifyListeners();
  }
}

class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({super.key, required ThemeController controller, required super.child})
      : super(notifier: controller);

  static ThemeController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeScope>()!.notifier!;
}

/// Apply [palette] and mark every element dirty (like a hot reload), so
/// widgets that read [AppColors] directly pick up the new colours.
void applyPalette(Palette palette) {
  if (identical(AppColors.current, palette)) return;
  AppColors.current = palette;
  void rebuild(Element e) {
    e.markNeedsBuild();
    e.visitChildren(rebuild);
  }

  final root = WidgetsBinding.instance.rootElement;
  if (root != null) rebuild(root);
}
