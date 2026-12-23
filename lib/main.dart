import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import 'routes/routes.dart';
import 'src/core/design/app_design_system.dart';
import 'src/core/error/app_error_reporter.dart';
import 'src/core/notification/notification_service.dart';
import 'src/core/localization/language_cubit.dart';
import 'src/core/util/bloc/allah_names/allah_name_bloc.dart';
import 'src/core/util/bloc/database/database_bloc.dart';
import 'src/core/util/bloc/dua/dua_bloc.dart';
import 'src/core/util/bloc/juz/juz_bloc.dart';
import 'src/core/util/bloc/location/location_bloc.dart';
import 'src/core/util/bloc/notification/notification_bloc.dart';
import 'src/core/util/bloc/prayer_timing_bloc/timing_bloc.dart';
import 'src/core/util/bloc/prayer_time_config/prayer_time_config_bloc.dart';
import 'src/core/util/bloc/quran/quran_bloc.dart';
import 'src/core/util/bloc/quran_audio/quran_audio_bloc.dart';
import 'src/core/util/bloc/surah/surah_bloc.dart';
import 'src/core/util/bloc/tasbih/tasbih_bloc.dart';
import 'src/core/util/bloc/theme/theme_bloc.dart';
import 'src/core/util/bloc/time_format/time_format_bloc.dart';
import 'src/core/util/theme.dart';
import 'src/features/bottom_tab/bloc/tab/tab_bloc.dart';
import 'src/features/quran/bloc/quran_theme/quran_theme_bloc.dart';
import 'src/features/quran/cubit/quran_section_cubit.dart';
import 'src/features/quran/cubit/quran_wird_cubit.dart';
import 'src/features/splash/screen/splash_screen.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppErrorReporter.install();
  GoogleFonts.config.allowRuntimeFetching = false;
  await ScreenUtil.ensureScreenSize();
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(
      (await getApplicationDocumentsDirectory()).path,
    ),
  );
  final savedNotificationSettings = HydratedBloc.storage.read(
    'NotificationBloc',
  );
  final notificationsDisabled =
      savedNotificationSettings is Map &&
      savedNotificationSettings['status'] == 4;
  final savedLanguage = HydratedBloc.storage.read('LanguageCubit');
  final languageCode = savedLanguage is Map
      ? savedLanguage['languageCode']?.toString() ?? 'en'
      : WidgetsBinding.instance.platformDispatcher.locale.languageCode;

  runApp(MyApp());

  // Initialize local notifications and timezone database after first frame
  // so cold startup is immediate and never blocks the splash screen.
  unawaited(
    _initNotificationsInBackground(
      notificationsDisabled: notificationsDisabled,
      languageCode: languageCode,
    ),
  );
}

Future<void> _initNotificationsInBackground({
  required bool notificationsDisabled,
  required String languageCode,
}) async {
  final notifications = NotificationService();
  await notifications.init();
  if (notificationsDisabled) {
    await notifications.cancelAllNotifications();
  }
  await notifications.setPreferredLanguage(languageCode);
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ThemeBloc()),
        BlocProvider(create: (context) => LanguageCubit()),
        BlocProvider(create: (context) => TimeFormatBloc()),
        BlocProvider(create: (context) => NotificationBloc()),
        BlocProvider(create: (context) => QuranThemeBloc()),
        BlocProvider(create: (context) => QuranSectionCubit()),
        BlocProvider(create: (context) => QuranWirdCubit()),
        BlocProvider(create: (context) => TimingBloc()),

        BlocProvider(create: (context) => PrayerTimeConfigBloc()),
        BlocProvider(create: (context) => AllahNameBloc()),
        BlocProvider(create: (context) => DuaBloc()),
        BlocProvider(create: (context) => QuranBloc()),
        BlocProvider(create: (context) => QuranAudioBloc()),
        BlocProvider(create: (context) => SurahBloc()),
        BlocProvider(create: (context) => TasbihBloc()),
        BlocProvider(create: (context) => JuzBloc()),
        BlocProvider(create: (context) => DatabaseBloc()),
        BlocProvider(create: (context) => TabBloc()),
        BlocProvider(create: (context) => LocationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(414, 896),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, state) {
              return BlocBuilder<LanguageCubit, Locale>(
                builder: (context, locale) {
                  ThemeData localizeTheme(ThemeData theme) =>
                      locale.languageCode == 'ar'
                      ? theme.copyWith(
                          textTheme: AppTypography.forBrightness(
                            theme.brightness,
                            isArabic: true,
                          ),
                        )
                      : theme;

                  return MaterialApp(
                    title: 'Sirate Mustaqeem',
                    debugShowCheckedModeBanner: false,
                    color: Colors.white,
                    locale: locale,
                    supportedLocales: const [Locale('en'), Locale('ar')],
                    localizationsDelegates:
                        GlobalMaterialLocalizations.delegates,
                    theme: localizeTheme(kAppThemeData[AppTheme.light]!),
                    darkTheme: localizeTheme(kAppThemeData[AppTheme.dark]!),
                    themeMode: state.themeMode,
                    themeAnimationDuration: AppMotion.effective(
                      context,
                      AppMotion.theme,
                    ),
                    themeAnimationCurve: AppMotion.curve,
                    navigatorKey: appNavigatorKey,
                    home: const SplashScreen(),
                    onGenerateRoute: RouteGenerator.generateRoute,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
