import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'layout.dart';

/// Android build shared on Google Drive (web version only).
final androidDownloadUri =
    Uri.parse('https://drive.google.com/file/d/11LrFQ0i7efaE9f6LPRZOmnaRfVXyA839/view?usp=drive_link');

/// Only the web build offers the Android download.
bool get showAndroidDownload => kIsWeb;

Future<void> openAndroidDownload(BuildContext context) async {
  final ok = await launchUrl(androidDownloadUri, mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank');
  if (!ok && context.mounted) showDemoSnack(context, 'Couldn’t open the download link');
}

/// "Get the Android app" card — shown on web only.
class AndroidDownloadCard extends StatelessWidget {
  const AndroidDownloadCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (!showAndroidDownload) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: 'Download the Android app',
      excludeSemantics: true,
      child: SurfaceCard(
        color: AppColors.raised,
        borderColor: AppColors.brand.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => openAndroidDownload(context),
        child: Row(children: [
          IconTile(const Icon(LucideIcons.smartphone), size: 40, bg: AppColors.brandSoft, fg: AppColors.brand, iconSize: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Get the Android app', style: AppText.bodyMStrong),
              const SizedBox(height: 2),
              Text('Download the APK and install it on your phone', style: AppText.caption.secondary),
            ]),
          ),
          const SizedBox(width: 8),
          Icon(LucideIcons.download, size: 20, color: AppColors.brand),
        ]),
      ),
    );
  }
}
