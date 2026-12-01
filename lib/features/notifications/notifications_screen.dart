import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';
import '../../data/sample_data.dart';

enum _Kind { team, payment, game, vote, chat }

class _Note {
  const _Note(this.kind, this.title, this.body, this.time, this.filter, {this.unread = false, this.today = true});
  final _Kind kind;
  final String title, body, time, filter;
  final bool unread, today;
}

const _notes = [
  _Note(_Kind.team, "Teams are out — you're on White", '3 balanced teams for Game Day 1. Tap to see your line-up.',
      '12 min ago', 'Games', unread: true),
  _Note(_Kind.payment, 'Payment due · 95 EGP', 'Pay before Mon 9 PM to keep your spot in Game Day 1.', '1 h ago',
      'Payments', unread: true),
  _Note(_Kind.game, 'Ziad joined Game Day 1', '10 of 15 spots taken — 5 left.', '3 h ago', 'Games', unread: true),
  _Note(_Kind.vote, 'Vote for Player of the Day', 'Game Day 9 is over. Voting closes tonight at midnight.',
      'Yesterday', 'Games', today: false),
  _Note(_Kind.chat, 'Admin A sent a voice message', 'D5 Pickup & Play · 0:42', 'Nov 27', 'Groups', today: false),
];

/// Figma "Notifications".
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _filters = ['All', 'Games', 'Payments', 'Groups'];
  String _filter = 'All';
  bool _inviteOpen = true;
  bool _allRead = false;

  void _open(_Note n) => switch (n.kind) {
        _Kind.team => Nav.teams(context),
        _Kind.payment => Nav.checkout(context),
        _Kind.game => Nav.gameDay(context),
        _Kind.vote => showDemoSnack(context, 'Voting (demo)'),
        _Kind.chat => Nav.gameChat(context),
      };

  @override
  Widget build(BuildContext context) {
    final list = _notes.where((n) => _filter == 'All' || n.filter == _filter).toList();
    final today = list.where((n) => n.today).toList();
    final earlier = list.where((n) => !n.today).toList();

    return Scaffold(
      appBar: TopBar(
        title: 'Notifications',
        trailing: CircleIconButton(LucideIcons.settings, ghost: true, tooltip: 'Notification settings',
            onPressed: () => Nav.notificationSettings(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final f in _filters) ...[
                PillChip(f, selected: f == _filter, onTap: () => setState(() => _filter = f)),
                const SizedBox(width: 8),
              ],
            ]),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: _allRead ? null : () => setState(() => _allRead = true),
              icon: Icon(LucideIcons.checkCheck, size: 16, color: _allRead ? AppColors.textTertiary : AppColors.brand),
              label: Text('Mark all as read', style: AppText.labelS.c(_allRead ? AppColors.textTertiary : AppColors.brand)),
              style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
            ),
          ),
          const SizedBox(height: 16),
          if (_inviteOpen && (_filter == 'All' || _filter == 'Groups')) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.brandSoft,
                borderRadius: BorderRadius.circular(Radii.card),
                border: Border.all(color: AppColors.brand),
              ),
              child: Column(children: [
                Row(children: [
                  const Avatar(People.groupPadel, size: AvatarSize.l),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Karim invited you to Padel Crew', style: AppText.headingS),
                      Text('96 members · Padel · Thursdays 8 PM', style: AppText.caption.secondary),
                    ]),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: AppButton('Decline', size: ButtonSize.s, type: ButtonType.secondary,
                        onPressed: () => setState(() => _inviteOpen = false)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppButton('Join group', size: ButtonSize.s, onPressed: () {
                      setState(() => _inviteOpen = false);
                      showDemoSnack(context, 'You joined Padel Crew (demo)');
                    }),
                  ),
                ]),
              ]),
            ),
            const SizedBox(height: 16),
          ],
          if (today.isNotEmpty) ...[
            const GroupLabel('Today'),
            SurfaceCard(
              padding: const EdgeInsets.all(4),
              child: Column(children: [for (final n in today) _row(n)]),
            ),
            const SizedBox(height: 16),
          ],
          if (earlier.isNotEmpty) ...[
            const GroupLabel('Earlier'),
            Column(children: [for (final n in earlier) _row(n)]),
          ],
        ],
      ),
    );
  }

  Widget _row(_Note n) {
    final (IconData icon, Color bg, Color fg) = switch (n.kind) {
      _Kind.team => (LucideIcons.shirt, AppColors.successSoft, AppColors.success),
      _Kind.payment => (LucideIcons.wallet, AppColors.warningSoft, AppColors.warning),
      _Kind.game => (LucideIcons.calendar, AppColors.brandSoft, AppColors.brand),
      _Kind.vote => (LucideIcons.star, AppColors.warningSoft, AppColors.warning),
      _Kind.chat => (LucideIcons.messageCircle, AppColors.raised, AppColors.textPrimary),
    };
    return InkWell(
      onTap: () => _open(n),
      borderRadius: BorderRadius.circular(Radii.md),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconTile(Icon(icon), size: 36, bg: bg, fg: fg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(n.title, style: AppText.headingS),
              const SizedBox(height: 2),
              Text(n.body, style: AppText.bodyM.secondary),
              const SizedBox(height: 2),
              Text(n.time, style: AppText.caption.tertiary),
            ]),
          ),
          if (n.unread && !_allRead)
            Container(
              margin: const EdgeInsets.only(top: 6, left: 8),
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: AppColors.brand, shape: BoxShape.circle),
            ),
        ]),
      ),
    );
  }
}
