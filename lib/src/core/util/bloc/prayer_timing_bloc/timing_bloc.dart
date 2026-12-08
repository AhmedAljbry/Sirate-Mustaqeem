import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/util/controller/timing_controller.dart';
import '../../../error/failures.dart';
import '../../../notification/notification_service.dart';
import '../../model/timing.dart';
import '../location/location_bloc.dart';

part 'timing_event.dart';
part 'timing_state.dart';

class TimingBloc extends Bloc<TimingEvent, TimingState> {
  /// storage for data to prevent unneccessary api call
  Timing? _timing;
  List<Map<String, Object>> _notificationList = [];

  /// constructor
  TimingBloc() : super(TimingInitial()) {
    on<TimingEvent>((event, emit) async {
      if (event is RequestTiming) {
        emit(TimingLoading());

        if (!(event.locationState is LocationSuccess)) {
          emit(
            TimingFailed(
              event.locationState.failure ??
                  LocalFailure(error: 0, message: 'Location unavailable'),
            ),
          );
        } else {
          final result = await getPrayerTiming(
            event.locationState.latitude,
            event.locationState.longitude,
            method: event.method,
            school: event.school,
            dayOffset: event.dayOffset,
            hijriAdjustmentDays: event.hijriAdjustmentDays,
          );

          if (result.isLeft()) {
            final cached = await _loadCachedTiming();
            if (cached != null) {
              _timing = cached;
              emit(TimingLoaded(cached));
              return;
            }
            emit(
              TimingFailed(
                result.fold((failure) => failure, (_) => throw StateError('')),
              ),
            );
            return;
          }

          final timing = result.fold(
            (_) => throw StateError('Prayer-time result was empty.'),
            (value) => value,
          );
          _timing = timing;
          emit(TimingLoaded(timing));
          unawaited(_saveCachedTiming(timing));
          unawaited(
            _prepareNotifications(
              timing,
              enabled: event.notificationEnabled == PermissionStatus.granted,
            ).catchError((_) {}),
          );
        }
      } else if (event is RequestTimingForTomorrow) {
        emit(TimingLoading());

        if (!(event.locationState is LocationSuccess)) {
          emit(TimingFailed(event.locationState.failure!));
          return;
        }

        final result = await getPrayerTiming(
          event.locationState.latitude,
          event.locationState.longitude,
          forTomorrow: true,
          method: event.method,
          school: event.school,
          dayOffset: event.dayOffset,
          hijriAdjustmentDays: event.hijriAdjustmentDays,
        );

        if (result.isLeft()) {
          emit(
            TimingFailed(result.fold((l) => l, (r) => throw StateError(''))),
          );
          return;
        }

        final timing = result.fold((l) => throw StateError(''), (r) => r);
        _timing = timing;
        emit(TimingLoaded(timing));
        unawaited(
          _prepareNotifications(
            timing,
            enabled: event.notificationEnabled == PermissionStatus.granted,
          ).catchError((_) {}),
        );
      }
      /// when initialize app and toggle switch
      ///
      else if (event is PushNotification) {
        if (_notificationList.isEmpty && _timing != null) {
          await _prepareNotifications(_timing!, enabled: true);
        } else if (_notificationList.isNotEmpty) {
          await addToLocalNotification(_notificationList);
        }
      }
      /// cancel all notification when toggle switch
      ///
      else if (event is CancelNotification) {
        await NotificationService().cancelAllNotifications();
      }
      /// if data is not yet outdated, we just update the data
      /// to the new [dataCount] from [TimingController]
      else if (event is UpdateTiming) {
        if (_timing != null) {
          final Timing timing = Timing(
            code: _timing!.code,
            data: _timing!.data,
            status: _timing!.status,
          );

          emit(TimingLoaded(timing));
        }
      }
    });
  }

  static const String _cachedTimingKey = 'cached_prayer_timing_v1';

  Future<void> _saveCachedTiming(Timing timing) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cachedTimingKey, timing.toRawJson());
    } catch (_) {}
  }

  Future<Timing?> _loadCachedTiming() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cachedTimingKey);
      if (raw == null || raw.isEmpty) return null;
      return Timing.fromRawJson(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> _prepareNotifications(
    Timing timing, {
    required bool enabled,
  }) async {
    final controller = TimingController(timing.data.timings);
    NotificationService().rememberPrayerTimes(controller.timingsList);
    _notificationList = await loadLocalNotification(controller.timingsList);
    if (enabled) {
      await addToLocalNotification(_notificationList);
    } else {
      await NotificationService().cancelAllNotifications();
    }
  }
}
