import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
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
  static const String _firstLaunchMsKey = 'app_first_launch_ms_v1';
  static const String _openCountKey = 'app_open_count_v1';

  bool _checkedOnLaunch = false;

  static const MethodChannel _reviewChannel = MethodChannel('sirat/play_review');

  /// Tracks app usage (days since install and open count) and automatically
  /// prompts Google Play In-App Review after 3+ days and 5+ opens.
  Future<void> maybeTrackUsageAndPromptReview() async {
    if (!Platform.isAndroid) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      var firstMs = prefs.getInt(_firstLaunchMsKey);
      if (firstMs == null) {
        firstMs = nowMs;
        await prefs.setInt(_firstLaunchMsKey, firstMs);
      }
      final opens = (prefs.getInt(_openCountKey) ?? 0) + 1;
      await prefs.setInt(_openCountKey, opens);

      const threeDaysMs = 3 * 24 * 60 * 60 * 1000;
      if (nowMs - firstMs < threeDaysMs || opens < 5) return;

      final lastMs = prefs.getInt(_lastReviewPromptKey) ?? 0;
      const thirtyDaysMs = 30 * 24 * 60 * 60 * 1000;
      if (nowMs - lastMs < thirtyDaysMs) return;

      await prefs.setInt(_lastReviewPromptKey, nowMs);
      await _reviewChannel.invokeMethod<bool>('requestReview');
    } catch (_) {}
  }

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

      await prefs.setInt(_lastReviewPromptKey, nowMs);
      await _reviewChannel.invokeMethod<bool>('requestReview');
    } catch (_) {}
  }

  /// Opens the Google Play In-App Review dialog or falls back to the Play
  /// Store listing when tapped manually from Settings.
  Future<void> requestStoreReview() async {
    if (Platform.isAndroid) {
      try {
        final shown = await _reviewChannel.invokeMethod<bool>('requestReview');
        if (shown == true) return;
      } catch (_) {}
    }
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final marketUri = Uri.parse(
        'https://play.google.com/store/apps/details?id=${packageInfo.packageName}',
      );
      await launchUrl(marketUri, mode: LaunchMode.externalApplication);
    } catch (_) {}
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
    if (!userInitiated) {
      unawaited(maybeTrackUsageAndPromptReview());
    }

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
    } else if (info.flexibleUpdateAllowed) {
      try {
        final result = await InAppUpdate.startFlexibleUpdate();
        if (result == AppUpdateResult.success) {
          await InAppUpdate.completeFlexibleUpdate();
          return;
        }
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
