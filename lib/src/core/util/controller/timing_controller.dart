import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import '../../../core/network/api_service.dart';
import '../../../core/network/network_client.dart';
import '../../../core/util/constants.dart';
import '../../error/error_code.dart';
import '../../notification/notification_service.dart';
import '../model/timing.dart';

/// class to differentiate next prayer time
class TimingController {
  final Timings timings;

  /// index of the prayer timing
  int _timingCount = 0;

  /// weather to look for result for tomorrow
  bool _forTomorrow = false;

  /// list to store data for each prayer timing
  late final List<Map<String, String>> _timingsList;

  TimingController(this.timings) {
    _timingsList = [
      {'Fajr': timings.fajr},
      {'Dhuhr': timings.dhuhr},
      {'Asr': timings.asr},
      {'Maghrib': timings.maghrib},
      {'Isha': timings.isha},
    ];
    getTimingCount();
  }

  static (int, int)? parseHourMinute(String value) {
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(value.trim());
    if (match == null) return null;
    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return null;
    }
    return (hour, minute);
  }

  static DateTime? atDate(String hhmm, DateTime date) {
    final parsed = parseHourMinute(hhmm);
    if (parsed == null) return null;
    return DateTime(date.year, date.month, date.day, parsed.$1, parsed.$2);
  }

  /// Returns the next prayer window with remaining duration and elapsed progress
  /// between the previous prayer and the next prayer.
  ({
    String name,
    String rawTime,
    DateTime targetTime,
    Duration remaining,
    double progress,
  })?
  nextPrayerWindow([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final ordered = <MapEntry<String, String>>[
      MapEntry('Fajr', timings.fajr),
      MapEntry('Dhuhr', timings.dhuhr),
      MapEntry('Asr', timings.asr),
      MapEntry('Maghrib', timings.maghrib),
      MapEntry('Isha', timings.isha),
    ];

    DateTime? prevTime;
    for (var i = 0; i < ordered.length; i++) {
      final entry = ordered[i];
      final target = atDate(entry.value, now);
      if (target == null) continue;
      if (now.isBefore(target)) {
        if (i > 0) {
          prevTime = atDate(ordered[i - 1].value, now);
        } else {
          final isha = atDate(timings.isha, now);
          prevTime = isha?.subtract(const Duration(days: 1));
        }
        final remaining = target.difference(now);
        final totalSeconds = prevTime != null
            ? target.difference(prevTime).inSeconds
            : 0;
        final elapsedSeconds = prevTime != null
            ? now.difference(prevTime).inSeconds
            : 0;
        final progress = totalSeconds > 0
            ? (elapsedSeconds / totalSeconds).clamp(0.0, 1.0)
            : 0.0;
        return (
          name: entry.key,
          rawTime: entry.value,
          targetTime: target,
          remaining: remaining,
          progress: progress,
        );
      }
    }

    final fajr = atDate(timings.fajr, now);
    final isha = atDate(timings.isha, now);
    if (fajr == null) return null;
    final tomorrowFajr = fajr.add(const Duration(days: 1));
    final remaining = tomorrowFajr.difference(now);
    final totalSeconds = isha != null
        ? tomorrowFajr.difference(isha).inSeconds
        : 0;
    final elapsedSeconds = isha != null ? now.difference(isha).inSeconds : 0;
    final progress = totalSeconds > 0
        ? (elapsedSeconds / totalSeconds).clamp(0.0, 1.0)
        : 0.0;
    return (
      name: 'Fajr',
      rawTime: timings.fajr,
      targetTime: tomorrowFajr,
      remaining: remaining,
      progress: progress,
    );
  }

  ({
    String name,
    String rawTime,
    DateTime startedAt,
    Duration elapsed,
  })?
  currentPrayerWindow([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final ordered = <MapEntry<String, String>>[
      MapEntry('Fajr', timings.fajr),
      MapEntry('Dhuhr', timings.dhuhr),
      MapEntry('Asr', timings.asr),
      MapEntry('Maghrib', timings.maghrib),
      MapEntry('Isha', timings.isha),
    ];

    for (var i = ordered.length - 1; i >= 0; i--) {
      final atToday = atDate(ordered[i].value, now);
      if (atToday != null && !now.isBefore(atToday)) {
        return (
          name: ordered[i].key,
          rawTime: ordered[i].value,
          startedAt: atToday,
          elapsed: now.difference(atToday),
        );
      }
    }

    final ishaYesterday = atDate(timings.isha, now)?.subtract(
      const Duration(days: 1),
    );
    if (ishaYesterday == null) return null;
    return (
      name: 'Isha',
      rawTime: timings.isha,
      startedAt: ishaYesterday,
      elapsed: now.difference(ishaYesterday),
    );
  }

  /// find which prayer time is next according to current time
  void getTimingCount() {
    final DateTime currentTime = DateTime.now();

    for (final Map<String, String> timing in _timingsList) {
      final parsed = parseHourMinute(timing.entries.first.value);
      if (parsed == null) continue;
      final atToday = DateTime(
        currentTime.year,
        currentTime.month,
        currentTime.day,
        parsed.$1,
        parsed.$2,
      );
      if (!atToday.isAfter(currentTime)) {
        _timingCount++;
      }
    }

    if (_timingCount >= _timingsList.length) {
      _timingCount = 0;
      _forTomorrow = true;
    }
  }

  /// if index is 5, this means today's prayer timing is finished,
  /// hence, the index is back to 0 (for the next day)
  int get timingCount => _timingCount;
  bool get forTomorrow => _forTomorrow;
  List<Map<String, String>> get timingsList => _timingsList;
  Map<String, String> get currentTiming => _timingsList[_timingCount];
  String get prayer => _timingsList[_timingCount].entries.first.key;
  String get time => _timingsList[_timingCount].entries.first.value;
}

/// function to call api and get prayer timings
Future<Either<Failure, Timing>> getPrayerTiming(
  double latitude,
  double longitude, {
  bool forTomorrow = false,
  required int method,
  required int school,
  required int dayOffset,
  required int hijriAdjustmentDays,
}) async {
  /// initiate apiservice class to perform get request to get prayer timing
  ApiService apiService = ApiService(
    networkClient: NetworkClient(PRAYER_TIMING_URL),
  );

  /// query parameters for get request to get praying timing from api
  Map<String, Object> params = {
    'latitude': latitude,
    'longitude': longitude,
    'method': method,
    'school': school,
    'adjustment': hijriAdjustmentDays,
  };

  /// current date for getting praying timing from api
  final baseDate = DateTime.now().add(
    Duration(days: dayOffset + (forTomorrow ? 1 : 0)),
  );

  final timestamp =
      ((DateTime(
                baseDate.year,
                baseDate.month,
                baseDate.day,
              ).millisecondsSinceEpoch) /
              1000)
          .floor();

  try {
    final Response timingResponse = await apiService.getPrayerTiming(
      timestamp,
      params,
    );

    if (timingResponse.statusCode == 200) {
      return Right(
        Timing.fromJson(timingResponse.data as Map<String, dynamic>),
      );
    }

    return Left(
      RemoteFailure(
        message: 'Server error (${timingResponse.statusCode})',
        errorType: DioExceptionType.badResponse,
      ),
    );
  } on RemoteException catch (e) {
    String errorMessage = e.dioError.name;
    int? errorCode;
    for (final error in RemoteErrorCode.remoteErrors) {
      if (e.dioError.name.contains(error['rawMessage'].toString())) {
        errorMessage = error['message'].toString();
        errorCode = error['errorCode'] as int;
      }
    }
    return Left(
      RemoteFailure(
        message: errorMessage,
        errorType: e.dioError,
        errorCode: errorCode,
      ),
    );
  } on DioException catch (e) {
    return Left(
      RemoteFailure(
        message: 'Connection failed. Please check your internet and try again.',
        errorType: e.type,
      ),
    );
  } catch (_) {
    return Left(
      RemoteFailure(
        message: 'Unable to load prayer times.',
        errorType: DioExceptionType.unknown,
      ),
    );
  }
}

String convertTimeTo12HourFormat(String timing) {
  int hour = int.parse(timing.split(':')[0]);
  final int min = int.parse(timing.split(':')[1]);
  String minInString = min.toString();
  String amPm = 'AM';

  if (hour >= 12) {
    amPm = 'PM';
  }

  if (hour > 12) {
    hour -= 12;
  }
  if (hour == 0) {
    hour = 12;
  }

  if (min < 10) {
    minInString = '0$min';
  }

  return '$hour:$minInString $amPm';
}

Future<List<Map<String, Object>>> loadLocalNotification(
  List<Map<String, String>> timingsList,
) async {
  return [
    for (var index = 0; index < timingsList.length; index++)
      if (timingsList[index].isNotEmpty)
        {
          'id': index,
          'title': timingsList[index].keys.first,
          'time': timingsList[index].values.first,
        },
  ];
}

Future<void> addToLocalNotification(
  List<Map<String, Object>> notifications,
) async {
  final timings = <Map<String, String>>[];
  for (final notification in notifications) {
    final title = notification['title']?.toString();
    final time = notification['time']?.toString();
    if (title != null && time != null) timings.add({title: time});
  }
  await NotificationService().schedulePrayerNotifications(timings);
}
