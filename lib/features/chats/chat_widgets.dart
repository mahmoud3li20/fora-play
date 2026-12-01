import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';
import '../../data/sample_data.dart';

final _arabic = RegExp(r'[؀-ۿ]');

/// Text direction per message, so Arabic bubbles read right-to-left even in
/// an English UI (and vice versa).
TextDirection directionOf(String text) =>
    _arabic.hasMatch(text) ? TextDirection.rtl : TextDirection.ltr;

/// Chat header: back, avatar, name + subtitle, search.
class ChatHeader extends StatelessWidget implements PreferredSizeWidget {
  const ChatHeader({super.key, required this.avatar, required this.title, required this.subtitle, this.subtitleColor});
  final Widget avatar;
  final String title, subtitle;
  final Color? subtitleColor;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.borderSubtle))),
          child: Row(children: [
            CircleIconButton(backIcon(context), ghost: true, tooltip: 'Back',
                onPressed: () => Navigator.of(context).maybePop()),
            avatar,
            const SizedBox(width: 10),
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.headingM, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(subtitle, style: AppText.caption.c(subtitleColor ?? AppColors.textTertiary)),
              ]),
            ),
            CircleIconButton(LucideIcons.search, ghost: true, tooltip: 'Search in chat',
                onPressed: () => showDemoSnack(context, 'Search in chat (demo)')),
          ]),
        ),
      );
}

class DateDivider extends StatelessWidget {
  const DateDivider(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.raised, borderRadius: BorderRadius.circular(999)),
            child: Text(label, style: AppText.caption.secondary),
          ),
        ),
      );
}

/// One message. Outgoing = brand-soft on the end side; incoming = surface
/// with the sender's avatar and name on the start side.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.mine,
    required this.time,
    this.text,
    this.sender,
    this.senderName,
    this.senderAvatar,
    this.child,
    this.showSender = true,
  });

  final bool mine;
  final String time;
  final String? text;
  final Person? sender;
  final String? senderName;
  final Widget? senderAvatar;
  final Widget? child;
  final bool showSender;

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.sizeOf(context).width * 0.78;
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxW),
      padding: EdgeInsets.fromLTRB(12, child != null ? 8 : 10, 12, 8),
      decoration: BoxDecoration(
        color: mine ? AppColors.brandSoft : AppColors.surface,
        border: mine ? null : Border.all(color: AppColors.borderSubtle),
        borderRadius: BorderRadiusDirectional.only(
          topStart: const Radius.circular(18),
          topEnd: const Radius.circular(18),
          bottomStart: Radius.circular(mine ? 18 : 4),
          bottomEnd: Radius.circular(mine ? 4 : 18),
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        if (!mine && showSender && senderName != null) ...[
          Text(senderName!, style: AppText.labelS.c(AppColors.teal)),
          const SizedBox(height: 2),
        ],
        ?child,
        if (text != null)
          Text(text!, style: AppText.bodyL, textDirection: directionOf(text!)),
        const SizedBox(height: 2),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          widthFactor: 1,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(time, style: AppText.caption.tertiary),
            if (mine) ...[
              const SizedBox(width: 4),
              Icon(LucideIcons.checkCheck, size: 14, color: AppColors.brand),
            ],
          ]),
        ),
      ]),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!mine) ...[
            SizedBox(
              width: 32,
              child: showSender ? (senderAvatar ?? (sender != null ? Avatar(sender!, size: AvatarSize.s) : null)) : null,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(child: bubble),
        ],
      ),
    );
  }
}

/// Bottom composer: attach, text field, mic ⇄ send.
class Composer extends StatefulWidget {
  const Composer({super.key, required this.onSend, this.accent});
  final ValueChanged<String> onSend;
  final Color? accent;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _c = TextEditingController();

