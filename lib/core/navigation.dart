import 'package:flutter/material.dart';

import '../features/auth/login_screen.dart';
import '../features/chats/assistant_screen.dart';
import '../features/chats/chat_thread_screen.dart';
import '../features/chats/chats_screen.dart';
import '../features/chats/game_chat_screen.dart';
import '../features/checkout/checkout_screen.dart';
import '../features/create/create_game_flow.dart';
import '../features/game_day/add_guest_screen.dart';
import '../features/game_day/game_day_screen.dart';
import '../features/game_day/matches_screen.dart';
import '../features/game_day/players_screen.dart';
import '../features/game_day/teams_screen.dart';
import '../features/group/group_screen.dart';
import '../features/help/how_it_works_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/player/player_card_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/profile/payments_screen.dart';
import '../features/season/standings_screen.dart';
import '../features/settings/notification_settings_screen.dart';

/// All pushes in one place so the flow is easy to follow.
abstract final class Nav {
  static Future<T?> _push<T>(BuildContext c, Widget page) =>
      Navigator.of(c).push<T>(MaterialPageRoute(builder: (_) => page));

  static void gameDay(BuildContext c) => _push(c, const GameDayScreen());
  static void players(BuildContext c) => _push(c, const PlayersScreen());
  static void teams(BuildContext c) => _push(c, const TeamsScreen());
  static void matches(BuildContext c, {int tab = 0}) => _push(c, MatchesScreen(initialTab: tab));
  static void standings(BuildContext c) => _push(c, const StandingsScreen());
  static void playerCard(BuildContext c) => _push(c, const PlayerCardScreen());
  static void group(BuildContext c) => _push(c, const GroupScreen());
  static void notifications(BuildContext c) => _push(c, const NotificationsScreen());
  static void checkout(BuildContext c) => _push(c, const CheckoutScreen());
  static void chats(BuildContext c) => _push(c, const ChatsScreen(standalone: true));
  static void chatThread(BuildContext c) => _push(c, const ChatThreadScreen());
  static void gameChat(BuildContext c) => _push(c, const GameChatScreen());
  static void addGuest(BuildContext c) => _push(c, const AddGuestScreen());
  static void payments(BuildContext c) => _push(c, const PaymentsScreen());
  static void assistant(BuildContext c) => _push(c, const AssistantScreen());
  static void editProfile(BuildContext c) => _push(c, const EditProfileScreen());
  static void notificationSettings(BuildContext c) => _push(c, const NotificationSettingsScreen());
  static void howItWorks(BuildContext c) => _push(c, const HowItWorksScreen());

  /// Log out: back to the login screen, clearing the stack.
  static void logOut(BuildContext c) => Navigator.of(c, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false,
      );

  /// Create game opens as a full-screen modal flow.
  static void createGame(BuildContext c) => Navigator.of(c, rootNavigator: true).push(
        MaterialPageRoute(fullscreenDialog: true, builder: (_) => const CreateGameFlow()),
      );
}
