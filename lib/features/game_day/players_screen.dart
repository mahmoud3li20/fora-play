import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/sample_data.dart';

/// Figma "Game Day — Players & payments". Tabs filter the list.
class PlayersScreen extends StatefulWidget {
  const PlayersScreen({super.key});

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final paid = confirmedPlayers.where((p) => p.status == PayStatus.paid).toList();
    final unpaid = confirmedPlayers.where((p) => p.status == PayStatus.unpaid).toList();
    final shown = [confirmedPlayers, paid, unpaid][_tab];

    return Scaffold(
      appBar: const TopBar(title: 'Players'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Row(children: [
            const Expanded(child: StatTile(icon: LucideIcons.users, value: '9/15', label: 'Joined')),
            const SizedBox(width: 8),
            Expanded(child: StatTile(icon: LucideIcons.check, value: '${paid.length}', label: 'Paid')),
            const SizedBox(width: 8),
            Expanded(child: StatTile(icon: LucideIcons.wallet, value: '${unpaid.length}', label: 'Unpaid')),
          ]),
          const SizedBox(height: 16),
          SegmentedTabs(
            labels: ['All ${confirmedPlayers.length}', 'Paid ${paid.length}', 'Unpaid ${unpaid.length}'],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 16),
          AppButton('Add a guest player', type: ButtonType.secondary, icon: LucideIcons.plus, expand: true,
              onPressed: () => Nav.addGuest(context)),
          const SizedBox(height: 16),
          SurfaceCard(
            padding: const EdgeInsets.all(6),
            child: Column(children: [
              for (final p in shown)
                _PlayerRow(
                  person: p.person,
                  name: p.isMe ? '${p.person.name} (you)' : p.person.name,
                  note: p.note,
                  highlight: p.isMe,
                  trailing: p.isMe
                      ? AppButton('Pay 95', size: ButtonSize.s, onPressed: () => Nav.checkout(context))
                      : p.status == PayStatus.paid
                          ? const StatusBadge(BadgeKind.paid, 'Paid')
                          : const StatusBadge(BadgeKind.unpaid, 'Unpaid'),
                ),
            ]),
          ),
          if (_tab == 0) ...[
            const SizedBox(height: 20),
            Row(children: [
              Text('WAITLIST', style: AppText.displayS),
              const SizedBox(width: 6),
              Text('· moves up automatically', style: AppText.caption.tertiary),
            ]),
            const SizedBox(height: 10),
            SurfaceCard(
              padding: const EdgeInsets.all(6),
              child: Column(children: [
                for (var i = 0; i < waitlist.length; i++)
                  _PlayerRow(
                    person: waitlist[i],
                    name: waitlist[i].name,
                    note: 'Member',
                    trailing: StatusBadge(BadgeKind.waitlist, 'Waitlist #${i + 1}'),
                  ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({required this.person, required this.name, required this.note, required this.trailing, this.highlight = false});
  final Person person;
  final String name, note;
  final Widget trailing;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: highlight ? AppColors.brandSoft : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Avatar(person),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: AppText.headingS),
              Text(note, style: AppText.caption.tertiary),
            ]),
          ),
          trailing,
        ]),
      );
}
