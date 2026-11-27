import 'package:material_ui/material_ui.dart';

import '../../../../routes/routes.dart';
import '../../bookmark/screen/bookmark_screen.dart';
import '../../quran/screen/quran_wird_screen.dart';
import '../../quran/screen/quran_audio_screen.dart';
import '../../salah_tracking/screen/salah_tracking_screen.dart';
import '../../search/screen/search_screen.dart';

class ServiceEntry {
  const ServiceEntry(
    this.title,
    this.category,
    this.icon, {
    this.route,
    this.builder,
  });

  final String title;
  final String category;
  final IconData icon;
  final String? route;
  final WidgetBuilder? builder;

  Future<void> open(BuildContext context) async {
    if (route != null) {
      await Navigator.of(context).pushNamed(route!);
      return;
    }
    final pageBuilder = builder;
    if (pageBuilder != null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: pageBuilder));
    }
  }
}

const serviceCategories = [
  'All',
  'Worship',
  'Islamic Tools',
  'Islamic Knowledge',
  'Personal Journey',
  'Saved and search',
];

final serviceCatalog = <ServiceEntry>[
  ServiceEntry(
    'Quran',
    'Worship',
    Icons.menu_book_rounded,
    route: RouteGenerator.quran,
  ),
  ServiceEntry(
    'Daily Quran Wird',
    'Worship',
    Icons.today_outlined,
    builder: (_) => const QuranWirdScreen(),
  ),
  ServiceEntry(
    'Quran audio player',
    'Worship',
    Icons.headphones_rounded,
    builder: (_) => const QuranAudioScreen(),
  ),
  ServiceEntry(
    'Salah Tracker',
    'Worship',
    Icons.mosque_outlined,
    route: RouteGenerator.salahTracking,
  ),
  ServiceEntry(
    'Tasbih',
    'Worship',
    Icons.touch_app_outlined,
    route: RouteGenerator.tasbih,
  ),
  ServiceEntry(
    'Azkars',
    'Worship',
    Icons.spa_outlined,
    route: RouteGenerator.azkar,
  ),
  ServiceEntry(
    'Fasting Tracker',
    'Worship',
    Icons.nightlight_outlined,
    route: RouteGenerator.fastingTracker,
  ),
  ServiceEntry(
    'Hijri Calendar',
    'Islamic Tools',
    Icons.calendar_month_rounded,
    route: RouteGenerator.hijriCalendar,
  ),
  ServiceEntry(
    'Prayer Timing',
    'Islamic Tools',
    Icons.schedule_rounded,
    route: RouteGenerator.prayerTimingPage,
  ),
  ServiceEntry(
    'Qibla',
    'Islamic Tools',
    Icons.explore_outlined,
    route: RouteGenerator.qibla,
  ),
  ServiceEntry(
    'Zakat Calculator',
    'Islamic Tools',
    Icons.calculate_outlined,
    route: RouteGenerator.zakatCalculator,
  ),
  ServiceEntry(
    'Hadith',
    'Islamic Knowledge',
    Icons.menu_book_outlined,
    route: RouteGenerator.hadith,
  ),
  ServiceEntry(
    'Dua',
    'Islamic Knowledge',
    Icons.volunteer_activism_outlined,
    route: RouteGenerator.dua,
  ),
  ServiceEntry(
    'Names of Allah',
    'Islamic Knowledge',
    Icons.auto_awesome_outlined,
    route: RouteGenerator.allahName,
  ),
  ServiceEntry(
    'Live TV',
    'Islamic Knowledge',
    Icons.live_tv_rounded,
    route: RouteGenerator.liveTv,
  ),
  ServiceEntry(
    'Statistics',
    'Personal Journey',
    Icons.insights_outlined,
    builder: (_) => const SalahTrackingScreen(showStatistics: true),
  ),
  ServiceEntry(
    'Quran Search',
    'Saved and search',
    Icons.search_rounded,
    builder: (_) => const SearchScreen(),
  ),
  ServiceEntry(
    'Bookmarks',
    'Saved and search',
    Icons.bookmark_border_rounded,
    builder: (_) => const BookmarkScreen(),
  ),
];
