import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../localization/app_localization.dart';
import '../localization/localized_text.dart';

class AppUpdateService {
  AppUpdateService._();

  static final AppUpdateService instance = AppUpdateService._();
  static const String _remoteVersionUrl =
      'https://raw.githubusercontent.com/AhmedAljbry/Sirate-Mustaqeem/main/version.json';
  static const String _lastReviewPromptKey = 'last_in_app_review_prompt_ms';

  bool _checkedOnLaunch = false;

  /// Requests Google Play's native In-App Review sheet when the user hits
  /// a worship milestone (>= 30 points) and has not been prompted in 30 days.
  Future<void> maybeAutoPromptReview(int totalPoints) async {
    if (totalPoints < 30 || !Platform.isAndroid) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final lastMs = prefs.getInt(_lastReviewPromptKey) ?? 0;
      const thirtyDaysMs = 30 * 24 * 60 * 60 * 1000;
      if (nowMs - lastMs < thirtyDaysMs) return;

      final inAppReview = InAppReview.instance;
      if (await inAppReview.isAvailable()) {
        await prefs.setInt(_lastReviewPromptKey, nowMs);
        await inAppReview.requestReview();
      }
    } catch (_) {}
  }

  /// Opens the Google Play In-App Review dialog or falls back to the Play
  /// Store listing when tapped manually from Settings.
  Future<void> requestStoreReview() async {
    try {
      final inAppReview = InAppReview.instance;
      if (await inAppReview.isAvailable()) {
        await inAppReview.requestReview();
        return;
      }
      await inAppReview.openStoreListing();
    } catch (_) {
      final packageInfo = await PackageInfo.fromPlatform();
      final marketUri = Uri.parse(
        'https://play.google.com/store/apps/details?id=${packageInfo.packageName}',
      );
      await launchUrl(marketUri, mode: LaunchMode.externalApplication);
    }
  }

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
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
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
            FilledButton.icon(
              onPressed: () async {
                final uri = Uri.tryParse(updateUrl);
                if (uri != null) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.system_update_rounded),
              label: const LocalizedText('Update now'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPlayUpdateDialog(
    BuildContext context,
    AppUpdateInfo info,
  ) async {
    if (info.immediateUpdateAllowed) {
      try {
        final result = await InAppUpdate.performImmediateUpdate();
        if (result == AppUpdateResult.success) return;
      } catch (_) {}
    }

    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const LocalizedText('Update available'),
          content: const LocalizedText(
            'A new version of Sirate Mustaqeem is available on the store with improvements and fixes.',
          ),
          actions: [
            FilledButton.icon(
              onPressed: () async {
                try {
                  if (info.immediateUpdateAllowed) {
                    final result = await InAppUpdate.performImmediateUpdate();
                    if (result == AppUpdateResult.success &&
                        dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                      return;
                    }
                  }
                } catch (_) {}
                final packageInfo = await PackageInfo.fromPlatform();
                final marketUri = Uri.parse(
                  'https://play.google.com/store/apps/details?id=${packageInfo.packageName}',
                );
                await launchUrl(marketUri, mode: LaunchMode.externalApplication);
              },
              icon: const Icon(Icons.system_update_rounded),
              label: const LocalizedText('Update now'),
            ),
          ],
        ),
      ),
    );
  }
}
