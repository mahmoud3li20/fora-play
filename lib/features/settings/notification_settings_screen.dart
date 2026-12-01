import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/layout.dart';

/// Notification settings (redesign). Same ten switches as today, grouped by
/// what they're about and each with a one-line explanation.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  static const _groups = <(String, List<(String, String, String)>)>[
    ('Games & groups', [
      ('event', 'New game posted', 'When an admin schedules a game in your groups'),
      ('join', 'Someone joins', 'New members in groups you admin'),
    ]),
    ('Chats', [
      ('message', 'New messages', 'Group chats and direct messages'),
      ('engagement', 'Reactions & replies', 'When someone reacts or replies to you'),
    ]),
    ('Results', [
      ('potd', 'Player of the day', 'Who won after each game day'),
      ('teamWins', 'Team wins', 'When your team wins a match'),
      ('teamPoints', 'Team points', 'Your team’s points change in the table'),
      ('playerPoints', 'Player points', 'Your own points and rank change'),
    ]),
    ('Votes', [
      ('playerVotes', 'Player votes', 'Voting for player of the day opens'),
      ('teamVotes', 'Team votes', 'Predictions open before kick-off'),
    ]),
  ];

  final _on = <String, bool>{};
  bool _paused = false;

  bool _value(String k) => _on[k] ?? true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopBar(title: 'Notification settings'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Container(
            decoration: BoxDecoration(
              color: _paused ? AppColors.warningSoft : AppColors.surface,
              borderRadius: BorderRadius.circular(Radii.lg),
            ),
            child: _SwitchRow(
              title: 'Pause all notifications',
              subtitle: _paused ? 'You won’t get any push notifications' : 'Mute everything without losing your choices',
              value: _paused,
              onChanged: (v) => setState(() => _paused = v),
            ),
          ),
          for (final (title, rows) in _groups) ...[
            const SizedBox(height: 20),
            GroupLabel(title),
            Opacity(
              opacity: _paused ? 0.45 : 1,
              child: SettingsGroup([
                for (final (k, t, d) in rows)
                  _SwitchRow(
                    title: t,
                    subtitle: d,
                    value: _value(k) && !_paused,
                    onChanged: _paused ? null : (v) => setState(() => _on[k] = v),
                  ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.title, required this.subtitle, required this.value, required this.onChanged});
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: InkWell(
          onTap: onChanged == null ? null : () => onChanged!(!value),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: AppText.headingS),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppText.caption.tertiary),
                ]),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeTrackColor: AppColors.brand,
                activeThumbColor: AppColors.onBrand,
                inactiveTrackColor: AppColors.overlay,
                inactiveThumbColor: AppColors.textTertiary,
                trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
              ),
            ]),
          ),
        ),
      );
}
