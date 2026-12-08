import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/update/app_update_service.dart';
import '../../../core/util/bloc/location/location_bloc.dart';
import '../../home/widget/waqf_dedication_card.dart';
import '../../../core/util/bloc/notification/notification_bloc.dart';
import '../../../core/util/bloc/prayer_time_config/prayer_time_config_bloc.dart';
import '../../../core/util/bloc/prayer_timing_bloc/timing_bloc.dart';
import '../../../core/util/controller/notification_controller.dart';
import '../widget/tab_scaffold.dart';

class TabScreen extends StatefulWidget {
  const TabScreen();

  @override
  State<TabScreen> createState() => _TabScreenState();
}

class _TabScreenState extends State<TabScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    configureDidReceiveLocalNotificationSubject(context);
    configureSelectNotificationSubject(context);
    WidgetsBinding.instance.addObserver(this);
    BlocProvider.of<NotificationBloc>(context).add(UpdateNotification());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await WaqfDedicationDialog.showIfFirstLaunch(context);
      if (mounted) {
        unawaited(AppUpdateService.instance.checkForUpdate(context));
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      BlocProvider.of<NotificationBloc>(context).add(UpdateNotification());
      BlocProvider.of<TimingBloc>(context).add(UpdateTiming());
      Permission.location.status.then((permission) {
        if (mounted && permission.isGranted) {
          BlocProvider.of<LocationBloc>(context).add(InitLocation());
        }
      });

      // Allow the OS permission refresh to complete before recreating schedules.
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        if (BlocProvider.of<NotificationBloc>(context).state.status ==
            PermissionStatus.granted) {
          BlocProvider.of<TimingBloc>(context).add(PushNotification());
        } else {
          BlocProvider.of<TimingBloc>(context).add(CancelNotification());
        }
      });
    }

    super.didChangeAppLifecycleState(state);
  }

  @override
  void didChangeDependencies() {
    final locationState = BlocProvider.of<LocationBloc>(context).state;
    if (locationState is! LocationSuccess &&
        locationState is! LocationLoading) {
      BlocProvider.of<LocationBloc>(context).add(InitLocation());
    }

    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LocationBloc, LocationState>(
      listenWhen: (previous, current) =>
          (current is LocationSuccess && previous is! LocationSuccess) ||
          (current is LocationFailed && previous is! LocationFailed),
      listener: (context, location) {
        final config = context.read<PrayerTimeConfigBloc>().state;
        final notificationStatus = context
            .read<NotificationBloc>()
            .state
            .status;
        final timingBloc = context.read<TimingBloc>();
        if (location is LocationSuccess) {
          timingBloc.add(
            RequestTiming(
              notificationStatus,
              location,
              config.method.id,
              config.school.id,
              config.dayOffset,
              config.hijriAdjustmentDays,
            ),
          );
        } else if (location is LocationFailed &&
            timingBloc.state is! TimingLoaded) {
          timingBloc.add(
            RequestTiming(
              notificationStatus,
              const LocationSuccess(21.4225, 39.8262, null),
              config.method.id,
              config.school.id,
              config.dayOffset,
              config.hijriAdjustmentDays,
            ),
          );
        }
      },
      child: const TabScaffold(),
    );
  }
}
