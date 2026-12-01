import 'package:flutter/widgets.dart';

/// Very small language switch for the prototype (English ⇄ Arabic RTL).
///
/// Home, Standings and the tab bar have Arabic copy from the Figma
/// "05 · Arabic" page; every other screen mirrors its layout to RTL and
/// keeps English copy until translations exist.
class LocaleController extends ChangeNotifier {
  bool _arabic = false;
  bool get isArabic => _arabic;

  void toggle() {
    _arabic = !_arabic;
    notifyListeners();
  }
}

class LocaleScope extends InheritedNotifier<LocaleController> {
  const LocaleScope({super.key, required LocaleController controller, required super.child})
      : super(notifier: controller);

  static LocaleController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LocaleScope>()!.notifier!;
}

extension Tr on BuildContext {
  bool get isArabic => LocaleScope.of(this).isArabic;

  /// Picks the Arabic string when Arabic is on.
  String tr(String en, String ar) => isArabic ? ar : en;
}