  @override
  void initState() {
    super.initState();
    _c.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _send() {
    final v = _c.text.trim();
    if (v.isEmpty) return;
    widget.onSend(v);
    _c.clear();
  }

  void _attach() => showModalBottomSheet<void>(
        context: context,
        builder: (c) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(children: [
              for (final (icon, label) in const [
                (LucideIcons.image, 'Photo'),
                (LucideIcons.trophy, 'Match result'),
                (LucideIcons.calendarPlus, 'Game invite'),
                (LucideIcons.smile, 'GIF'),
              ])
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Radii.md),
                    onTap: () {
                      Navigator.pop(c);
                      showDemoSnack(context, '$label (demo)');
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(children: [
                        IconTile(Icon(icon), size: 52, radius: 26, bg: AppColors.raised, iconSize: 22),
                        const SizedBox(height: 6),
                        Text(label, style: AppText.caption.secondary, textAlign: TextAlign.center),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent ?? AppColors.brand;
    final hasText = _c.text.trim().isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.base,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 12, 0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            CircleIconButton(LucideIcons.plus, ghost: true, tooltip: 'Attach', onPressed: _attach),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.borderStrong),
                ),
                child: TextField(
                  controller: _c,
                  minLines: 1,
                  maxLines: 4,
                  style: AppText.bodyL,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    hintText: 'Message…',
                    hintStyle: AppText.bodyL.tertiary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: hasText ? 'Send' : 'Record voice note',
              child: Material(
                color: accent,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: hasText ? _send : () => showDemoSnack(context, 'Voice notes (demo)'),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      child: Icon(hasText ? LucideIcons.sendHorizontal : LucideIcons.mic,
                          key: ValueKey(hasText), size: 20, color: AppColors.onBrand),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Match result shared into chat (the "Team 1 vs Team 2" card, redesigned).
class MatchResultCard extends StatefulWidget {
  const MatchResultCard({super.key});

  @override
  State<MatchResultCard> createState() => _MatchResultCardState();
}

class _MatchResultCardState extends State<MatchResultCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    Widget team(String name, Color kit) => Expanded(
          child: Column(children: [
            IconTile(const Icon(LucideIcons.shirt), size: 36, bg: kit, fg: name == 'White' ? const Color(0xFF1A1517) : Colors.white, radius: 18),
            const SizedBox(height: 4),
            Text(name, style: AppText.labelS),
          ]),
        );
    Widget chips(IconData icon, String label, List<(String, int)> people) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 72,
              child: Row(children: [
                Icon(icon, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(label, style: AppText.caption.secondary),
              ]),
            ),
            Expanded(
              child: Wrap(spacing: 6, runSpacing: 6, children: [
                for (final (n, x) in people)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.raised, borderRadius: BorderRadius.circular(999)),
                    child: Text(x > 1 ? '$n ×$x' : n, style: AppText.caption),
                  ),
              ]),
            ),
          ]),
        );
    return Container(
      width: 260,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('GAME DAY 1 · MATCH 2', style: AppText.overline.tertiary),
        const SizedBox(height: 8),
        Row(children: [
          team('Navy', AppColors.kitNavy),
          Text('3 – 2', style: AppText.numberXL),
          team('White', AppColors.kitWhite),
        ]),
        chips(LucideIcons.volleyball, 'Goals', [('Aya K.', 2), ('Farida M.', 1)]),
        chips(LucideIcons.handshake, 'Assists', [('Yasmin S.', 1), ('Omar T.', 1)]),
        if (_open) ...[
          const SizedBox(height: 10),
          Text('Player of the match: Aya Kamal', style: AppText.caption.c(AppColors.warning)),
          Text('Kick-off 9:12 PM · 12 min', style: AppText.caption.tertiary),
        ],
        const SizedBox(height: 6),
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: SizedBox(
            height: 36,
            child: Row(children: [
              Text(_open ? 'Less' : 'Details', style: AppText.labelS.brand),
              const Spacer(),
              Icon(_open ? LucideIcons.chevronUp : LucideIcons.chevronDown, size: 16, color: AppColors.brand),
            ]),
          ),
        ),
      ]),
    );
  }
}
