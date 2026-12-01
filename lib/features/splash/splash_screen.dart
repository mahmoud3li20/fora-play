import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../auth/login_screen.dart';

/// Animated splash. Starts from the same centred mark as the native splash
/// (assets/brand/splash_logo.png) so the hand-off is seamless, then the mark
/// settles, the glow blooms and the wordmark slides in.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))
    ..forward().whenComplete(_next);

  void _next() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (_, _, _) => const LoginScreen(),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _iv(double a, double b, [Curve curve = Curves.easeOutCubic]) =>
      CurvedAnimation(parent: _c, curve: Interval(a, b, curve: curve));

  @override
  Widget build(BuildContext context) {
    final glow = _iv(0.1, 0.55);
    final lift = _iv(0.25, 0.6);
    final word = _iv(0.4, 0.75);
    final tag = _iv(0.55, 0.9);
    final bar = _iv(0.3, 1, Curves.easeInOut);
    // Same dark base as the native splash, in both themes.
    const base = Color(0xFF121012);
    return Scaffold(
      backgroundColor: base,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(alignment: Alignment.center, children: [
          // Warm sunset bloom behind the mark.
          Opacity(
            opacity: glow.value,
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.5 + glow.value * 0.35,
                  colors: [const Color(0xFF753317).withValues(alpha: 0.9), base],
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(0, -36 * lift.value),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Transform.scale(
                scale: 1 - 0.12 * lift.value,
                child: Image.asset('assets/brand/logo_mark.png', width: 104, height: 104),
              ),
              SizedBox(height: 28 * lift.value),
              Opacity(
                opacity: word.value,
                child: Transform.translate(
                  offset: Offset(0, 14 * (1 - word.value)),
                  child: Text('FORA', style: AppText.displayXL.copyWith(color: const Color(0xFFF7F3F2), fontSize: 46, letterSpacing: 6)),
                ),
              ),
              const SizedBox(height: 6),
              Opacity(
                opacity: tag.value,
                child: Text('Play more. Organise less.',
                    style: AppText.bodyM.copyWith(color: const Color(0xFFC9C1C3))),
              ),
            ]),
          ),
          Positioned(
            bottom: 72,
            child: SizedBox(
              width: 72,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: bar.value,
                  minHeight: 3,
                  color: Palette.dark.brand,
                  backgroundColor: Palette.dark.overlay,
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
