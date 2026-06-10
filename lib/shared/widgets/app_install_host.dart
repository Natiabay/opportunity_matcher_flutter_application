import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_links.dart';
import 'package:scholarpath/core/services/web_install_service.dart';
import 'package:scholarpath/core/utils/platform_detector.dart';
import 'package:scholarpath/shared/widgets/sp_button.dart';

/// Shows an install prompt on mobile web when the app opens.
class AppInstallHost extends ConsumerStatefulWidget {
  const AppInstallHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppInstallHost> createState() => _AppInstallHostState();
}

class _AppInstallHostState extends ConsumerState<AppInstallHost> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb && isMobileWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(seconds: 2), _maybeShowInstallPrompt);
      });
    }
  }

  Future<void> _maybeShowInstallPrompt() async {
    if (!mounted || _checked) return;
    _checked = true;

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(AppLinks.installPromptDismissedKey) == true) return;
    if (!mounted) return;

    final canPwa = await canInstallPwa();
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      builder: (context) => _InstallPromptSheet(
        showPwaOption: canPwa || isAndroidWeb,
        onInstallAndroid: _openPlayStore,
        onInstallPwa: _installPwa,
        onDismiss: () => _dismissPrompt(prefs, remember: true),
        onContinueWeb: () {
          Navigator.pop(context);
          _dismissPrompt(prefs, remember: false);
        },
      ),
    );
  }

  Future<void> _dismissPrompt(
    SharedPreferences prefs, {
    required bool remember,
  }) async {
    if (remember) {
      await prefs.setBool(AppLinks.installPromptDismissedKey, true);
    }
  }

  Future<void> _openPlayStore() async {
    final market = Uri.parse(AppLinks.playStoreMarketUrl);
    if (await canLaunchUrl(market)) {
      await launchUrl(market, mode: LaunchMode.externalApplication);
      return;
    }
    final web = Uri.parse(AppLinks.playStoreUrl);
    await launchUrl(web, mode: LaunchMode.externalApplication);
  }

  Future<void> _installPwa() async {
    final installed = await promptPwaInstall();
    if (!mounted) return;
    if (installed) {
      Navigator.pop(context);
      return;
    }
    if (isAndroidWeb) {
      _showAddToHomeScreenHint();
    }
  }

  void _showAddToHomeScreenHint() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Add to Home Screen'),
        content: const Text(
          'Tap the menu (⋮) in Chrome, then choose '
          '"Install app" or "Add to Home screen" to install ScholarPath.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Got it', style: TextStyle(color: AppColors.teal)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _InstallPromptSheet extends StatelessWidget {
  const _InstallPromptSheet({
    required this.showPwaOption,
    required this.onInstallAndroid,
    required this.onInstallPwa,
    required this.onDismiss,
    required this.onContinueWeb,
  });

  final bool showPwaOption;
  final VoidCallback onInstallAndroid;
  final VoidCallback onInstallPwa;
  final VoidCallback onDismiss;
  final VoidCallback onContinueWeb;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.teal, width: 1.5),
                color: AppColors.background,
              ),
              child: Icon(Icons.android_rounded, color: AppColors.teal, size: 34),
            ),
            const SizedBox(height: 20),
            Text(
              'Get the ScholarPath App',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Install the Android app for faster loading, offline access, '
              'and push notifications for new scholarships.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            SPButton(
              label: 'Install Android App',
              icon: Icons.download_rounded,
              onPressed: () {
                Navigator.pop(context);
                onInstallAndroid();
              },
            ),
            if (showPwaOption) ...[
              const SizedBox(height: 12),
              SPButton(
                label: 'Add to Home Screen',
                icon: Icons.install_mobile_rounded,
                variant: SPButtonVariant.outlined,
                onPressed: () {
                  Navigator.pop(context);
                  onInstallPwa();
                },
              ),
            ],
            if (AppLinks.apkDownloadUrl != null) ...[
              const SizedBox(height: 12),
              SPButton(
                label: 'Download APK',
                icon: Icons.file_download_rounded,
                variant: SPButtonVariant.outlined,
                onPressed: () async {
                  Navigator.pop(context);
                  final uri = Uri.parse(AppLinks.apkDownloadUrl!);
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
              ),
            ],
            const SizedBox(height: 16),
            TextButton(
              onPressed: onContinueWeb,
              child: Text(
                'Continue on Web',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                onDismiss();
              },
              child: Text(
                "Don't show again",
                style: TextStyle(color: AppColors.textHint, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
