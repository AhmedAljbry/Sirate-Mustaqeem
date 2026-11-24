import 'package:material_ui/material_ui.dart';

import '../../../../routes/routes.dart';
import '../../notification/notification_service.dart';
import '../../notification/receive_notification.dart';

void configureDidReceiveLocalNotificationSubject(BuildContext context) {
  NotificationService().didReceiveLocalNotificationSubject.stream.listen((
    ReceivedNotification receivedNotification,
  ) async {
    await Navigator.of(
      context,
    ).pushNamed(_routeForPayload(receivedNotification.payload));
  });
}

void configureSelectNotificationSubject(BuildContext context) {
  NotificationService().selectNotificationSubject.stream.listen((
    String? payload,
  ) async {
    await Navigator.of(context).pushNamed(_routeForPayload(payload));
  });
}

String _routeForPayload(String? payload) => switch (payload) {
  'azkar' => RouteGenerator.azkar,
  'salawat' => RouteGenerator.tasbih,
  _ => RouteGenerator.prayerTimingPage,
};
