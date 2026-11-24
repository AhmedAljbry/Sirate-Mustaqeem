import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:rxdart/subjects.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'receive_notification.dart';

/// Schedules prayer and daily Azkar reminders in Android's alarm manager.
/// These alarms continue while the app is in the background or removed from
/// recents; Android's Force stop action disables them until the app is opened.
class NotificationService {
  static final NotificationService _notificationService =
      NotificationService._internal();

  static const int _prayerIdBase = 100;
  static const int _lateReminderIdBase = 200;
  static const int _morningAzkarId = 300;
  static const int _eveningAzkarId = 301;
  static const int _salawatIdBase = 400;
  static const int _salawatSlots = 13;
  static const int _salawatStartHour = 8;
  static const int _salawatEndHour = 20;
  static const List<int> salawatReminderIntervals = [1, 2, 3, 4, 6];
  static const Duration _lateReminderDelay = Duration(minutes: 30);
  static const String _completedPrayerRemindersKey =
      'completed_prayer_reminders_v1';
  static const String _salawatEnabledKey = 'salawat_reminder_enabled_v1';
  static const String _salawatIntervalKey = 'salawat_reminder_interval_v1';
  static const String _dndBypassRequestedKey = 'adhan_dnd_bypass_v1';
  static const String _globalNotificationsEnabledKey =
      'notifications_enabled_v1';
  static const String _notificationLanguageKey = 'notification_language_v1';

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final BehaviorSubject<ReceivedNotification>
  didReceiveLocalNotificationSubject = BehaviorSubject<ReceivedNotification>();
  final BehaviorSubject<String?> selectNotificationSubject =
      BehaviorSubject<String?>();

  bool _initialized = false;
  bool _notificationsEnabled = true;
  String _languageCode = 'en';
  List<Map<String, String>> _lastPrayerTimes = const [];

  factory NotificationService() => _notificationService;

  NotificationService._internal();

  Future<void> init() async {
    if (_initialized) return;

    try {
      await _configureLocalTimeZone();
      await flutterLocalNotificationsPlugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          selectNotificationSubject.add(response.payload);
        },
      );
      _initialized = true;
      final preferences = await SharedPreferences.getInstance();
      _languageCode =
          preferences.getString(_notificationLanguageKey) ??
          WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      if (_languageCode != 'ar') _languageCode = 'en';
      _notificationsEnabled =
          preferences.getBool(_globalNotificationsEnabledKey) ?? true;

