import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/design/motivational_celebration.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../bottom_tab/bloc/tab/tab_bloc.dart';
import '../../salah_tracking/data/salah_statistics.dart';
import '../../salah_tracking/data/salah_tracking_repository.dart';
import '../../salah_tracking/screen/salah_tracking_screen.dart';

class PersonalProgressCard extends StatefulWidget {
  const PersonalProgressCard({super.key});

  @override
  State<PersonalProgressCard> createState() => _PersonalProgressCardState();
}

class _PersonalProgressCardState extends State<PersonalProgressCard> {
  Database? _database;
  Future<SalahDaySummary>? _summary;
  Future<int>? _pointsFuture;
  bool _wasVisible = false;
  String? _date;

  @override
  Widget build(BuildContext context) {
    final database = context.watch<DatabaseBloc>().db;
    final visible =
        context.watch<TabBloc>().state.index == 0 &&
        (ModalRoute.isCurrentOf(context) ?? true);
    final today = DateTime.now();
    final date = localDateKey(today);
    if (!identical(_database, database) ||
        (visible && (!_wasVisible || _date != date))) {
      _database = database;
      _date = date;
      final weekStart = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: today.weekday % 7));
      _summary = database == null
          ? null
          : SalahTrackingRepository(database)
                .getRecordsBetween(weekStart, today)
                .then(SalahDaySummary.fromRecords);
      _pointsFuture = MotivationalCelebration.getRewardPoints();
    }
    _wasVisible = visible;

    return FutureBuilder<SalahDaySummary>(
      future: _summary,
      builder: (context, snapshot) {
        final summary = snapshot.data;
        return FutureBuilder<int>(
          future: _pointsFuture,
          builder: (context, ptsSnap) {
            return ValueListenableBuilder<int>(
              valueListenable: MotivationalCelebration.pointsNotifier,
              builder: (context, livePoints, _) {
                final points = livePoints > 0
                    ? livePoints
                    : (ptsSnap.data ?? 0);
                final isArabic = context.isArabic;
                final rank = MotivationalCelebration.levelTitle(
                  points,
                  isArabic: isArabic,
                );
                final sub = summary == null || summary.recordedCount == 0
                    ? (isArabic
                          ? '$rank • نقاط التحفيز: $points'
                          : '$rank • Points: $points')
                    : '${context.tr('This week')} · ${context.tr('Prayers completed')}: ${summary.completedCount} • $rank ($points)';
                return AppCard(
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          const SalahTrackingScreen(showStatistics: true),
                    ),
                  ),
                  child: AppSectionHeader(
                    icon: Icons.emoji_events_outlined,
                    title: 'Personal progress',
                    subtitle: sub,
                    trailing: const Icon(Icons.arrow_forward_rounded),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
