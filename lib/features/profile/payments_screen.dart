import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/status_badge.dart';

enum PayStatus { paid, pending, failed, refundRequested }

class _Payment {
  _Payment(this.ref, this.title, this.subtitle, this.when, this.amount, this.status, {this.method = 'Card •• 4821'});
  final String ref, title, subtitle, when;
  final double amount;
  PayStatus status;
  final String method;
}

/// Redesign of "My Payments": receipts with clear status, what each payment
/// was for, and the next action (receipt, refund, retry).
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  int _filter = 0;
  static const _filters = ['All', 'Paid', 'Pending', 'Failed'];

  final _payments = [
    _Payment('FP-1561', 'Game Day 1', 'D5 Pickup & Play · Football', 'Nov 10, 2026 · 8:35 PM', 95, PayStatus.paid),
    _Payment('FP-1559', 'Court booking', 'Padel Crew · Padel', 'Nov 4, 2026 · 6:54 PM', 70, PayStatus.pending,
        method: 'Fora Wallet'),
    _Payment('FP-1557', 'Season 3 · Game Day 9', 'D5 Pickup & Play · Football', 'Nov 1, 2026 · 10:32 PM', 95,
        PayStatus.paid),
    _Payment('FP-1556', 'Season 3 · Game Day 9', 'D5 Pickup & Play · Football', 'Nov 1, 2026 · 9:58 PM', 95,
        PayStatus.failed),
    _Payment('FP-1549', 'Season 3 · Game Day 8', 'D5 Pickup & Play · Football', 'Oct 31, 2026 · 11:36 PM', 95,
        PayStatus.pending),
  ];

  List<_Payment> get _visible => switch (_filter) {
        1 => _payments.where((p) => p.status == PayStatus.paid || p.status == PayStatus.refundRequested).toList(),
        2 => _payments.where((p) => p.status == PayStatus.pending).toList(),
        3 => _payments.where((p) => p.status == PayStatus.failed).toList(),
        _ => _payments,
      };

  double get _paidTotal => _payments
      .where((p) => p.status == PayStatus.paid || p.status == PayStatus.refundRequested)
      .fold(0, (a, p) => a + p.amount);

  Future<void> _requestRefund(_Payment p) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Request a refund?', style: AppText.headingM),
            const SizedBox(height: 8),
            Text(
              '${p.amount.toStringAsFixed(0)} EGP for ${p.title}. The group admin reviews requests — '
              'approved refunds go back to ${p.method} in 5–7 days.',
              textAlign: TextAlign.center,
              style: AppText.bodyM.secondary,
            ),
            const SizedBox(height: 20),
            AppButton('Request refund', expand: true, onPressed: () => Navigator.pop(c, true)),
            const SizedBox(height: 10),
            AppButton('Keep payment', expand: true, type: ButtonType.secondary, onPressed: () => Navigator.pop(c, false)),
          ]),
        ),
      ),
    );
    if (ok == true && mounted) {
      setState(() => p.status = PayStatus.refundRequested);
      showDemoSnack(context, 'Refund requested — the admin will review it (demo)');
    }
  }

  void _receipt(_Payment p) => showModalBottomSheet<void>(
        context: context,
        builder: (c) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('RECEIPT', style: AppText.displayM),
              const SizedBox(height: 4),
              Text(p.ref, style: AppText.caption.tertiary),
              const SizedBox(height: 16),
              for (final (k, v) in [
                ('For', p.title),
                ('Group', p.subtitle.split(' · ').first),
                ('Date', p.when),
                ('Paid with', p.method),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    Expanded(child: Text(k, style: AppText.bodyM.secondary)),
                    Text(v, style: AppText.bodyMStrong),
                  ]),
                ),
              Divider(color: AppColors.borderSubtle, height: 24),
              Row(children: [
                Expanded(child: Text('Total', style: AppText.headingS)),
                Text('${p.amount.toStringAsFixed(2)} EGP', style: AppText.numberM),
              ]),
              const SizedBox(height: 20),
              AppButton('Share receipt', expand: true, type: ButtonType.secondary, icon: LucideIcons.share,
                  onPressed: () {
                Navigator.pop(c);
                showDemoSnack(context, 'Share sheet (demo)');
              }),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final list = _visible;
    return Scaffold(
      appBar: const TopBar(title: 'Payments & receipts'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Summary
          SurfaceCard(
            child: Row(children: [
              IconTile(const Icon(LucideIcons.wallet), size: 44, bg: AppColors.brandSoft, fg: AppColors.brand, iconSize: 20),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Paid this season', style: AppText.caption.secondary),
                  Text('${_paidTotal.toStringAsFixed(0)} EGP', style: AppText.numberM.copyWith(fontSize: 26)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('${_payments.where((p) => p.status == PayStatus.pending).length} pending',
                    style: AppText.caption.c(AppColors.warning)),
                Text('${_payments.where((p) => p.status == PayStatus.failed).length} failed',
                    style: AppText.caption.c(AppColors.danger)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final (i, f) in _filters.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                PillChip(f, selected: _filter == i, onTap: () => setState(() => _filter = i)),
              ],
            ]),
          ),
          const SizedBox(height: 16),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(child: Text('No ${_filters[_filter].toLowerCase()} payments', style: AppText.bodyM.secondary)),
            ),
          for (final p in list) ...[
            _PaymentCard(
              p,
              onReceipt: () => _receipt(p),
              onRefund: () => _requestRefund(p),
              onRetry: () => Nav.checkout(context),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard(this.p, {required this.onReceipt, required this.onRefund, required this.onRetry});
  final _Payment p;
  final VoidCallback onReceipt, onRefund, onRetry;

  @override
  Widget build(BuildContext context) {
    final (badge, label) = switch (p.status) {
      PayStatus.paid => (BadgeKind.paid, 'Paid'),
      PayStatus.pending => (BadgeKind.unpaid, 'Pending'),
      PayStatus.failed => (BadgeKind.failed, 'Failed'),
      PayStatus.refundRequested => (BadgeKind.refund, 'Refund requested'),
    };
    final failed = p.status == PayStatus.failed;
    return SurfaceCard(
      onTap: failed ? null : onReceipt,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.title, style: AppText.headingS),
              const SizedBox(height: 2),
              Text(p.subtitle, style: AppText.caption.secondary),
              const SizedBox(height: 2),
              Text(p.when, style: AppText.caption.tertiary),
            ]),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${p.amount.toStringAsFixed(0)} EGP',
                style: AppText.numberM.copyWith(
                  fontSize: 20,
                  color: failed ? AppColors.textTertiary : AppColors.textPrimary,
                  decoration: failed ? TextDecoration.lineThrough : null,
                )),
            const SizedBox(height: 6),
            StatusBadge(badge, label),
          ]),
        ]),
        const SizedBox(height: 12),
        Divider(color: AppColors.borderSubtle, height: 1),
        const SizedBox(height: 8),
        Row(children: [
          Text(p.ref, style: AppText.caption.tertiary),
          const Spacer(),
          switch (p.status) {
            PayStatus.paid => Row(children: [
                _Link('Refund', LucideIcons.history, onRefund),
                const SizedBox(width: 4),
                _Link('Receipt', LucideIcons.receipt, onReceipt),
              ]),
            PayStatus.failed => _Link('Retry payment', LucideIcons.rotateCw, onRetry),
            PayStatus.pending => Text('Confirming with your bank…', style: AppText.caption.c(AppColors.warning)),
            PayStatus.refundRequested => _Link('Receipt', LucideIcons.receipt, onReceipt),
          },
        ]),
      ]),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link(this.label, this.icon, this.onTap);
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.brand,
          minimumSize: const Size(44, 40),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          textStyle: AppText.labelS,
        ),
        icon: Icon(icon, size: 16),
        label: Text(label),
      );
}
