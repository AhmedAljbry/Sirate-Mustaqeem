import 'package:material_ui/material_ui.dart';

import '../src/core/localization/localized_text.dart';
import '../src/features/allah_name/screen/allah_name_screen.dart';
import '../src/features/bottom_tab/screen/tab_screen.dart';
import '../src/features/dua/screen/dua_screen.dart';
import '../src/features/hadith/screen/hadith_screen.dart';
import '../src/features/hijri_calendar/screen/hijri_calendar_screen.dart';
import '../src/features/error/screen/database_error_screen.dart';
import '../src/features/fasting/screen/fasting_tracker_screen.dart';
import '../src/features/live_tv/screen/live_tv_screen.dart';
import '../src/features/azkar/screen/azkar_screen.dart';
import '../src/features/backup_restore/screen/backup_restore_screen.dart';
import '../src/features/permission/screen/location_permission_screen.dart';
import '../src/features/permission/screen/notification_permission_screen.dart';
import '../src/features/prayer_timing/screen/prayer_timing_screen.dart';
import '../src/features/prayer_timing/screen/prayer_time_settings_screen.dart';
import '../src/features/prayer_timing/screen/prayer_alarm_screen.dart';
import '../src/features/salah_tracking/screen/salah_tracking_screen.dart';
import '../src/features/qibla/screen/qibla_screen.dart';
import '../src/features/quran/screen/option_screen.dart';
import '../src/features/quran/screen/quran_screen.dart';
import '../src/features/setting/screen/privacy_policy_screen.dart';
import '../src/features/setting/screen/setting_screen.dart';
import '../src/features/setting/screen/thankyou_screen.dart';
import '../src/features/splash/screen/splash_screen.dart';
import '../src/features/tasbih/screen/tasbih_screen.dart';
import '../src/features/zakat/screen/zakat_calculator_screen.dart';

class RouteGenerator {
  static const String splash = '/';
  static const String tabScreen = '/tab';
  static const String prayerTimingPage = '/prayer_timing';
  static const String prayerAlarm = '/prayer_alarm';
  static const String prayerTimeSettings = '/prayer_time_settings';
  static const String salahTracking = '/salah_tracking';
  static const String qibla = '/qibla';
  static const String thankyou = '/thank_you';
  static const String databaseError = '/database_error';
  static const String allahName = '/allah_name';
  static const String tasbih = '/tasbih';
  static const String dua = '/dua';
  static const String quran = '/quran';
  static const String quranSettings = '/quran_settings';
  static const String setting = '/setting';
  static const String privacyPolicy = '/privacy_policy';
  static const String liveTv = '/live_tv';
  static const String azkar = '/azkar';
  static const String hadith = '/hadith';
  static const String backupRestore = '/backup_restore';
  static const String fastingTracker = '/fasting_tracker';
  static const String hijriCalendar = '/hijri_calendar';
  static const String zakatCalculator = '/zakat_calculator';
  static const String locationPermission = '/location_permission';
  static const String notificationPermission = '/notification_permission';

  RouteGenerator._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case tabScreen:
        return MaterialPageRoute(builder: (_) => const TabScreen());
      case prayerTimingPage:
        return MaterialPageRoute(builder: (_) => const PrayerTimingScreen());
      case prayerAlarm:
        final details = settings.arguments;
        if (details is PrayerAlarmDetails) {
          return MaterialPageRoute(
            builder: (_) => PrayerAlarmScreen(details: details),
          );
        }
        return MaterialPageRoute(builder: (_) => const PrayerTimingScreen());
      case prayerTimeSettings:
        return MaterialPageRoute(
          builder: (_) => const PrayerTimeSettingsScreen(),
        );
      case salahTracking:
        return MaterialPageRoute(builder: (_) => const SalahTrackingScreen());
      case qibla:
        return MaterialPageRoute(builder: (_) => const QiblaScreen());
      case thankyou:
        return MaterialPageRoute(builder: (_) => const ThankyouScreen());
      case databaseError:
        return MaterialPageRoute(builder: (_) => const DatabaseErrorScreen());
      case allahName:
        return MaterialPageRoute(builder: (_) => const AllahNameScreen());
      case tasbih:
        return MaterialPageRoute(builder: (_) => const TasbihScreen());
      case dua:
        return MaterialPageRoute(builder: (_) => const DuaScreen());
      case quran:
        return MaterialPageRoute(builder: (_) => const QuranScreen());
      case quranSettings:
        return MaterialPageRoute(builder: (_) => const OptionScreen());
      case setting:
        return MaterialPageRoute(builder: (_) => const SettingScreen());
      case privacyPolicy:
        return MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen());
      case liveTv:
        return MaterialPageRoute(builder: (_) => const LiveTvScreen());
      case azkar:
        return MaterialPageRoute(builder: (_) => const AzkarScreen());
      case hadith:
        return MaterialPageRoute(builder: (_) => const HadithScreen());
      case backupRestore:
        return MaterialPageRoute(builder: (_) => const BackupRestoreScreen());
      case fastingTracker:
        return MaterialPageRoute(builder: (_) => const FastingTrackerScreen());
      case hijriCalendar:
        return MaterialPageRoute(builder: (_) => const HijriCalendarScreen());
      case zakatCalculator:
        return MaterialPageRoute(builder: (_) => const ZakatCalculatorScreen());
      case locationPermission:
        return MaterialPageRoute(
          builder: (_) => const LocationPermissionScreen(),
        );
      case notificationPermission:
        return MaterialPageRoute(
          builder: (_) => const NotificationPermissionScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const _RouteNotFoundScreen(),
        );
    }
  }
}

class _RouteNotFoundScreen extends StatelessWidget {
  const _RouteNotFoundScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Route not found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.route_outlined,
                size: 56,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              const LocalizedText(
                'Route not found',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () {
                  final navigator = Navigator.of(context);
                  if (navigator.canPop()) {
                    navigator.popUntil((route) => route.isFirst);
                  } else {
                    navigator.pushReplacementNamed(RouteGenerator.tabScreen);
                  }
                },
                icon: const Icon(Icons.home_rounded),
                label: const LocalizedText('Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
