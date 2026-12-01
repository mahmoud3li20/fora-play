import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/l10n/locale_scope.dart';
import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';
import '../../data/sample_data.dart';

/// Figma "Profile". Language row switches English ⇄ Arabic (RTL).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _appearance(BuildContext context) {
    final theme = ThemeScope.of(context);
    final t = context.tr;
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('APPEARANCE', 'المظهر'), style: AppText.displayM),
            const SizedBox(height: 12),
            for (final (pref, icon, label) in [
              (ThemePref.system, LucideIcons.smartphone, t('Match my phone', 'حسب الهاتف')),
              (ThemePref.light, LucideIcons.sun, t('Light', 'فاتح')),
              (ThemePref.dark, LucideIcons.moon, t('Dark', 'داكن')),
            ])
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: Icon(icon, color: AppColors.textPrimary),
                title: Text(label, style: AppText.bodyL),
                trailing: theme.pref == pref ? Icon(LucideIcons.check, color: AppColors.brand) : null,
                onTap: () {
                  theme.set(pref);
                  Navigator.pop(c);
                },
              ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    void demo(String s) => showDemoSnack(context, '$s (demo)');
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Center(
            child: Column(children: [
              GestureDetector(onTap: () => Nav.playerCard(context), child: const Avatar(People.me, size: AvatarSize.xl)),
              const SizedBox(height: 12),
              Text(t('OMAR KHALED', 'عمر خالد'), style: AppText.displayM),
              Text(t('Member since Mar 2026 · New Cairo', 'عضو منذ مارس 2026 · القاهرة الجديدة'),
                  style: AppText.caption.secondary),
              const SizedBox(height: 12),
              AppButton(t('Edit profile', 'تعديل الملف'), size: ButtonSize.s, type: ButtonType.secondary,
                  icon: LucideIcons.pencil, onPressed: () => Nav.editProfile(context)),
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: StatTile(icon: LucideIcons.calendar, value: '24', label: t('Games', 'مباريات'))),
            const SizedBox(width: 8),
            Expanded(child: StatTile(icon: LucideIcons.users, value: '2', label: t('Groups', 'مجموعات'))),
            const SizedBox(width: 8),
            Expanded(child: StatTile(icon: LucideIcons.star, value: '3', label: t('POTD', 'نجم اليوم'))),
          ]),
          const SizedBox(height: 16),
          GroupLabel(t('Account', 'الحساب')),
          SettingsGroup([
            SettingsRow(icon: LucideIcons.wallet, title: t('Payments & receipts', 'المدفوعات والإيصالات'),
                onTap: () => Nav.payments(context)),
            SettingsRow(icon: LucideIcons.bell, title: t('Notifications', 'الإشعارات'), value: t('On', 'مفعّلة'),
                onTap: () => Nav.notificationSettings(context)),
            SettingsRow(
              icon: LucideIcons.navigation,
              title: t('Language', 'اللغة'),
              value: t('English', 'العربية'),
              onTap: LocaleScope.of(context).toggle,
            ),
            SettingsRow(
              icon: LucideIcons.sunMoon,
              title: t('Appearance', 'المظهر'),
              value: switch (ThemeScope.of(context).pref) {
                ThemePref.system => t('System', 'تلقائي'),
                ThemePref.light => t('Light', 'فاتح'),
                ThemePref.dark => t('Dark', 'داكن'),
              },
              onTap: () => _appearance(context),
            ),
            SettingsRow(icon: LucideIcons.lock, title: t('Password & security', 'كلمة المرور والأمان'),
                onTap: () => demo('Security')),
          ]),
          const SizedBox(height: 16),
          GroupLabel(t('Help', 'المساعدة')),
          SettingsGroup([
            SettingsRow(icon: LucideIcons.info, title: t('How Fora works', 'كيف يعمل فورا'), onTap: () => Nav.howItWorks(context)),
            SettingsRow(icon: LucideIcons.sparkles, title: t('Ask Tutler (AI assistant)', 'اسأل تاتلر (مساعد ذكي)'),
                onTap: () => Nav.assistant(context)),
            SettingsRow(icon: LucideIcons.messageCircle, title: t('Contact support', 'تواصل مع الدعم'),
                onTap: () => demo('Support')),
            SettingsRow(icon: LucideIcons.flag, title: t('Terms & privacy', 'الشروط والخصوصية'), onTap: () => demo('Terms')),
          ]),
          const SizedBox(height: 16),
          SettingsGroup([
            SettingsRow(icon: LucideIcons.logOut, title: t('Log out', 'تسجيل الخروج'), danger: true,
                onTap: () => Nav.logOut(context)),
          ]),
          const SizedBox(height: 12),
          Text('Fora 1.5.47 · You’re up to date', style: AppText.caption.tertiary),
          const SizedBox(height: 8),
          Text('Prototype · sample data only', style: AppText.caption.c(AppColors.textTertiary)),
        ],
      ),
    );
  }
}
