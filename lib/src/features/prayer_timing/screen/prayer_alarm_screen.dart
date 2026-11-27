import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/notification/notification_service.dart';

class PrayerAlarmDetails {
  const PrayerAlarmDetails({
    required this.notificationId,
    required this.prayerKey,
    required this.prayerTime,
  });

  final int notificationId;
  final String prayerKey;
  final String prayerTime;

  static PrayerAlarmDetails? fromPayload(String? payload) {
    if (payload == null) return null;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic> ||
          decoded['type'] != 'prayer_alarm') {
        return null;
      }
      final id = decoded['id'];
      final prayer = decoded['prayer']?.toString();
      final time = decoded['time']?.toString();
      if (id is! int || prayer == null || time == null) return null;
      return PrayerAlarmDetails(
        notificationId: id,
        prayerKey: prayer,
        prayerTime: time,
      );
    } catch (_) {
      return null;
    }
  }
}

class PrayerAlarmScreen extends StatelessWidget {
  const PrayerAlarmScreen({
    super.key,
    required this.details,
    this.isPreview = false,
  });

  final PrayerAlarmDetails details;
  final bool isPreview;

  Future<void> _stopAlarm(BuildContext context) async {
    if (isPreview) {
      Navigator.of(context).pop();
      return;
    }
    await NotificationService().stopCurrentPrayerAlarm(
      notificationId: details.notificationId,
      prayerKey: details.prayerKey,
      prayerTime: details.prayerTime,
    );
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _openPrayerTimes(BuildContext context) async {
    if (isPreview) {
      Navigator.of(context).pop();
      return;
    }
    await NotificationService().stopCurrentPrayerAlarm(
      notificationId: details.notificationId,
      prayerKey: details.prayerKey,
      prayerTime: details.prayerTime,
    );
    if (!context.mounted) return;
    Navigator.of(context).pushReplacementNamed('/prayer_timing');
  }

  String _prayerName(BuildContext context) {
    final key = switch (details.prayerKey.toLowerCase()) {
      'fajr' => 'Fajr',
      'dhuhr' || 'zuhr' => 'Dhuhr',
      'asr' => 'Asr',
      'maghrib' => 'Maghrib',
      'isha' => 'Isha',
      _ => details.prayerKey,
    };
    return context.tr(key);
  }

  String _formattedPrayerTime(BuildContext context) {
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})',
    ).firstMatch(details.prayerTime.trim());
    if (match == null) return details.prayerTime;
    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return details.prayerTime;
    }
    return TimeOfDay(hour: hour, minute: minute).format(context);
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF0B211D);
    final theme = Theme.of(context);
    final direction = Directionality.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: background,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF33464A), background, Color(0xFF052C26)],
                  stops: [0, 0.48, 1],
                ),
              ),
            ),
            const Positioned.fill(
              child: CustomPaint(painter: _AlarmBackdrop()),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.notifications_active_rounded,
                          color: const Color(0xFFE7C77A),
                          size: 23,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: LocalizedText(
                            'Prayer alert',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.86),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: () => _stopAlarm(context),
                          tooltip: context.tr('Dismiss Adhan'),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.12,
                            ),
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LocalizedText(
                              'Prayer time has begun',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.91),
                                fontWeight: FontWeight.w500,
                                shadows: const [
                                  Shadow(blurRadius: 14, color: Colors.black38),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: 224,
                              height: 224,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.13,
                                        ),
                                        width: 1.2,
                                      ),
                                      gradient: RadialGradient(
                                        colors: [
                                          const Color(
                                            0xFFB9924E,
                                          ).withValues(alpha: 0.22),
                                          Colors.white.withValues(alpha: 0.035),
                                          Colors.transparent,
                                        ],
                                        stops: const [0, 0.69, 1],
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 184,
                                    height: 184,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(
                                          0xFFE7C77A,
                                        ).withValues(alpha: 0.35),
                                        width: 1,
                                      ),
                                      color: Colors.white.withValues(
                                        alpha: 0.035,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.mosque_rounded,
                                    size: 70,
                                    color: Color(0xFFE7C77A),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              _prayerName(context),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.displaySmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                shadows: const [
                                  Shadow(
                                    blurRadius: 18,
                                    color: Colors.black45,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formattedPrayerTime(context),
                              textDirection: direction,
                              style: theme.textTheme.displayLarge?.copyWith(
                                color: Colors.white,
                                fontSize: 48,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                                shadows: const [
                                  Shadow(
                                    blurRadius: 18,
                                    color: Colors.black45,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.24),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 22,
                            offset: Offset(0, 9),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: Color(0xFFE7C77A),
                            size: 20,
                          ),
                          const SizedBox(height: 7),
                          const LocalizedText(
                            'Remember Allah and send blessings upon the Prophet ﷺ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              height: 1.55,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFE8D8B3),
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                          const Text(
                            'اللهم صلِّ وسلم على نبينا محمد ﷺ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              height: 1.6,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: FilledButton.icon(
                        onPressed: () => _stopAlarm(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF0A9D5B),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(19),
                          ),
                        ),
                        icon: const Icon(Icons.volume_off_rounded),
                        label: const LocalizedText(
                          'Stop Adhan and close',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _openPrayerTimes(context),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white.withValues(alpha: 0.84),
                      ),
                      child: const LocalizedText('View prayer times'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlarmBackdrop extends CustomPainter {
  const _AlarmBackdrop();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.035);
    final baseline = size.height * 0.84;
    final body = Path()
      ..moveTo(size.width * 0.12, baseline)
      ..lineTo(size.width * 0.12, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.58,
        size.width * 0.88,
        size.height * 0.72,
      )
      ..lineTo(size.width * 0.88, baseline)
      ..close();
    canvas.drawPath(body, paint);

    final dome = Path()
      ..moveTo(size.width * 0.26, baseline)
      ..lineTo(size.width * 0.26, size.height * 0.73)
      ..cubicTo(
        size.width * 0.27,
        size.height * 0.55,
        size.width * 0.73,
        size.height * 0.55,
        size.width * 0.74,
        size.height * 0.73,
      )
      ..lineTo(size.width * 0.74, baseline)
      ..close();
    canvas.drawPath(
      dome,
      Paint()..color = const Color(0xFFE7C77A).withValues(alpha: 0.075),
    );

    final minaretPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.fill;
    for (final x in [0.14, 0.82]) {
      final minaret = RRect.fromLTRBR(
        size.width * x,
        size.height * 0.62,
        size.width * (x + 0.04),
        baseline,
        const Radius.circular(12),
      );
      canvas.drawRRect(minaret, minaretPaint);
      canvas.drawCircle(
        Offset(size.width * (x + 0.02), size.height * 0.61),
        size.width * 0.035,
        minaretPaint,
      );
    }

    final arcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final center = Offset(size.width * 0.5, size.height * 0.27);
    for (final factor in [0.7, 0.94, 1.2]) {
      canvas.drawCircle(center, size.width * factor * 0.45, arcPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AlarmBackdrop oldDelegate) => false;
}
