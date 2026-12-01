import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/l10n/locale_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/form_widgets.dart';
import '../../core/widgets/layout.dart';

/// "+" next to "Your groups": choose Join with code or Create group.
Future<void> showGroupActionsSheet(BuildContext context) async {
  final t = context.tr;
  final choice = await showModalBottomSheet<int>(
    context: context,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t('ADD A GROUP', 'أضف مجموعة'), style: AppText.displayM),
          const SizedBox(height: 4),
          Text(t('Groups play together every week.', 'المجموعات تلعب معًا كل أسبوع.'), style: AppText.bodyM.secondary),
          const SizedBox(height: 16),
          _ChoiceTile(
            icon: LucideIcons.keyRound,
            title: t('Join with code', 'انضم بكود'),
            body: t('Got an invite code from an organiser? Enter it to join.',
                'معك كود دعوة من المنظم؟ أدخله للانضمام.'),
            onTap: () => Navigator.pop(c, 0),
          ),
          const SizedBox(height: 10),
          _ChoiceTile(
            icon: LucideIcons.users,
            title: t('Create group', 'أنشئ مجموعة'),
            body: t('Start your own weekly game and invite friends.', 'ابدأ مباراتك الأسبوعية وادعُ أصدقاءك.'),
            onTap: () => Navigator.pop(c, 1),
          ),
        ]),
      ),
    ),
  );
  if (!context.mounted || choice == null) return;
  await (choice == 0 ? _joinSheet(context) : _createSheet(context));
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({required this.icon, required this.title, required this.body, required this.onTap});
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        color: AppColors.raised,
        onTap: onTap,
        child: Row(children: [
          IconTile(Icon(icon), size: 44, bg: AppColors.brandSoft, fg: AppColors.brand, iconSize: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppText.bodyMStrong),
              const SizedBox(height: 2),
              Text(body, style: AppText.caption.secondary),
            ]),
          ),
          const SizedBox(width: 8),
          Icon(forwardIcon(context), size: 18, color: AppColors.textTertiary),
        ]),
      );
}

/// Keyboard-aware sheet body.
Widget _formSheet(BuildContext c, List<Widget> children) => Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(c).bottom),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: children),
      ),
    );

Future<void> _joinSheet(BuildContext context) {
  final t = context.tr;
  final code = TextEditingController();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) {
        final ready = code.text.trim().length >= 6;
        return _formSheet(c, [
          Text(t('JOIN WITH CODE', 'انضم بكود'), style: AppText.displayM),
          const SizedBox(height: 16),
          AppFormField(
            label: t('Invite code', 'كود الدعوة'),
            hint: 'e.g. D5-4821',
            helper: t('Ask the group organiser for the code.', 'اطلب الكود من منظم المجموعة.'),
            icon: LucideIcons.keyRound,
            controller: code,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          AppButton(t('Join group', 'انضم للمجموعة'), expand: true, onPressed: ready
              ? () {
                  Navigator.pop(c);
                  showDemoSnack(context, t('Request sent to the organiser (demo)', 'تم إرسال الطلب للمنظم (تجريبي)'));
                }
              : null),
        ]);
      },
    ),
  ).whenComplete(code.dispose);
}

Future<void> _createSheet(BuildContext context) {
  final t = context.tr;
  final name = TextEditingController();
  var sport = 0;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) {
        final ready = name.text.trim().length >= 3;
        return _formSheet(c, [
          Text(t('CREATE GROUP', 'أنشئ مجموعة'), style: AppText.displayM),
          const SizedBox(height: 16),
          AppFormField(
            label: t('Group name', 'اسم المجموعة'),
            hint: t('e.g. Thursday Ballers', 'مثال: شباب الخميس'),
            icon: LucideIcons.users,
            controller: name,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          const FieldGroupTitle('Sport'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (i, label) in [t('Football', 'كرة قدم'), t('Padel', 'بادل'), t('Basketball', 'كرة سلة')].indexed)
              PillChip(label, selected: sport == i, onTap: () => setState(() => sport = i)),
          ]),
          const SizedBox(height: 20),
          AppButton(t('Create group', 'أنشئ المجموعة'), expand: true, onPressed: ready
              ? () {
                  Navigator.pop(c);
                  showDemoSnack(context, t('“${name.text.trim()}” created — invite code copied (demo)',
                      'تم إنشاء "${name.text.trim()}" — تم نسخ كود الدعوة (تجريبي)'));
                }
              : null),
        ]);
      },
    ),
  ).whenComplete(name.dispose);
}
