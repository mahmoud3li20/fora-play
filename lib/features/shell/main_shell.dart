import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/l10n/locale_scope.dart';
import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../chats/chats_screen.dart';
import '../games/games_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';

/// Bottom tab shell — Figma `Tab Bar` (Home · Games · + · Chats · Profile).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  void _go(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(onOpenProfile: () => _go(3)),
          const GamesScreen(),
          const ChatsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _TabBar(index: _tab, onTap: _go),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    Widget item(int i, IconData icon, String label) {
      final active = i == index;
      final color = active ? AppColors.brand : AppColors.textTertiary;
      return Expanded(
        child: Semantics(
          selected: active,
          button: true,
          label: label,
          child: InkResponse(
            onTap: () => onTap(i),
            // Smaller, softer ripple that stays around the icon.
            radius: 24,
            splashColor: AppColors.brand.withValues(alpha: 0.10),
            highlightColor: Colors.transparent,
            child: Padding(
              // Tab = 24 icon + 4 gap + 16 label = 44pt; 9pt top centres it in the
              // 62pt bar, same as the 44pt + button.
              padding: const EdgeInsets.only(top: 9),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, size: 24, color: color),
                const SizedBox(height: 4),
                Text(label, style: AppText.caption.c(color), maxLines: 1),
              ]),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              item(0, LucideIcons.house, context.tr('Home', 'الرئيسية')),
              item(1, LucideIcons.calendar, context.tr('Games', 'مبارياتي')),
              Expanded(
                // 9pt + 44pt button + 9pt → vertically centred in the 62pt bar.
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 9),
                    child: Semantics(
                      button: true,
                      label: context.tr('Create a game', 'إنشاء مباراة'),
                      child: Material(
                        color: AppColors.brand,
                        borderRadius: BorderRadius.circular(15),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Nav.createGame(context),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(LucideIcons.plus, color: AppColors.onBrand),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              item(2, LucideIcons.messageCircle, context.tr('Chats', 'المحادثات')),
              item(3, LucideIcons.user, context.tr('Profile', 'حسابي')),
            ],
          ),
        ),
      ),
    );
  }
}
