import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../../home/screen/home_screen.dart';
import '../../../prayer_timing/screen/prayer_timing_screen.dart';
import '../../../quran/screen/quran_screen.dart';
import '../../../services/screen/services_screen.dart';
import '../../../worship/screen/worship_dashboard_screen.dart';

part 'tab_event.dart';
part 'tab_state.dart';

class TabBloc extends Bloc<TabEvent, TabState> {
  TabBloc() : super(TabState(0, pages[0])) {
    on<TabEvent>((event, emit) async {
      if (event is SetTab) {
        emit(TabState(event.index, pages[event.index]));
      }
    });
  }
}

final List<Widget> pages = [
  const HomeScreen(),
  const QuranScreen(fromNav: true),
  const WorshipDashboardScreen(),
  const ServicesScreen(),
  const PrayerTimingScreen(),
];
