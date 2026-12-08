import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../routes/routes.dart';
import '../../../core/notification/notification_service.dart';
import '../../../core/util/bloc/notification/notification_bloc.dart';
import '../../../core/util/constants.dart';
import '../../../core/util/widgets/elevated_button.dart';

class NotificationPermissionScreen extends StatelessWidget {
  const NotificationPermissionScreen({super.key});

  Future<void> _openApp(BuildContext context) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('notification_permission_prompt_dismissed', true);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacementNamed(RouteGenerator.tabScreen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: kPagePadding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 500.h, maxHeight: 0.5.sh),
                child: LottieBuilder.asset(
                  'assets/images/permission/lottie_json/notification_permission.json',
                ),
              ),
              SizedBox(height: 32.h),
              LocalizedText(
                'Allow your notification',
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              LocalizedText(
                'Notifications are used for prayer reminders. You can change this choice later in Settings.',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              LocalizedText(
                'Android may ask for exact alarm access so prayer alerts arrive on time, and full-screen access so the prayer screen can wake your locked phone.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: 32.h),
              CustomElevatedButton(
                onPressed: () async {
                  if (await Permission.notification.request().isGranted) {
                    if (context.mounted) {
                      try {
                        context.read<NotificationBloc>().add(
                          UpdateNotification(),
                        );
                      } catch (_) {}
                    }
                    await NotificationService().init();
                    await NotificationService().requestExactAlarmPermission();
                    await NotificationService()
                        .requestFullScreenPrayerPermission();
                    await NotificationService().setAdhanDndBypassRequested(true);
                    if (!await NotificationService().hasAdhanDndAccess()) {
                      await NotificationService().requestAdhanDndAccess();
                    }
                    await NotificationService().enableNotifications();
                    if (!context.mounted) return;
                    await _openApp(context);
                  } else {
                    await _openApp(context);
                  }
                },
                text: 'Sure, I like that',
              ),
              SizedBox(height: 8.h),
              TextButton(
                onPressed: () => _openApp(context),
                child: LocalizedText('Not now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
