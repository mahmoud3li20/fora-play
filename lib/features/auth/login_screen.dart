import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/android_download.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/layout.dart';
import '../shell/main_shell.dart';

/// Redesigned "Log in to Fora". Social sign-in first, email as the fallback,
/// one primary action. Sign-in itself is simulated.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  bool _signUp = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _enter() => Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const MainShell()),
        (_) => false,
      );

  void _continueEmail() {
    final v = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
      setState(() => _error = 'Enter an email like name@example.com');
      return;
    }
    setState(() => _error = null);
    _enter();
  }

  @override
  Widget build(BuildContext context) {
    final title = _signUp ? 'Create your account' : 'Welcome back';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Center(child: Image.asset('assets/brand/logo_mark.png', width: 64, height: 64)),
            const SizedBox(height: 24),
            Text(title.toUpperCase(), style: AppText.displayXL, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text('Find a game, join your group, track every match.',
                style: AppText.bodyM.secondary, textAlign: TextAlign.center),
            const SizedBox(height: 32),
            _SocialButton(
              leading: SvgPicture.asset('assets/brand/google_g.svg', width: 20, height: 20),
              label: 'Continue with Google',
              onTap: _enter,
            ),
            const SizedBox(height: 10),
            _SocialButton(
              leading: Icon(Icons.apple, size: 22, color: AppColors.textPrimary),
              label: 'Continue with Apple',
              onTap: _enter,
            ),
            const SizedBox(height: 10),
            _SocialButton(
              leading: Icon(LucideIcons.phone, size: 20, color: AppColors.textPrimary),
              label: 'Continue with phone',
              onTap: () => showDemoSnack(context, 'Phone sign-in (OTP) isn’t part of this prototype'),
            ),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: Divider(color: AppColors.borderSubtle)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('or use email', style: AppText.caption.tertiary),
              ),
              Expanded(child: Divider(color: AppColors.borderSubtle)),
            ]),
            const SizedBox(height: 16),
            Text('Email', style: AppText.labelS.secondary),
            const SizedBox(height: 8),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              style: AppText.bodyL,
              onSubmitted: (_) => _continueEmail(),
              decoration: InputDecoration(
                hintText: 'name@example.com',
                hintStyle: AppText.bodyL.tertiary,
                filled: true,
                fillColor: AppColors.surface,
                prefixIcon: Icon(LucideIcons.mail, size: 20, color: AppColors.textTertiary),
                errorText: _error,
                errorStyle: AppText.caption.c(AppColors.danger),
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Radii.md),
                  borderSide: BorderSide(color: AppColors.borderStrong),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Radii.md),
                  borderSide: BorderSide(color: AppColors.brand, width: 1.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Radii.md),
                  borderSide: BorderSide(color: AppColors.danger),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Radii.md),
                  borderSide: BorderSide(color: AppColors.danger, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppButton(_signUp ? 'Create account' : 'Continue with email', expand: true, onPressed: _continueEmail),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(_signUp ? 'Already have an account?' : 'New to Fora?', style: AppText.bodyM.secondary),
              TextButton(
                onPressed: () => setState(() => _signUp = !_signUp),
                style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
                child: Text(_signUp ? 'Log in' : 'Sign up', style: AppText.labelM.brand),
              ),
            ]),
            const SizedBox(height: 16),
            Text.rich(
              TextSpan(style: AppText.caption.tertiary, children: [
                const TextSpan(text: 'By continuing you agree to our '),
                TextSpan(text: 'Terms of Service', style: AppText.caption.c(AppColors.textSecondary).copyWith(decoration: TextDecoration.underline)),
                const TextSpan(text: ' and '),
                TextSpan(text: 'Privacy Policy', style: AppText.caption.c(AppColors.textSecondary).copyWith(decoration: TextDecoration.underline)),
                const TextSpan(text: '.'),
              ]),
              textAlign: TextAlign.center,
            ),
            if (showAndroidDownload) ...[
              const SizedBox(height: 24),
              const AndroidDownloadCard(),
            ],
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.leading, required this.label, required this.onTap});
  final Widget leading;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: AppColors.borderStrong),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              SizedBox(width: 24, child: Center(child: leading)),
              const SizedBox(width: 12),
              Text(label, style: AppText.labelM),
            ]),
          ),
        ),
      );
}
