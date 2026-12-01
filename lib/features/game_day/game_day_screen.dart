import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/sample_data.dart';

/// Figma "Game Day — Details".
class GameDayScreen extends StatelessWidget {
  const GameDayScreen({super.key});

  Future<void> _confirmLeave(BuildContext context) async {
    final leave = await showModalBottomSheet<bool>(
      context: context,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Leave Game Day 1?', style: AppText.headingM),
          const SizedBox(height: 8),
          Text('Your spot goes to the first person on the waitlist.',
              textAlign: TextAlign.center, style: AppText.bodyM.secondary),
          const SizedBox(height: 20),
          AppButton('Stay in the game', expand: true, onPressed: () => Navigator.pop(c, false)),
          const SizedBox(height: 10),
          AppButton('Leave game', expand: true, type: ButtonType.destructive,
              onPressed: () => Navigator.pop(c, true)),
        ]),
      ),
    );
    if (leave == true && context.mounted) showDemoSnack(context, 'You left the game (demo)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopBar(
        title: 'Game Day 1',
        trailing: CircleIconButton(LucideIcons.share, ghost: true, tooltip: 'Share',
            onPressed: () => showDemoSnack(context, 'Share sheet (demo)')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text('D5 PICKUP & PLAY · FOOTBALL', style: AppText.overline.brand),
          const SizedBox(height: 4),
          Text('TUE, DEC 1', style: AppText.displayL.copyWith(fontSize: 34)),
          const SizedBox(height: 8),
          const Wrap(spacing: 8, runSpacing: 8, children: [
            StatusBadge(BadgeKind.joined, "You're in"),
            StatusBadge(BadgeKind.open, 'Sign-ups open till Thu 1 PM'),
          ]),
          const SizedBox(height: Space.s16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.75,
            children: const [
              StatTile(icon: LucideIcons.clock, value: '9:00 PM', label: 'Kick-off · 2 hrs'),
              StatTile(icon: LucideIcons.users, value: '9/15', label: 'Players'),
              StatTile(icon: LucideIcons.shirt, value: '3', label: 'Teams of 5'),
              StatTile(icon: LucideIcons.wallet, value: '95', label: 'EGP per player'),
            ],
          ),
          const SizedBox(height: Space.s16),
          // Location
          SurfaceCard(
            child: Column(children: [
              Row(children: [
                IconTile(Icon(LucideIcons.mapPin), size: 40, bg: AppColors.brandSoft, fg: AppColors.brand),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('District 5 Courts', style: AppText.headingS),
                    Text('New Cairo · Pitch 2', style: AppText.caption.secondary),
                  ]),
                ),
                AppButton('Directions', size: ButtonSize.s, type: ButtonType.secondary,
                    icon: LucideIcons.navigation, onPressed: () => showDemoSnack(context, 'Opens Maps (demo)')),
              ]),
              const SizedBox(height: 12),
              const InfoNote('Admin note: arrive 10 minutes early. Bring a dark and a light shirt.'),
            ]),
          ),
          const SizedBox(height: Space.s16),
          // Payment
          SurfaceCard(
            onTap: () => Nav.checkout(context),
            child: Row(children: [
              IconTile(Icon(LucideIcons.wallet), size: 40, bg: AppColors.warningSoft, fg: AppColors.warning),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('95 EGP · Fora Wallet', style: AppText.headingS),
                  Text('Pay by Mon, Nov 30 · 9:00 PM', style: AppText.caption.c(AppColors.warning)),
                ]),
              ),
              const StatusBadge(BadgeKind.unpaid, 'Unpaid'),
            ]),
          ),
          const SizedBox(height: Space.s16),
          // Players
          SurfaceCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SectionHeader('Players · 9/15', linkLabel: 'See all', onLink: () => Nav.players(context)),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => Nav.players(context),
                child: Row(children: [
                  const AvatarStack([People.me, People.ahmedSamir, People.mk, People.hm, People.ziad],
                      size: AvatarSize.m, overlap: 8),
                  const SizedBox(width: 10),
                  Expanded(child: Text('+4 more · 6 spots left', style: AppText.caption.secondary)),
                ]),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                    value: 9 / 15, minHeight: 6, backgroundColor: AppColors.overlay, color: AppColors.brand),
              ),
              const SizedBox(height: 12),
              AppButton('Add a guest', size: ButtonSize.s, type: ButtonType.secondary, icon: LucideIcons.plus,
                  onPressed: () => Nav.addGuest(context)),
            ]),
          ),
          const SizedBox(height: Space.s16),
          // Teams
          SurfaceCard(
            onTap: () => Nav.teams(context),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const IconTile(Icon(LucideIcons.shirt), size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Teams not picked yet', style: AppText.headingS),
                  const SizedBox(height: 2),
                  Text('Balanced teams are announced when sign-ups close (Thu 1 PM).',
                      style: AppText.caption.secondary),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: Space.s16),
          SettingsGroup([
            SettingsRow(icon: LucideIcons.messageCircle, title: 'Game chat', value: '12 new',
                onTap: () => Nav.gameChat(context)),
            SettingsRow(icon: LucideIcons.user, title: 'Message the admin',
                onTap: () => showDemoSnack(context, 'Direct message (demo)')),
            SettingsRow(icon: LucideIcons.trophy, title: 'Matches & table', value: 'After kick-off',
                onTap: () => Nav.matches(context)),
          ]),
          const SizedBox(height: Space.s16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton('Leave this game', size: ButtonSize.s, type: ButtonType.tertiary,
                foreground: AppColors.danger, onPressed: () => _confirmLeave(context)),
          ),
        ],
      ),
      bottomNavigationBar: StickyActionBar(
        child: Row(children: [
          Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("You're in", style: AppText.headingS.c(AppColors.success)),
              Text('Payment pending', style: AppText.caption.secondary),
            ]),
          ),
          AppButton('Pay 95 EGP', onPressed: () => Nav.checkout(context)),
        ]),
      ),
    );
  }
}
