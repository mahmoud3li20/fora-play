import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/game_widgets.dart';
import '../../core/widgets/layout.dart';
import '../../data/sample_data.dart';

/// Figma "Checkout". Paying is simulated — no real payment happens.
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopBar(title: 'Checkout'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SurfaceCard(
            child: Column(children: [
              Row(children: [
                const Avatar(People.groupD5, size: AvatarSize.l),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Game Day 1', style: AppText.headingM),
                    Text('D5 Pickup & Play', style: AppText.caption.secondary),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              const MetaLine(LucideIcons.calendar, 'Tue, Dec 1 · 9:00 – 11:00 PM'),
              const SizedBox(height: 8),
              const MetaLine(LucideIcons.mapPin, 'District 5 Courts, New Cairo'),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, color: AppColors.borderSubtle),
              ),
              Row(children: [
                Expanded(child: Text('Joining fee', style: AppText.bodyM.secondary)),
                Text('95.00 EGP', style: AppText.bodyMStrong),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Text('Total', style: AppText.headingS)),
                Text('95.00 EGP', style: AppText.numberL),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          InfoNote(
            'Secure payment. You’ll finish on our payment partner’s page and come straight back to the game.',
            icon: LucideIcons.lock,
            bg: AppColors.successSoft,
            iconColor: AppColors.success,
          ),
          const SizedBox(height: 10),
          const InfoNote('Cancellation & refund rules are set by the group admin — shown here when available.'),
        ],
      ),
      bottomNavigationBar: StickyActionBar(
        child: AppButton(
          'Pay 95.00 EGP',
          icon: LucideIcons.lock,
          expand: true,
          onPressed: () {
            final messenger = ScaffoldMessenger.of(context);
            Navigator.of(context).pop();
            messenger.showSnackBar(const SnackBar(content: Text('Payment simulated — nothing was charged')));
          },
        ),
      ),
    );
  }
}
