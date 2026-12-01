import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/sample_data.dart';
import 'chat_widgets.dart';

/// Group / game chat for D5 Pickup & Play, with the next game pinned on top.
class GameChatScreen extends StatefulWidget {
  const GameChatScreen({super.key});

  @override
  State<GameChatScreen> createState() => _GameChatScreenState();
}

class _GameChatScreenState extends State<GameChatScreen> {
  final _sent = <String>[];
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget them(Person p, String t, String time, {bool showSender = true}) =>
        MessageBubble(mine: false, sender: p, senderName: p.name, text: t, time: time, showSender: showSender);
    Widget me(String t, String time) => MessageBubble(mine: true, text: t, time: time);

    return Scaffold(
      appBar: const ChatHeader(
        avatar: Avatar(People.groupD5),
        title: 'D5 Pickup & Play',
        subtitle: '245 members · 9 in Game Day 1',
      ),
      body: Column(children: [
        _PinnedGame(onTap: () => Nav.gameDay(context)),
        Expanded(
          child: ListView(
            controller: _scroll,
            reverse: true,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            children: [
              for (final s in _sent.reversed) me(s, 'now'),
              them(People.ziad, 'Count me in for the Navy shirt 💙', '8:14 PM'),
              them(People.ahmedSamir, 'White again 😤 let’s defend the title', '8:09 PM'),
              MessageBubble(
                mine: false,
                sender: People.adel,
                senderName: 'Adel Abdo',
                showSender: false,
                time: '8:01 PM',
                child: _TeamsOutCard(onTap: () => Nav.teams(context)),
              ),
              MessageBubble(mine: false, sender: People.adel, senderName: 'Adel Abdo · Admin',
                  text: 'Teams are out for Game Day 1 👀', time: '8:01 PM'),
              const DateDivider('Today'),
              me('Paid ✅ see you Tuesday', '10:40 PM'),
              them(People.hossam, 'Who’s bringing the ball?', '10:12 PM'),
              them(People.adel, 'Sure — add them from the game page before Thu 1 PM 👍', '9:59 PM'),
              them(People.salma, 'Can I bring a friend as a guest?', '9:58 PM'),
              const DateDivider('Yesterday'),
            ],
          ),
        ),
        Composer(onSend: (v) {
          setState(() => _sent.add(v));
          _scroll.animateTo(0, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
        }),
      ]),
    );
  }
}

class _PinnedGame extends StatelessWidget {
  const _PinnedGame({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surface,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.borderSubtle))),
            child: Row(children: [
              Icon(LucideIcons.pin, size: 16, color: AppColors.brand),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Game Day 1 · Tue, Dec 1 · 9:00 PM', style: AppText.labelS),
                  Text('District 5 Courts · 9/15 joined', style: AppText.caption.secondary),
                ]),
              ),
              const StatusBadge(BadgeKind.joined, "You're in"),
              const SizedBox(width: 4),
              Icon(forwardIcon(context), size: 18, color: AppColors.textTertiary),
            ]),
          ),
        ),
      );
}

class _TeamsOutCard extends StatelessWidget {
  const _TeamsOutCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 230,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.raised, borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('GAME DAY 1 · TEAMS', style: AppText.overline.brand),
            const SizedBox(height: 8),
            for (final (name, color) in [
              ('White', AppColors.kitWhite),
              ('Navy', AppColors.kitNavy),
              ('Blue', AppColors.kitBlue),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(name, style: AppText.bodyMStrong)),
                  Text('5 players', style: AppText.caption.tertiary),
                ]),
              ),
            const SizedBox(height: 6),
            Row(children: [
              Text('See line-ups', style: AppText.labelS.brand),
              const SizedBox(width: 2),
              Icon(forwardIcon(context), size: 14, color: AppColors.brand),
            ]),
          ]),
        ),
      );
}
