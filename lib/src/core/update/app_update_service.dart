import 'dart:async';
import 'dart:io';

import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../localization/app_localization.dart';
import '../localization/localized_text.dart';

class AppUpdateService {
  AppUpdateService._();

  static final AppUpdateService instance = AppUpdateService._();
  bool _checkedOnLaunch = false;

  Future<String> getVersionLabel() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version} (${info.buildNumber})';
    } catch (_) {
      return '1.0.0';
    }
  }

  /// Checks Google Play Store for an available update.
  /// Runs silently on startup when [userInitiated] is false.
  Future<void> checkForUpdate(
    BuildContext context, {
    bool userInitiated = false,
  }) async {
    if (!userInitiated && _checkedOnLaunch) return;
    _checkedOnLaunch = true;

    if (!Platform.isAndroid) {
      if (userInitiated && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('You are on the latest version.'))),
        );
      }
      return;
    }

    try {
      final info = await InAppUpdate.checkForUpdate();
      if (!context.mounted) return;

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        await _showUpdateAvailableDialog(context, info);
      } else if (userInitiated) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('You are on the latest version.'))),
        );
      }
    } catch (_) {
      if (userInitiated && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                'Update check is available when installed from Google Play.',
              ),
            ),
          ),
        );
      }
    }
  }

  Future<void> _showUpdateAvailableDialog(
    BuildContext context,
    AppUpdateInfo info,
  ) async {
    final shouldUpdate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const LocalizedText('Update available'),
        content: const LocalizedText(
          'A new version of Sirate Mustaqeem is available on the store with improvements and fixes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const LocalizedText('Later'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.system_update_rounded),
            label: const LocalizedText('Update now'),
          ),
        ],
      ),
    );

    if (shouldUpdate != true || !context.mounted) return;

    try {
      if (info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
        return;
      }
      if (info.flexibleUpdateAllowed) {
        await InAppUpdate.startFlexibleUpdate();
        await InAppUpdate.completeFlexibleUpdate();
        return;
      }
    } catch (_) {
      // Fallback to opening the Play Store listing if in-app flow fails.
    }

    final packageInfo = await PackageInfo.fromPlatform();
    final marketUri = Uri.parse(
      'https://play.google.com/store/apps/details?id=${packageInfo.packageName}',
    );
    await launchUrl(marketUri, mode: LaunchMode.externalApplication);
  }
}
