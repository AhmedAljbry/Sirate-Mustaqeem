import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../main.dart';
import '../localization/app_localization.dart';

/// Captures unexpected runtime errors, notifies the user cleanly, and lets
/// them copy or send a sanitized report without automatic background tracking.
class AppErrorReporter {
  AppErrorReporter._();

  static DateTime? _lastNotifiedAt;
  static bool _installed = false;

  static void install() {
    if (_installed) return;
    _installed = true;

    final previousFlutterError = FlutterError.onError;
    FlutterError.onError = (details) {
      previousFlutterError?.call(details);
      report(details.exception, details.stack);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      report(error, stack);
      return true;
    };
  }

  static void report(Object error, [StackTrace? stack]) {
    if (kDebugMode) {
      debugPrint('Captured app error: $error');
    }
    final now = DateTime.now();
    if (_lastNotifiedAt != null &&
        now.difference(_lastNotifiedAt!) < const Duration(seconds: 15)) {
      return;
    }
    _lastNotifiedAt = now;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = appNavigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return;

      final isArabic = context.isArabic;
      final summary = error.toString().split('\n').first;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text(
            isArabic
                ? 'حدث خطأ غير متوقع، يمكنك إرسال تقرير لتحسين التطبيق.'
                : 'An unexpected error occurred. You can send a report.',
          ),
          action: SnackBarAction(
            label: isArabic ? 'إرسال' : 'Report',
            onPressed: () {
              unawaited(_sendReport(summary, stack));
            },
          ),
        ),
      );
    });
  }

  static Future<void> _sendReport(String summary, StackTrace? stack) async {
    final stackPreview = (stack?.toString() ?? '')
        .split('\n')
        .take(6)
        .join('\n');
    final body = 'Error: $summary\n\nTrace:\n$stackPreview';
    await Clipboard.setData(ClipboardData(text: body));
    final uri = Uri.https(
      'github.com',
      '/AhmedAljbry/Sirate-Mustaqeem/issues/new',
      {'title': 'App Error Report: $summary', 'body': body},
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
}
