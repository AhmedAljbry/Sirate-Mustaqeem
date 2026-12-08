import 'package:material_ui/material_ui.dart';

import '../../../../routes/routes.dart';
import '../../notification/notification_service.dart';
import '../../notification/receive_notification.dart';
import '../../../features/prayer_timing/screen/prayer_alarm_screen.dart';

void configureDidReceiveLocalNotificationSubject(BuildContext context) {
  NotificationService().didReceiveLocalNotificationSubject.stream.listen((
    ReceivedNotification receivedNotification,
  ) async {
    await _openNotification(context, receivedNotification.payload);
  });
}

void configureSelectNotificationSubject(BuildContext context) {
  NotificationService().selectNotificationSubject.stream.listen((
    String? payload,
  ) async {
    await _openNotification(context, payload);
  });
}

Future<void> _openNotification(BuildContext context, String? payload) async {
  if (payload == null) return;
  final service = NotificationService();
  final prayerAlarm = PrayerAlarmDetails.fromPayload(payload);
  if (prayerAlarm != null) {
    service.selectNotificationSubject.add(null);
    await Navigator.of(
      context,
    ).pushNamed(RouteGenerator.prayerAlarm, arguments: prayerAlarm);
    return;
  }
  service.selectNotificationSubject.add(null);
  await Navigator.of(context).pushNamed(_routeForPayload(payload));
}

String _routeForPayload(String? payload) => switch (payload) {
  'azkar' => RouteGenerator.azkar,
  'salawat' => RouteGenerator.tasbih,
  'wird' => RouteGenerator.quran,
  _ => RouteGenerator.prayerTimingPage,
};
