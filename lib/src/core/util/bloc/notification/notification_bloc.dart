import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../notification/notification_service.dart';

part 'notification_event.dart';
part 'notification_state.dart';

class NotificationBloc
    extends HydratedBloc<NotificationEvent, NotificationState> {
  NotificationBloc() : super(const NotificationState(PermissionStatus.denied)) {
    on<NotificationEvent>((event, emit) async {
      if (event is UpdateNotification) {
        // `restricted` is the app's persisted opt-out state. Keep it until the
        // user turns notifications back on; otherwise refresh from the OS so
        // first-run Android permission denial is not mistaken for approval.
        if (state.status == PermissionStatus.restricted) return;
        final permission = await Permission.notification.status;
        emit(NotificationState(permission));
        if (permission.isGranted) {
          await NotificationService().enableNotifications();
        } else {
          await NotificationService().cancelAllNotifications();
        }
      }
      if (event is ToggleNotification) {
        if (state.status == PermissionStatus.denied) {
          final permission = await Permission.notification.request();
          emit(NotificationState(permission));
          if (permission.isGranted) {
            await NotificationService().requestExactAlarmPermission();
            await NotificationService().requestFullScreenPrayerPermission();
            await NotificationService().enableNotifications();
          }
        } else if (state.status == PermissionStatus.permanentlyDenied) {
          emit(const NotificationState(PermissionStatus.permanentlyDenied));
        } else if (state.status == PermissionStatus.restricted) {
          final systemPermission = await Permission.notification.status;
          final permission = systemPermission.isGranted
              ? systemPermission
              : await Permission.notification.request();
          emit(NotificationState(permission));
          if (permission.isGranted) {
            await NotificationService().requestExactAlarmPermission();
            await NotificationService().requestFullScreenPrayerPermission();
            await NotificationService().enableNotifications();
          }
        } else if (state.status == PermissionStatus.granted) {
          final systemPermission = await Permission.notification.status;
          if (systemPermission.isGranted) {
            await NotificationService().cancelAllNotifications();
            emit(const NotificationState(PermissionStatus.restricted));
          } else {
            final permission = systemPermission.isPermanentlyDenied
                ? systemPermission
                : await Permission.notification.request();
            emit(NotificationState(permission));
            if (permission.isGranted) {
              await NotificationService().requestExactAlarmPermission();
              await NotificationService().requestFullScreenPrayerPermission();
              await NotificationService().enableNotifications();
            }
          }
        }
      }
    });
  }

  @override
  NotificationState? fromJson(Map<String, dynamic> json) {
    try {
      PermissionStatus status = PermissionStatus.denied;
      switch (json['status'] as int) {
        case 1:
          status = PermissionStatus.denied;
          break;
        case 2:
          status = PermissionStatus.permanentlyDenied;
          break;
        case 3:
          status = PermissionStatus.granted;
          break;
        case 4:
          status = PermissionStatus.restricted;
          break;

        default:
          status = PermissionStatus.denied;
      }
      return NotificationState(status);
    } catch (e) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(NotificationState state) {
    try {
      int value = 0;
      switch (state.status) {
        case PermissionStatus.denied:
          value = 1;
          break;
        case PermissionStatus.permanentlyDenied:
          value = 2;
          break;
        case PermissionStatus.granted:
          value = 3;
          break;
        case PermissionStatus.restricted:
          value = 4;
          break;
        default:
          value = 0;
      }
      return {'status': value};
    } catch (e) {
      return null;
    }
  }
}
