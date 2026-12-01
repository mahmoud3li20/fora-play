import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';
import 'chat_widgets.dart';

/// Tutler, the AI assistant (redesign). Answers are canned — nothing is sent
/// to a model in this prototype. Instead of the old "having trouble
/// thinking" dead end, a reply always offers a next step.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _Msg {
  const _Msg(this.mine, this.text, {this.action});
  final bool mine;
  final String text;
  final String? action;
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _msgs = <_Msg>[
    _Msg(true, 'I missed an assist that wasn’t recorded in my last match'),
    _Msg(false, 'Annoying! I found Game Day 1, Match 2 (Navy 3 – 2 White). I can send a correction to the group admin with the details filled in.',
        action: 'Report missing assist'),
  ];
  bool _typing = false;
  final _scroll = ScrollController();
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _ask(String q) {
    setState(() {
      _msgs.add(_Msg(true, q));
      _typing = true;
    });
    _timer = Timer(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      setState(() {
        _typing = false;
        _msgs.add(const _Msg(false,
            'This is a prototype, so I can’t look that up yet. In the real app, the answer would appear right here.'));
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: AppColors.tealSoft, shape: BoxShape.circle),
      child: Icon(LucideIcons.bot, color: AppColors.teal, size: 22),
    );
    final small = Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(color: AppColors.tealSoft, shape: BoxShape.circle),
      child: Icon(LucideIcons.bot, color: AppColors.teal, size: 16),
    );
    return Scaffold(
      appBar: ChatHeader(avatar: avatar, title: 'Tutler', subtitle: 'AI assistant · answers in seconds', subtitleColor: AppColors.teal),
      body: Column(children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            reverse: true,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            children: [
              if (_typing) _Typing(avatar: small),
              for (final m in _msgs.reversed)
                MessageBubble(
                  mine: m.mine,
                  senderName: 'Tutler',
                  senderAvatar: small,
                  time: '5:23 PM',
                  text: m.text,
                ),
              const DateDivider('Today'),
              _Welcome(avatar: small, onAsk: _ask),
            ],
          ),
        ),
        if (_msgs.any((m) => m.action != null))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(children: [
              Expanded(
                child: AppButton('Report missing assist', size: ButtonSize.s, icon: LucideIcons.flag,
                    onPressed: () => showDemoSnack(context, 'Correction sent to the group admin (demo)')),
              ),
              const SizedBox(width: 8),
              AppButton('Not now', size: ButtonSize.s, type: ButtonType.secondary,
                  onPressed: () => setState(() => _msgs.removeWhere((m) => m.action != null))),
            ]),
          ),
        Composer(accent: AppColors.teal, onSend: _ask),
      ]),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.avatar, required this.onAsk});
  final Widget avatar;
  final ValueChanged<String> onAsk;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MessageBubble(
          mine: false,
          senderName: 'Tutler',
          senderAvatar: avatar,
          time: '12:00 AM',
          text: 'I’m Tutler, your digital butler. I keep track of everything you forget: scores, standings, who showed up, and who talked big and delivered nothing.\n\nAsk me how the app works or about your stats. I’ll be watching either way.',
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 40, top: 6, bottom: 4),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final q in const ['My stats this season', 'How do standings work?', 'Report a missing stat', 'Find a game this week'])
              ActionChip(
                label: Text(q, style: AppText.labelS.c(AppColors.teal)),
                backgroundColor: AppColors.tealSoft,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                onPressed: () => onAsk(q),
              ),
          ]),
        ),
      ]);
}

class _Typing extends StatefulWidget {
  const _Typing({required this.avatar});
  final Widget avatar;

  @override
  State<_Typing> createState() => _TypingState();
}

class _TypingState extends State<_Typing> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          widget.avatar,
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(Radii.lg)),
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) => Row(children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.teal.withValues(alpha: ((_c.value * 3 - i) % 3) < 1 ? 1 : 0.35),
                    ),
                  ),
              ]),
            ),
          ),
        ]),
      );
}
