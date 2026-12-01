import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/theme_controller.dart';
import '../features/auth/login_screen.dart';
import '../features/chats/assistant_screen.dart';
import '../features/chats/chat_thread_screen.dart';
import '../features/chats/chats_screen.dart';
import '../features/chats/game_chat_screen.dart';
import '../features/game_day/add_guest_screen.dart';
import '../features/profile/payments_screen.dart';
import '../features/checkout/checkout_screen.dart';
import '../features/create/create_game_flow.dart';
import '../features/game_day/game_day_screen.dart';
import '../features/game_day/matches_screen.dart';
import '../features/game_day/players_screen.dart';
import '../features/game_day/teams_screen.dart';
import '../features/group/group_screen.dart';
import '../features/help/how_it_works_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/player/player_card_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/season/standings_screen.dart';
import '../features/settings/notification_settings_screen.dart';

/// Dev-only: `flutter run --dart-define=TOUR=true` steps through every
/// screen every [interval] so screenshots can be captured for QA.
/// Runs once in dark mode, then again in light mode.
const bool kScreenTour = bool.fromEnvironment('TOUR');

final tourNavigatorKey = GlobalKey<NavigatorState>();

void startScreenTour(
  ThemeController theme, {
  Duration interval = const Duration(seconds: 5),
}) {
  final pages = <Widget? Function()>[
    () => null, // home (shell)
    () => const PlayerCardScreen(),
    () => const PlayerCardScreen(initialSport: 'Padel'),
    () => const PlayerCardScreen(initialSport: 'Baseball'),
    () => const AddGuestScreen(),
    () => const PaymentsScreen(),
    () => const GameChatScreen(),
    () => const GameDayScreen(),
    () => const PlayersScreen(),
    () => const TeamsScreen(),
    () => const MatchesScreen(),
    () => const MatchesScreen(initialTab: 1),
    () => const StandingsScreen(),
    () => const PlayerCardScreen(),
    () => const GroupScreen(),
    () => const NotificationsScreen(),
    () => const NotificationSettingsScreen(),
    () => const CheckoutScreen(),
    () => const ChatsScreen(standalone: true),
    () => const ChatThreadScreen(),
    () => const AssistantScreen(),
    () => const EditProfileScreen(),
    () => const HowItWorksScreen(),
    () => const LoginScreen(),
    () => const CreateGameFlow(),
  ];
  var i = 0;
  var pass = 0;
  theme.set(ThemePref.dark);
  Timer.periodic(interval, (t) {
    final nav = tourNavigatorKey.currentState;
    if (nav == null) return;
    if (i >= pages.length) {
      if (++pass > 1) {
        t.cancel();
        return;
      }
      i = 0;
      theme.set(ThemePref.light);
    }
    nav.popUntil((r) => r.isFirst);
    final page = pages[i++]();
    if (page != null) nav.push(MaterialPageRoute(builder: (_) => page));
  });
}
