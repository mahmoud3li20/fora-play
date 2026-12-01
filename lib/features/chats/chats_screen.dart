import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/l10n/locale_scope.dart';
import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';
import '../../data/sample_data.dart';

/// Figma "Chats". Used as a tab, and pushed from Game Day / Group.
class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key, this.standalone = false});
  final bool standalone;

  @override
  Widget build(BuildContext context) {
    final body = SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(children: [
            if (standalone) ...[
              CircleIconButton(backIcon(context), ghost: true, tooltip: 'Back',
                  onPressed: () => Navigator.of(context).maybePop()),
              const SizedBox(width: 4),
            ],
            Expanded(child: Text(context.tr('CHATS', 'المحادثات'), style: AppText.displayL)),
            CircleIconButton(LucideIcons.plus, tooltip: 'New chat',
                onPressed: () => showDemoSnack(context, 'New chat (demo)')),
          ]),
          const SizedBox(height: 16),
          TextField(
            style: AppText.bodyL,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.raised,
              prefixIcon: Icon(LucideIcons.search, color: AppColors.textSecondary, size: 20),
              hintText: 'Search chats and people',
              hintStyle: AppText.bodyL.tertiary,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.md), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 16),
          SurfaceCard(
            color: AppColors.surface,
            borderColor: AppColors.teal.withValues(alpha: 0.4),
            radius: Radii.lg,
            onTap: () => Nav.assistant(context),
            child: Row(children: [
              IconTile(const Icon(LucideIcons.bot), size: 44, bg: AppColors.tealSoft, fg: AppColors.teal, radius: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Ask Tutler', style: AppText.headingS),
                  Text('Find a game, check rules, get help', style: AppText.caption.secondary),
                ]),
              ),
              Icon(forwardIcon(context), color: AppColors.teal, size: 20),
            ]),
          ),
          const SizedBox(height: 16),
          SurfaceCard(
            padding: const EdgeInsets.all(4),
            child: Column(children: [
              _ChatRow(People.groupD5, 'D5 Pickup & Play', 'Admin A: Teams are out for Game Day 1 👀', '20:01', unread: 12),
              _ChatRow(People.adel, 'Adel Abdo', 'تمام، شكراً يا كابتن 🙏', 'Nov 24'),
              _ChatRow(People.groupPadel, 'Padel Crew', 'Karim: Court 3 booked for Thursday', 'Nov 26', unread: 2),
            ]),
          ),
        ],
      ),
    );
    return standalone ? Scaffold(body: body) : body;
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow(this.person, this.name, this.last, this.time, {this.unread = 0});
  final Person person;
  final String name, last, time;
  final int unread;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => switch (person) {
          People.adel => Nav.chatThread(context),
          People.groupD5 => Nav.gameChat(context),
          _ => showDemoSnack(context, 'Only D5 Pickup & Play and Adel Abdo chats are in this prototype'),
        },
        borderRadius: BorderRadius.circular(Radii.md),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Avatar(person, size: AvatarSize.l),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(name, style: AppText.headingS)),
                  Text(time, style: AppText.caption.c(unread > 0 ? AppColors.brand : AppColors.textTertiary)),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  Expanded(
                    child: Text(last, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyM.secondary),
                  ),
                  if (unread > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                      decoration: BoxDecoration(color: AppColors.brand, borderRadius: BorderRadius.circular(999)),
                      child: Text('$unread', style: AppText.labelS.c(AppColors.onBrand)),
                    ),
                ]),
              ]),
            ),
          ]),
        ),
      );
}
