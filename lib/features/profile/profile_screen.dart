import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/l10n/locale_scope.dart';
import '../../core/navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/android_download.dart';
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
              _PlayerCardAvatar(onTap: () => Nav.playerCard(context)),
              const SizedBox(height: 12),
              Text(t('OMAR KHALED', 'عمر خالد'), style: AppText.displayM),
              Text(t('Member since Mar 2026 · New Cairo', 'عضو منذ مارس 2026 · القاهرة الجديدة'),
                  style: AppText.caption.secondary),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Nav.playerCard(context),
                style: TextButton.styleFrom(foregroundColor: AppColors.brand, minimumSize: const Size(44, 36)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(t('View player card', 'عرض بطاقة اللاعب'), style: AppText.labelS.brand),
                  const SizedBox(width: 2),
                  Icon(forwardIcon(context), size: 16, color: AppColors.brand),
                ]),
              ),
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
            if (showAndroidDownload)
              SettingsRow(icon: LucideIcons.download, title: t('Get the Android app', 'حمّل تطبيق أندرويد'),
                  onTap: () => openAndroidDownload(context)),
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

/// Profile picture with a brand gradient ring, a soft pulsing glow and a
/// trophy badge — invites the player to open their stats (player card).
class _PlayerCardAvatar extends StatefulWidget {
  const _PlayerCardAvatar({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_PlayerCardAvatar> createState() => _PlayerCardAvatarState();
}

class _PlayerCardAvatarState extends State<_PlayerCardAvatar> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect "reduce motion".
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
      _pulse.value = 0.5;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.tr('Open your player card', 'افتح بطاقة اللاعب'),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) {
            final t = Curves.easeInOut.transform(_pulse.value);
            return Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const SweepGradient(colors: [
                  Color(0xFFFF7A3D),
                  Color(0xFFFFC23D),
                  Color(0xFFFF4D6D),
                  Color(0xFFFF7A3D),
                ]),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.brand.withValues(alpha: 0.18 + 0.22 * t),
                    blurRadius: 10 + 10 * t,
                    spreadRadius: 1 + 2 * t,
                  ),
                ],
              ),
              child: child,
            );
          },
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(color: AppColors.base, shape: BoxShape.circle),
              child: const Avatar(People.me, size: AvatarSize.xl),
            ),
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.base, width: 3),
                ),
                child: Icon(LucideIcons.trophy, size: 14, color: AppColors.onBrand),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
