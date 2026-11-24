import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sirat_e_mustaqeem/src/core/notification/notification_service.dart';

void main() {
  final notifications = NotificationService();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Salawat reminders default to off with a three-hour interval', () async {
    expect(await notifications.getSalawatReminderEnabled(), isFalse);
    expect(await notifications.getSalawatReminderInterval(), 3);
  });

  test('persists the chosen reminder interval and enabled state', () async {
    await notifications.updateSalawatReminder(enabled: true, intervalHours: 6);

    expect(await notifications.getSalawatReminderEnabled(), isTrue);
    expect(await notifications.getSalawatReminderInterval(), 6);
  });

  test('rejects reminder intervals outside the supported choices', () async {
    await expectLater(
      notifications.updateSalawatReminder(enabled: true, intervalHours: 5),
      throwsArgumentError,
    );
    expect(await notifications.getSalawatReminderEnabled(), isFalse);
  });
}