      final launchDetails = await flutterLocalNotificationsPlugin
          .getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp == true) {
        selectNotificationSubject.add(
          launchDetails?.notificationResponse?.payload,
        );
      }
      await rescheduleSalawatReminders();
      await checkNotification();
    } catch (error, stackTrace) {
      log(
        'Notification service initialization failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _configureLocalTimeZone() async {
    tz.initializeTimeZones();
    final timeZone = await FlutterTimezone.getLocalTimezone();
    if (timeZone.identifier.trim().isEmpty) {
      throw StateError('The device time zone is unavailable.');
    }
    tz.setLocalLocation(tz.getLocation(timeZone.identifier));
  }

  /// Cancel all prayer, late-prayer, and daily Azkar notifications.
  Future<void> cancelAllNotifications() async {
    _notificationsEnabled = false;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_globalNotificationsEnabledKey, false);
    if (!_initialized) return;
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<void> enableNotifications() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_globalNotificationsEnabledKey, true);
    _notificationsEnabled = true;
    await rescheduleLastPrayerTimes();
  }

  /// Schedule the five daily prayer alerts, a gentle follow-up 30 minutes
  /// later, and morning/evening Azkar notifications.
  Future<void> schedulePrayerNotifications(
    List<Map<String, String>> timingsList,
  ) async {
    _lastPrayerTimes = timingsList
        .map(Map<String, String>.from)
        .toList(growable: false);
    if (!_initialized) return;

    final preferences = await SharedPreferences.getInstance();
    if (!(preferences.getBool(_globalNotificationsEnabledKey) ?? true)) {
      _notificationsEnabled = false;
      return;
    }

    _notificationsEnabled = true;
    await preferences.setBool(_globalNotificationsEnabledKey, true);
    await flutterLocalNotificationsPlugin.cancelAll();
    final now = tz.TZDateTime.now(tz.local);
    final completedPrayerKeys = await _completedPrayerKeysForToday();
    var prayerIndex = 0;

    for (final timing in _lastPrayerTimes) {
      if (timing.isEmpty) continue;
      final prayerName = timing.keys.first;
      final parsed = _parsePrayerTime(timing.values.first);
      if (parsed == null) continue;

      final prayerTime = _nextDailyTime(now, parsed.$1, parsed.$2);
      final prayerLabel = _prayerLabel(prayerName);
      await _scheduleNotification(
        id: _prayerIdBase + prayerIndex,
        title: _languageCode == 'ar' ? 'حان وقت الصلاة' : 'Prayer time',
        body: '$prayerLabel • ${timing.values.first}',
        scheduledDate: prayerTime,
        channelId: await _adhanChannelId(),
        channelName: _languageCode == 'ar' ? 'الأذان' : 'Prayer time and Adhan',
        channelDescription: _languageCode == 'ar'
            ? 'تنبيه مواقيت الصلاة بصوت المنبّه عند تفعيله.'
            : 'Prayer-time alerts using the alarm sound when enabled.',
        playSound: true,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        channelBypassDnd: await _shouldBypassDnd(),
        payload: 'prayer',
      );

      final reminderClock = _addMinutes(
        parsed.$1,
        parsed.$2,
        _lateReminderDelay.inMinutes,
      );
      final reminderTime = _nextDailyTime(
        now,
        reminderClock.$1,
        reminderClock.$2,
        forceTomorrow: completedPrayerKeys.contains(prayerName.toLowerCase()),
      );
      await _scheduleLatePrayerReminder(
        id: _lateReminderIdBase + prayerIndex,
        prayerLabel: prayerLabel,
        scheduledDate: reminderTime,
      );
      prayerIndex++;
    }

    await _scheduleAzkarReminder(
      id: _morningAzkarId,
      title: _languageCode == 'ar' ? 'أذكار الصباح' : 'Morning Azkar',
      body: _languageCode == 'ar'
          ? 'حان وقت أذكار الصباح.'
          : 'Time for morning remembrance.',
      scheduledDate: _nextDailyTime(now, 6, 0),
    );
    await _scheduleAzkarReminder(
      id: _eveningAzkarId,
      title: _languageCode == 'ar' ? 'أذكار المساء' : 'Evening Azkar',
      body: _languageCode == 'ar'
          ? 'حان وقت أذكار المساء.'
          : 'Time for evening remembrance.',
      scheduledDate: _nextDailyTime(now, 18, 0),
    );
    await _scheduleSalawatReminders();
    await checkNotification();
  }

  /// Rebuild reminders after the user grants notification permission.
  Future<void> rescheduleLastPrayerTimes() async {
    final preferences = await SharedPreferences.getInstance();
    _notificationsEnabled =
        preferences.getBool(_globalNotificationsEnabledKey) ?? true;
    if (!_notificationsEnabled) return;
    if (_lastPrayerTimes.isEmpty) {
      await rescheduleSalawatReminders();
      return;
    }
    await schedulePrayerNotifications(_lastPrayerTimes);
  }

  Future<void> setPreferredLanguage(String languageCode) async {
    _languageCode = languageCode == 'ar' ? 'ar' : 'en';
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_notificationLanguageKey, _languageCode);
    await rescheduleLastPrayerTimes();
  }

  Future<bool> getSalawatReminderEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_salawatEnabledKey) ?? false;
  }

  Future<int> getSalawatReminderInterval() async {
    final preferences = await SharedPreferences.getInstance();
    final interval = preferences.getInt(_salawatIntervalKey) ?? 3;
    return salawatReminderIntervals.contains(interval) ? interval : 3;
  }

  Future<void> updateSalawatReminder({
    required bool enabled,
    required int intervalHours,
  }) async {
    if (!salawatReminderIntervals.contains(intervalHours)) {
      throw ArgumentError.value(intervalHours, 'intervalHours');
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_salawatEnabledKey, enabled);
    await preferences.setInt(_salawatIntervalKey, intervalHours);
    await _cancelSalawatReminders();
    if (enabled) await rescheduleSalawatReminders();
  }

  Future<void> setAdhanDndBypassRequested(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_dndBypassRequestedKey, enabled);
    await rescheduleLastPrayerTimes();
  }

  Future<bool> getAdhanDndBypassRequested() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_dndBypassRequestedKey) ?? false;
  }

  Future<bool> hasAdhanDndAccess() async {
    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return false;
    try {
      return await androidPlugin.hasNotificationPolicyAccess() ?? false;
    } catch (error, stackTrace) {
      log(
        'Could not check Do Not Disturb access.',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<void> requestAdhanDndAccess() async {
    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return;
    try {
      await androidPlugin.requestNotificationPolicyAccess();
    } catch (error, stackTrace) {
      log(
        'Could not open Do Not Disturb access settings.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> rescheduleSalawatReminders() async {
    if (!_initialized) return;
    final preferences = await SharedPreferences.getInstance();
    _notificationsEnabled =
        preferences.getBool(_globalNotificationsEnabledKey) ?? true;
    await _cancelSalawatReminders();
    if (!_notificationsEnabled ||
        !(preferences.getBool(_salawatEnabledKey) ?? false)) {
      return;
    }
    await _scheduleSalawatReminders();
  }

  Future<void> _cancelSalawatReminders() async {
    if (!_initialized) return;
    for (var slot = 0; slot < _salawatSlots; slot++) {
      await flutterLocalNotificationsPlugin.cancel(id: _salawatIdBase + slot);
    }
  }

  Future<void> _scheduleSalawatReminders() async {
    if (!_notificationsEnabled) return;
    final enabled = await getSalawatReminderEnabled();
    if (!enabled) return;
    final interval = await getSalawatReminderInterval();
    final now = tz.TZDateTime.now(tz.local);
    var index = 0;
    for (
      var hour = _salawatStartHour;
      hour <= _salawatEndHour && index < _salawatSlots;
      hour += interval
    ) {
      await _scheduleNotification(
        id: _salawatIdBase + index,
        title: _languageCode == 'ar'
            ? 'تذكير بالذكر والصلاة على النبي ﷺ'
            : 'Dhikr and Salawat reminder',
        body: _languageCode == 'ar'
            ? 'قل: سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر، وصلِّ على النبي ﷺ.'
            : 'Say SubhanAllah, Alhamdulillah, La ilaha illa Allah, Allahu Akbar, and send blessings upon Prophet Muhammad ﷺ.',
        scheduledDate: _nextDailyTime(now, hour, 0),
        channelId: 'salawat_reminders_${_languageCode}_v2',
        channelName: _languageCode == 'ar'
            ? 'تذكيرات الذكر'
            : 'Dhikr reminders',
        channelDescription: _languageCode == 'ar'
            ? 'تذكيرات اختيارية بالذكر والتسبيح والصلاة على النبي ﷺ.'
            : 'Optional reminders for dhikr, tasbih, and salawat.',
        playSound: false,
        payload: 'salawat',
      );
      index++;
    }
  }

  Future<String> _adhanChannelId() async => await _shouldBypassDnd()
      ? 'prayer_adhan_bypass_${_languageCode}_v2'
      : 'prayer_adhan_${_languageCode}_v4';

  Future<bool> _shouldBypassDnd() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getBool(_dndBypassRequestedKey) ?? false) &&
        await hasAdhanDndAccess();
  }

  void rememberPrayerTimes(List<Map<String, String>> timingsList) {
    _lastPrayerTimes = timingsList
        .map(Map<String, String>.from)
        .toList(growable: false);
  }

  /// If today's prayer was completed, skip its upcoming follow-up and retain
  /// the next day's reminder. Clearing or marking it missed keeps the prompt.
  Future<void> refreshPrayerLateReminder({
    required String prayerKey,
    required String prayerTime,
    required bool shouldRemindToday,
  }) async {
    if (!_initialized || !_notificationsEnabled) return;
    final index = _prayerIndex(prayerKey);
    final parsed = _parsePrayerTime(prayerTime);
    if (index == null || parsed == null) return;

    final reminderClock = _addMinutes(
      parsed.$1,
      parsed.$2,
      _lateReminderDelay.inMinutes,
    );
    final scheduledDate = _nextDailyTime(
      tz.TZDateTime.now(tz.local),
      reminderClock.$1,
      reminderClock.$2,
      forceTomorrow: !shouldRemindToday,
    );
    final preferences = await SharedPreferences.getInstance();
    final today = _localDateKey(DateTime.now());
    final completedReminders =
        preferences.getStringList(_completedPrayerRemindersKey) ?? [];
    final reminderKey = '$today:${prayerKey.toLowerCase()}';
    if (shouldRemindToday) {
      completedReminders.remove(reminderKey);
    } else if (!completedReminders.contains(reminderKey)) {
      completedReminders.add(reminderKey);
    }
    await preferences.setStringList(
      _completedPrayerRemindersKey,
      completedReminders
          .where((value) => value.startsWith('$today:'))
          .toList(growable: false),
    );
    await flutterLocalNotificationsPlugin.cancel(
      id: _lateReminderIdBase + index,
    );
    await _scheduleLatePrayerReminder(
      id: _lateReminderIdBase + index,
      prayerLabel: _prayerLabel(prayerKey),
      scheduledDate: scheduledDate,
    );
  }

  Future<void> _scheduleLatePrayerReminder({
    required int id,
    required String prayerLabel,
    required tz.TZDateTime scheduledDate,
  }) => _scheduleNotification(
    id: id,
    title: _languageCode == 'ar' ? 'تذكير بالصلاة' : 'Prayer reminder',
    body: _languageCode == 'ar'
        ? 'إن لم تكن صليت $prayerLabel بعد، فهذا تذكير لطيف.'
        : 'If you have not prayed $prayerLabel yet, this is a gentle reminder.',
    scheduledDate: scheduledDate,
    channelId: 'prayer_reminders_${_languageCode}_v2',
    channelName: _languageCode == 'ar' ? 'تذكيرات الصلاة' : 'Prayer reminders',
    channelDescription: _languageCode == 'ar'
        ? 'تذكير لطيف بالصلاة دون صوت.'
        : 'A gentle, silent reminder to pray.',
    playSound: false,
    payload: 'prayer',
  );

  Future<void> _scheduleAzkarReminder({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
  }) => _scheduleNotification(
    id: id,
    title: title,
    body: body,
    scheduledDate: scheduledDate,
    channelId: 'daily_azkar_${_languageCode}_v2',
    channelName: _languageCode == 'ar'
        ? 'أذكار الصباح والمساء'
        : 'Morning and evening Azkar',
    channelDescription: _languageCode == 'ar'
        ? 'تذكير يومي بأذكار الصباح والمساء.'
        : 'Daily reminders for morning and evening remembrance.',
    playSound: false,
    payload: 'azkar',
  );

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required String channelId,
    required String channelName,
    required String channelDescription,
    required bool playSound,
    required String payload,
    AudioAttributesUsage audioAttributesUsage =
        AudioAttributesUsage.notification,
    bool channelBypassDnd = false,
  }) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        audioAttributesUsage: audioAttributesUsage,
        channelBypassDnd: channelBypassDnd,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
        playSound: playSound,
        sound: playSound
            ? const RawResourceAndroidNotificationSound('slow_spring_board')
            : null,
        styleInformation: BigPictureStyleInformation(
          const DrawableResourceAndroidBitmap('prayer_notification_banner'),
          largeIcon: const DrawableResourceAndroidBitmap(
            'prayer_notification_banner',
          ),
          contentTitle: title,
          summaryText: body,
          hideExpandedLargeIcon: false,
        ),
      ),
      iOS: DarwinNotificationDetails(
        sound: playSound ? 'slow_spring_board.aiff' : null,
      ),
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: details,
      androidScheduleMode: await _getAndroidScheduleMode(),
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  Future<bool> requestExactAlarmPermission() async {
    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return true;
    try {
      if (await androidPlugin.canScheduleExactNotifications() == true) {
        return true;
      }
      return await androidPlugin.requestExactAlarmsPermission() ?? false;
    } catch (error, stackTrace) {
      log(
        'Exact-alarm access was not granted; using inexact prayer alerts.',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<AndroidScheduleMode> _getAndroidScheduleMode() async {
    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return AndroidScheduleMode.exactAllowWhileIdle;

    try {
      final canScheduleExactly = await androidPlugin
          .canScheduleExactNotifications();
      return canScheduleExactly == true
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
    } catch (error, stackTrace) {
      log(
        'Could not check exact alarm access; using inexact delivery.',
        error: error,
        stackTrace: stackTrace,
      );
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
  }

  Future<void> checkNotification() async {
    if (!_initialized) return;
    final available = await flutterLocalNotificationsPlugin
        .pendingNotificationRequests();
    log('Scheduled local notifications: ${available.length}');
  }

  static tz.TZDateTime _nextDailyTime(
    tz.TZDateTime now,
    int hour,
    int minute, {
    bool forceTomorrow = false,
  }) {
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (forceTomorrow || !scheduled.isAfter(now)) {
      scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + 1,
        hour,
        minute,
      );
    }
    return scheduled;
  }

  static (int, int)? _parsePrayerTime(String value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(value.trim());
    if (match == null) return null;
    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return null;
    }
    return (hour, minute);
  }

  static (int, int) _addMinutes(int hour, int minute, int addition) {
    final total = (hour * 60 + minute + addition) % (24 * 60);
    return (total ~/ 60, total % 60);
  }

  static int? _prayerIndex(String key) => switch (key.toLowerCase()) {
    'fajr' => 0,
    'dhuhr' => 1,
    'zuhr' => 1,
    'asr' => 2,
    'maghrib' => 3,
    'isha' => 4,
    _ => null,
  };

  static String _localDateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<Set<String>> _completedPrayerKeysForToday() async {
    final preferences = await SharedPreferences.getInstance();
    final todayPrefix = '${_localDateKey(DateTime.now())}:';
    final completed =
        preferences.getStringList(_completedPrayerRemindersKey) ??
        const <String>[];
    return completed
        .where((value) => value.startsWith(todayPrefix))
        .map((value) => value.substring(todayPrefix.length).toLowerCase())
        .toSet();
  }

  String _prayerLabel(String key) => switch (key.toLowerCase()) {
    'fajr' => _languageCode == 'ar' ? 'الفجر' : 'Fajr',
    'dhuhr' || 'zuhr' => _languageCode == 'ar' ? 'الظهر' : 'Dhuhr',
    'asr' => _languageCode == 'ar' ? 'العصر' : 'Asr',
    'maghrib' => _languageCode == 'ar' ? 'المغرب' : 'Maghrib',
    'isha' => _languageCode == 'ar' ? 'العشاء' : 'Isha',
    _ => key,
  };
}
