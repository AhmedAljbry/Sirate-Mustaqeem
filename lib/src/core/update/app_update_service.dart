import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../localization/app_localization.dart';
import '../localization/localized_text.dart';

class AppUpdateService {
  AppUpdateService._();

  static final AppUpdateService instance = AppUpdateService._();
  static const String _remoteVersionUrl =
      'https://raw.githubusercontent.com/AhmedAljbry/islamic/main/version.json';

  bool _checkedOnLaunch = false;

  Future<String> getVersionLabel() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version} (${info.buildNumber})';
    } catch (_) {
      return '1.0.0';
    }
  }

  /// Checks Google Play Store and remote version manifest for an available
  /// update. Runs silently on startup when [userInitiated] is false.
  Future<void> checkForUpdate(
    BuildContext context, {
    bool userInitiated = false,
  }) async {
    if (!userInitiated && _checkedOnLaunch) return;
    _checkedOnLaunch = true;

    if (Platform.isAndroid) {
      try {
        final info = await InAppUpdate.checkForUpdate();
        if (!context.mounted) return;
        if (info.updateAvailability == UpdateAvailability.updateAvailable) {
          await _showPlayUpdateDialog(context, info);
          return;
        }
      } catch (_) {
        // Not installed from Google Play or Play Services unavailable;
        // fall through to remote manifest check.
      }
    }

    await _checkRemoteManifest(context, userInitiated: userInitiated);
  }

  Future<void> _checkRemoteManifest(
    BuildContext context, {
    required bool userInitiated,
  }) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 1;
      final response = await Dio()
          .get<Map<String, dynamic>>(
            _remoteVersionUrl,
            options: Options(
              receiveTimeout: const Duration(seconds: 4),
              sendTimeout: const Duration(seconds: 4),
            ),
          )
          .timeout(const Duration(seconds: 5));

      final data = response.data;
      if (data == null || !context.mounted) return;

      final remoteCode = (data['versionCode'] as num?)?.toInt() ?? 0;
      final remoteName = data['versionName']?.toString() ?? '';
      final updateUrl = data['updateUrl']?.toString() ?? '';
      final isArabic = context.isArabic;
      final notes = isArabic
          ? data['notesAr']?.toString()
          : data['notesEn']?.toString();

      if (remoteCode > currentBuild && updateUrl.isNotEmpty) {
        await _showRemoteUpdateDialog(
          context,
          versionName: remoteName,
          notes: notes,
          updateUrl: updateUrl,
        );
        return;
      }

      if (userInitiated && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('You are on the latest version.'))),
        );
      }
    } catch (_) {
      if (userInitiated && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('You are on the latest version.'))),
        );
      }
    }
  }

  Future<void> _showRemoteUpdateDialog(
    BuildContext context, {
    required String versionName,
    required String? notes,
    required String updateUrl,
  }) async {
    final shouldUpdate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          versionName.isNotEmpty
              ? '${context.tr('Update available')} ($versionName)'
              : context.tr('Update available'),
        ),
        content: Text(
          notes?.isNotEmpty == true
              ? notes!
              : context.tr(
                  'A new version of Sirate Mustaqeem is available on the store with improvements and fixes.',
                ),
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

    if (shouldUpdate != true) return;
    final uri = Uri.tryParse(updateUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _showPlayUpdateDialog(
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
