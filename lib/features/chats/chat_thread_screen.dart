import 'package:flutter/material.dart';

import '../../core/widgets/avatar.dart';
import '../../data/sample_data.dart';
import 'chat_widgets.dart';

/// Direct message thread (redesign of the "Admin A · Direct message" screen).
/// Sample conversation; sending only adds the bubble locally.
class ChatThreadScreen extends StatefulWidget {
  const ChatThreadScreen({super.key, this.person = People.adel, this.subtitle = 'Group admin · D5 Pickup & Play'});
  final Person person;
  final String subtitle;

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final _sent = <String>[];
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    Widget them(String t, String time) =>
        MessageBubble(mine: false, sender: p, senderName: p.name, text: t, time: time);
    Widget me(String t, String time) => MessageBubble(mine: true, text: t, time: time);
    return Scaffold(
      appBar: ChatHeader(avatar: Avatar(p), title: p.name, subtitle: widget.subtitle),
      body: Column(children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            reverse: true,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            children: [
              // reverse: newest first
              for (final s in _sent.reversed) me(s, 'now'),
              me('تمام، شكراً يا كابتن 🙏', '11:52 PM'),
              them('Fixed! Your assist is on the match card now 👇', '11:50 PM'),
              const MessageBubble(mine: false, sender: People.adel, senderName: 'Adel Abdo', showSender: false,
                  time: '11:50 PM', child: MatchResultCard()),
              const DateDivider('Nov 24'),
              them('Not fixed yet, but we’re on it. You registered for that game before you joined the group, so the stat didn’t attach to you.', '12:31 PM'),
              const DateDivider('Nov 10'),
              me('Hey! My assist from Sunday’s game isn’t showing on my card', '3:22 PM'),
              const DateDivider('Nov 9'),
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
