import 'dart:convert';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:rxdart/subjects.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'adhan_catalog.dart';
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
  static const int _wirdReminderId = 302;
  static const int _salawatIdBase = 400;
  static const int _salawatSlots = 13;
  static const int _salawatStartHour = 8;
  static const int _salawatEndHour = 20;
  static const List<int> salawatReminderIntervals = [1, 2, 3, 4, 6];
  static const List<String> adhanSoundModes = ['full', 'device', 'silent'];
  static const Duration _lateReminderDelay = Duration(minutes: 30);
  static const String _completedPrayerRemindersKey =
      'completed_prayer_reminders_v1';
  static const String _salawatEnabledKey = 'salawat_reminder_enabled_v1';
  static const String _salawatIntervalKey = 'salawat_reminder_interval_v1';
  static const String _dndBypassRequestedKey = 'adhan_dnd_bypass_v1';
  static const String _globalNotificationsEnabledKey =
      'notifications_enabled_v1';
  static const String _notificationLanguageKey = 'notification_language_v1';
  static const String _adhanSoundModeKey = 'adhan_sound_mode_v1';
  static const String _adhanVoiceIdKey = 'adhan_voice_id_v1';
  static const String _backgroundCountdownKey = 'prayer_bg_countdown_v1';
  static const int _backgroundCountdownId = 900;
  static const int _testAdhanNotificationId = 901;

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final BehaviorSubject<ReceivedNotification>
  didReceiveLocalNotificationSubject = BehaviorSubject<ReceivedNotification>();
  final BehaviorSubject<String?> selectNotificationSubject =
      BehaviorSubject<String?>();

  bool _initialized = false;
  bool _notificationsEnabled = true;
  String _languageCode = 'en';
  String _adhanSoundMode = 'full';
  String _adhanVoiceId = AdhanCatalog.defaultVoiceId;
  bool _backgroundCountdownEnabled = true;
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
      final savedAdhanSoundMode = preferences.getString(_adhanSoundModeKey);
      _adhanSoundMode = adhanSoundModes.contains(savedAdhanSoundMode)
          ? savedAdhanSoundMode!
          : 'full';
      _adhanVoiceId = AdhanCatalog.byId(
        preferences.getString(_adhanVoiceIdKey),
      ).id;
      _backgroundCountdownEnabled =
          preferences.getBool(_backgroundCountdownKey) ?? true;
      _notificationsEnabled =
          preferences.getBool(_globalNotificationsEnabledKey) ?? true;

      final launchDetails = await flutterLocalNotificationsPlugin
          .getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp == true) {
        selectNotificationSubject.add(
          launchDetails?.notificationResponse?.payload,
        );
      }
      await rescheduleLastPrayerTimes();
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
    try {
      final timeZone = await FlutterTimezone.getLocalTimezone();
      if (timeZone.identifier.trim().isNotEmpty) {
        tz.setLocalLocation(tz.getLocation(timeZone.identifier));
        return;
      }
    } catch (_) {}
    tz.setLocalLocation(tz.UTC);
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
        body: _languageCode == 'ar'
            ? '$prayerLabel • ${timing.values.first}\nاذكر الله وصلِّ على النبي ﷺ'
            : '$prayerLabel • ${timing.values.first}\nRemember Allah and send blessings upon the Prophet ﷺ.',
        scheduledDate: prayerTime,
        channelId: await _adhanChannelId(),
        channelName: _languageCode == 'ar' ? 'الأذان' : 'Prayer time and Adhan',
        channelDescription: _languageCode == 'ar'
            ? 'تنبيه الصلاة والأذان مع شاشة كاملة عند قفل الهاتف.'
            : 'Prayer and Adhan alert with a full-screen alarm when the phone is locked.',
        playSound: _adhanSoundMode != 'silent',
        useAdhanSound: true,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        channelBypassDnd: await _shouldBypassDnd(),
        fullScreenIntent: true,
        payload: jsonEncode({
          'type': 'prayer_alarm',
          'id': _prayerIdBase + prayerIndex,
          'prayer': prayerName,
          'time': timing.values.first,
        }),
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
    await _scheduleWirdReminder(now);
    await _scheduleSalawatReminders();
    await refreshBackgroundCountdownNotification();
    await checkNotification();
  }

  /// Stops the current Adhan alert while preserving the next daily occurrence.
  /// Cancelling a repeating local notification also removes its next trigger,
  /// so schedule tomorrow again after dismissing today's alert.
  Future<void> stopCurrentPrayerAlarm({
    required int notificationId,
    required String prayerKey,
    required String prayerTime,
  }) async {
    await flutterLocalNotificationsPlugin.cancel(id: notificationId);
    if (!_initialized || !_notificationsEnabled) return;

    final preferences = await SharedPreferences.getInstance();
    if (!(preferences.getBool(_globalNotificationsEnabledKey) ?? true)) return;

    final parsed = _parsePrayerTime(prayerTime);
    if (parsed == null) return;
    final prayerLabel = _prayerLabel(prayerKey);
    await _scheduleNotification(
      id: notificationId,
      title: _languageCode == 'ar' ? 'حان وقت الصلاة' : 'Prayer time',
      body: _languageCode == 'ar'
          ? '$prayerLabel • $prayerTime\nاذكر الله وصلِّ على النبي ﷺ'
          : '$prayerLabel • $prayerTime\nRemember Allah and send blessings upon the Prophet ﷺ.',
      scheduledDate: _nextDailyTime(
        tz.TZDateTime.now(tz.local),
        parsed.$1,
        parsed.$2,
      ),
      channelId: await _adhanChannelId(),
      channelName: _languageCode == 'ar' ? 'الأذان' : 'Prayer time and Adhan',
      channelDescription: _languageCode == 'ar'
          ? 'تنبيه الصلاة والأذان مع شاشة كاملة عند قفل الهاتف.'
          : 'Prayer and Adhan alert with a full-screen alarm when the phone is locked.',
      playSound: _adhanSoundMode != 'silent',
      useAdhanSound: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      channelBypassDnd: await _shouldBypassDnd(),
      fullScreenIntent: true,
      payload: jsonEncode({
        'type': 'prayer_alarm',
        'id': notificationId,
        'prayer': prayerKey,
        'time': prayerTime,
      }),
    );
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

  Future<String> getAdhanSoundMode() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getString(_adhanSoundModeKey) ?? 'full';
    return adhanSoundModes.contains(value) ? value : 'full';
  }

  Future<void> setAdhanSoundMode(String mode) async {
    if (!adhanSoundModes.contains(mode)) return;
    _adhanSoundMode = mode;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_adhanSoundModeKey, mode);
    await rescheduleLastPrayerTimes();
  }

  Future<String> getAdhanVoiceId() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_adhanVoiceIdKey);
    _adhanVoiceId = AdhanCatalog.byId(saved).id;
    return _adhanVoiceId;
  }

  Future<void> setAdhanVoiceId(String voiceId) async {
    _adhanVoiceId = AdhanCatalog.byId(voiceId).id;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_adhanVoiceIdKey, _adhanVoiceId);
    await rescheduleLastPrayerTimes();
  }

  Future<bool> getBackgroundCountdownEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    _backgroundCountdownEnabled =
        preferences.getBool(_backgroundCountdownKey) ?? true;
    return _backgroundCountdownEnabled;
  }

  Future<void> setBackgroundCountdownEnabled(bool enabled) async {
    _backgroundCountdownEnabled = enabled;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_backgroundCountdownKey, enabled);
    await refreshBackgroundCountdownNotification();
  }

  Future<void> refreshBackgroundCountdownNotification() async {
    if (!_initialized) return;
    final preferences = await SharedPreferences.getInstance();
    final enabled = preferences.getBool(_backgroundCountdownKey) ?? true;
    _backgroundCountdownEnabled = enabled;
    if (!enabled ||
        !(preferences.getBool(_globalNotificationsEnabledKey) ?? true) ||
        _lastPrayerTimes.isEmpty) {
      await flutterLocalNotificationsPlugin.cancel(id: _backgroundCountdownId);
      return;
    }

    final now = DateTime.now();
    String? nextName;
    String? nextRawTime;
    DateTime? nextTarget;

    for (final timing in _lastPrayerTimes) {
      if (timing.isEmpty) continue;
      final parsed = _parsePrayerTime(timing.values.first);
      if (parsed == null) continue;
      final atToday = DateTime(now.year, now.month, now.day, parsed.$1, parsed.$2);
      if (atToday.isAfter(now)) {
        nextName = timing.keys.first;
        nextRawTime = timing.values.first;
        nextTarget = atToday;
        break;
      }
    }

    if (nextTarget == null && _lastPrayerTimes.first.isNotEmpty) {
      final first = _lastPrayerTimes.first;
      final parsed = _parsePrayerTime(first.values.first);
      if (parsed != null) {
        nextName = first.keys.first;
        nextRawTime = first.values.first;
        nextTarget = DateTime(
          now.year,
          now.month,
          now.day + 1,
          parsed.$1,
          parsed.$2,
        );
      }
    }

    if (nextTarget == null || nextName == null || nextRawTime == null) return;

    final prayerLabel = _prayerLabel(nextName);
    final title = _languageCode == 'ar'
        ? 'الصلاة القادمة: $prayerLabel ($nextRawTime)'
        : 'Next prayer: $prayerLabel ($nextRawTime)';
    final body = _languageCode == 'ar'
        ? 'العد التنازلي المباشر في الخلفية'
        : 'Live background prayer countdown';

    await flutterLocalNotificationsPlugin.show(
      id: _backgroundCountdownId,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'prayer_countdown_${_languageCode}_v1',
          _languageCode == 'ar' ? 'عداد الصلاة المباشر' : 'Live prayer countdown',
          channelDescription: _languageCode == 'ar'
              ? 'يعرض الوقت المتبقي للصلاة القادمة في شريط الإشعارات.'
              : 'Shows the live countdown to the next prayer in the background.',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          silent: true,
          showWhen: true,
          when: nextTarget.millisecondsSinceEpoch,
          usesChronometer: true,
          chronometerCountDown: true,
          largeIcon: const DrawableResourceAndroidBitmap('sirate_logo'),
          visibility: NotificationVisibility.public,
        ),
      ),
      payload: 'prayer',
    );
  }

  Future<void> sendTestAdhanNotification() async {
    if (!_initialized) {
      await init();
    }
    if (!_initialized) return;
    final selectedVoice = AdhanCatalog.byId(_adhanVoiceId);
    final title = _languageCode == 'ar'
        ? 'معاينة تنبيه الأذان'
        : 'Adhan alert preview';
    final body = _languageCode == 'ar'
        ? 'هكذا سيصل تنبيه الصلاة عند دخول الوقت'
        : 'This is how your prayer alert will appear and sound.';

    await flutterLocalNotificationsPlugin.show(
      id: _testAdhanNotificationId,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          await _adhanChannelId(),
          _languageCode == 'ar' ? 'الأذان' : 'Prayer time and Adhan',
          channelDescription: _languageCode == 'ar'
              ? 'تنبيه الصلاة والأذان مع شاشة كاملة عند قفل الهاتف.'
              : 'Prayer and Adhan alert with a full-screen alarm when the phone is locked.',
          importance: Importance.max,
          priority: Priority.high,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          channelBypassDnd: await _shouldBypassDnd(),
          playSound: _adhanSoundMode != 'silent',
          sound: _adhanSoundMode == 'full'
              ? RawResourceAndroidNotificationSound(
                  selectedVoice.androidRawSound,
                )
              : null,
          largeIcon: const DrawableResourceAndroidBitmap('sirate_logo'),
          styleInformation: BigPictureStyleInformation(
            const DrawableResourceAndroidBitmap('sirate_logo'),
            largeIcon: const DrawableResourceAndroidBitmap('sirate_logo'),
            contentTitle: title,
            summaryText: body,
            hideExpandedLargeIcon: false,
          ),
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          sound: _adhanSoundMode == 'full' ? 'slow_spring_board.aiff' : null,
        ),
      ),
      payload: jsonEncode({
        'type': 'prayer_alarm',
        'id': _testAdhanNotificationId,
        'prayer': 'Fajr',
        'time': '05:00',
      }),
    );
  }

  Future<bool> getSalawatReminderEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_salawatEnabledKey) ?? true;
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
    return preferences.getBool(_dndBypassRequestedKey) ?? true;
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
        !(preferences.getBool(_salawatEnabledKey) ?? true)) {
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

  static const List<(String, String)> _salawatPromptsAr = [
    (
      'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ ﷺ',
      'صلِّ على النبي ﷺ — من صلى عليّ صلاة صلى الله عليه بها عشراً.',
    ),
    (
      'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
      'كلمتان خفيفتان على اللسان، ثقيلتان في الميزان، حبيبتان إلى الرحمن.',
    ),
    (
      'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
      'له الملك وله الحمد وهو على كل شيء قدير — رطّب لسانك بذكر الله.',
    ),
    (
      'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ',
      'من لزم الاستغفار جعل الله له من كل همٍّ فرجاً ومن كل ضيقٍ مخرجاً.',
    ),
    (
      'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَٰهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ',
      'الباقيات الصالحات — أحبُّ الكلام إلى الله.',
    ),
    (
      'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      'كنزٌ من كنوز الجنة — استعن بالله في كل أمرك.',
    ),
    (
      'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
      'طُمأنينة للقلب وتفويضٌ للأمر إلى الله.',
    ),
  ];

  static const List<(String, String)> _salawatPromptsEn = [
    (
      'Send blessings upon Prophet Muhammad ﷺ',
      'Allahumma salli wa sallim ala Nabiyyina Muhammad ﷺ.',
    ),
    (
      'SubhanAllahi wa bihamdihi, SubhanAllahil-Azim',
      'Two phrases light on the tongue, heavy on the Scale, beloved to the Most Merciful.',
    ),
    (
      'La ilaha illAllahu wahdahu la sharika lah',
      'His is the dominion and praise, and He is over all things capable.',
    ),
    (
      'Astaghfirullahal-Azim wa atubu ilayh',
      'Seek forgiveness from Allah — He opens a way out of every hardship.',
    ),
    (
      'SubhanAllah, Alhamdulillah, La ilaha illAllah, Allahu Akbar',
      'The enduring good deeds — the most beloved words to Allah.',
    ),
    (
      'La hawla wa la quwwata illa billah',
      'A treasure from the treasures of Paradise.',
    ),
  ];

  Future<void> _scheduleWirdReminder(tz.TZDateTime now) => _scheduleNotification(
    id: _wirdReminderId,
    title: _languageCode == 'ar'
        ? 'حان وقت قراءة الورد'
        : 'Time for your daily Quran Wird',
    body: _languageCode == 'ar'
        ? 'لا تنسَ وردك اليومي من القرآن الكريم — خصص دقائق لتلاوة آيات الله.'
        : 'Spend a few peaceful minutes reading your daily Quran Wird.',
    scheduledDate: _nextDailyTime(now, 20, 30),
    channelId: 'daily_wird_${_languageCode}_v3',
    channelName: _languageCode == 'ar' ? 'الورد اليومي' : 'Daily Quran Wird',
    channelDescription: _languageCode == 'ar'
        ? 'تذكير يومي لقراءة الورد من القرآن الكريم.'
        : 'Daily reminder to read your Quran Wird.',
    playSound: true,
    payload: 'wird',
  );

  Future<void> _scheduleSalawatReminders() async {
    if (!_notificationsEnabled) return;
    final enabled = await getSalawatReminderEnabled();
    if (!enabled) return;
    final interval = await getSalawatReminderInterval();
    final now = tz.TZDateTime.now(tz.local);
    final prompts = _languageCode == 'ar'
        ? _salawatPromptsAr
        : _salawatPromptsEn;
    var index = 0;
    for (
      var hour = _salawatStartHour;
      hour <= _salawatEndHour && index < _salawatSlots;
      hour += interval
    ) {
      final prompt = prompts[index % prompts.length];
      await _scheduleNotification(
        id: _salawatIdBase + index,
        title: prompt.$1,
        body: prompt.$2,
        scheduledDate: _nextDailyTime(now, hour, 0),
        channelId: 'salawat_reminders_${_languageCode}_v3',
        channelName: _languageCode == 'ar'
            ? 'تذكيرات الذكر والتسبيح'
            : 'Dhikr and Tasbih reminders',
        channelDescription: _languageCode == 'ar'
            ? 'تذكيرات متجددة بالتسبيح والاستغفار والصلاة على النبي ﷺ.'
            : 'Rotating reminders for dhikr, tasbih, and salawat.',
        playSound: true,
        payload: 'salawat',
      );
      index++;
    }
  }

  Future<String> _adhanChannelId() async {
    final bypassDnd = await _shouldBypassDnd();
    final mode = bypassDnd ? 'bypass' : 'standard';
    final raw = AdhanCatalog.byId(_adhanVoiceId).androidRawSound;
    return 'prayer_adhan_${_languageCode}_${_adhanSoundMode}_${raw}_${mode}_v2';
  }

  Future<bool> _shouldBypassDnd() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getBool(_dndBypassRequestedKey) ?? true) &&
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
    channelId: 'prayer_reminders_${_languageCode}_v3',
    channelName: _languageCode == 'ar' ? 'تذكيرات الصلاة' : 'Prayer reminders',
    channelDescription: _languageCode == 'ar'
        ? 'تذكير بالصلاة مع نغمة تنبيه.'
        : 'A gentle reminder to pray with alert tone.',
    playSound: true,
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
    channelId: 'daily_azkar_${_languageCode}_v3',
    channelName: _languageCode == 'ar'
        ? 'أذكار الصباح والمساء'
        : 'Morning and evening Azkar',
    channelDescription: _languageCode == 'ar'
        ? 'تذكير يومي بأذكار الصباح والمساء.'
        : 'Daily reminders for morning and evening remembrance.',
    playSound: true,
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
    bool useAdhanSound = false,
    bool fullScreenIntent = false,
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
        category: fullScreenIntent
            ? AndroidNotificationCategory.alarm
            : AndroidNotificationCategory.reminder,
        fullScreenIntent: fullScreenIntent,
        visibility: NotificationVisibility.public,
        playSound: playSound,
        sound: !playSound
            ? null
            : useAdhanSound
            ? (_adhanSoundMode == 'full'
                  ? RawResourceAndroidNotificationSound(
                      AdhanCatalog.byId(_adhanVoiceId).androidRawSound,
                    )
                  : null)
            : const RawResourceAndroidNotificationSound('slow_spring_board'),
        styleInformation: BigPictureStyleInformation(
          const DrawableResourceAndroidBitmap('sirate_logo'),
          largeIcon: const DrawableResourceAndroidBitmap('sirate_logo'),
          contentTitle: title,
          summaryText: body,
          hideExpandedLargeIcon: false,
        ),
      ),
      iOS: DarwinNotificationDetails(
        sound: playSound
            ? (useAdhanSound && _adhanSoundMode == 'full'
                  ? 'slow_spring_board.aiff'
                  : null)
            : null,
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

  /// Requests Android's special access for full-screen prayer alarms.
  /// On older Android versions this is a no-op handled by the plugin.
  Future<bool> requestFullScreenPrayerPermission() async {
    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return true;
    try {
      return await androidPlugin.requestFullScreenIntentPermission() ?? false;
    } catch (error, stackTrace) {
      log(
        'Full-screen prayer alerts were not enabled.',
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
