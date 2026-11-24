import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../routes/routes.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../quran/cubit/quran_wird_cubit.dart';
import '../../quran/screen/quran_wird_screen.dart';
import '../../salah_tracking/data/salah_tracking_repository.dart';
import '../../salah_tracking/data/salah_statistics.dart';
import '../../azkar/data/azkar_tracking_repository.dart';

class WorshipProgressCard extends StatefulWidget {
  const WorshipProgressCard({super.key});

  @override
  State<WorshipProgressCard> createState() => _WorshipProgressCardState();
}

class _WorshipProgressCardState extends State<WorshipProgressCard> {
  Database? _database;
  String? _recordsDate;
  Future<Map<SalahPrayer, PrayerRecord>>? _todayRecords;
  Future<_TasbihProgress?>? _tasbihProgress;
  Future<int>? _todayAzkarCount;

  @override
  Widget build(BuildContext context) {
    final database = context.watch<DatabaseBloc>().db;
    final date = _localDateKey(DateTime.now());
    if (!identical(database, _database) || date != _recordsDate) {
      _database = database;
      _recordsDate = date;
      _todayRecords = database == null
          ? null
          : SalahTrackingRepository(database).getRecordsForDay(DateTime.now());
      _tasbihProgress = _loadTasbihProgress(database);
      _todayAzkarCount = database == null
          ? null
          : AzkarTrackingRepository(database).getCompletedCount();
    }

    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.volunteer_activism_outlined,
                  color: theme.colorScheme.primary,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: LocalizedText(
                    'Worship today',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Icon(
                  Icons.lock_outline_rounded,
                  size: 17.sp,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: 4.w),
                LocalizedText(
                  'On this device',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            SizedBox(height: 2.h),
            BlocBuilder<QuranWirdCubit, QuranWirdState>(
              builder: (context, state) => _WorshipRow(
                icon: Icons.menu_book_rounded,
                title: 'Daily Quran Wird',
                subtitle: _wirdSummary(context, state),
                progress: state.isActive ? state.progress : null,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const QuranWirdScreen(),
                  ),
                ),
              ),
            ),
            Divider(height: 1.h),
            FutureBuilder<Map<SalahPrayer, PrayerRecord>>(
              future: _todayRecords,
              builder: (context, snapshot) {
                final records = snapshot.data;
                final summary = records == null
                    ? null
                    : SalahDaySummary.fromRecords(records.values);
                final pending = records == null
                    ? null
                    : summary!.notRecordedCount;
                final subtitle = snapshot.hasError
                    ? context.tr('Prayer records could not be loaded.')
                    : summary == null
                    ? context.tr('Prayer tracker is preparing.')
                    : '${context.tr('Completed')}: ${summary.completedCount} / ${summary.applicableCount}  •  '
                          '${context.tr('Not recorded')}: $pending  •  '
                          '${context.tr('Not applicable')}: ${summary.notApplicableCount}';

                return _WorshipRow(
                  icon: Icons.mosque_outlined,
                  title: 'Salah Tracker',
                  subtitle: subtitle,
                  progress: summary?.completionRate,
                  onTap: () async {
                    await Navigator.of(
                      context,
                    ).pushNamed(RouteGenerator.salahTracking);
                    if (!mounted) return;
                    final currentDatabase = _database;
                    _recordsDate = _localDateKey(DateTime.now());
                    _todayRecords = currentDatabase == null
                        ? null
                        : SalahTrackingRepository(
                            currentDatabase,
                          ).getRecordsForDay(DateTime.now());
                    setState(() {});
                  },
                );
              },
            ),
            FutureBuilder<_TasbihProgress?>(
              future: _tasbihProgress,
              builder: (context, snapshot) {
                final saved = snapshot.data;
                if (snapshot.connectionState == ConnectionState.waiting ||
                    (saved == null && !snapshot.hasError)) {
                  return const SizedBox.shrink();
                }
                final subtitle = snapshot.hasError
                    ? context.tr('Tasbih progress could not be loaded.')
                    : '${saved!.name} • ${context.tr('Saved counter')}: '
                          '${saved.count} / ${saved.target}';
                return Column(
                  children: [
                    Divider(height: 1.h),
                    _WorshipRow(
                      icon: Icons.touch_app_rounded,
                      title: 'Saved Tasbih counter',
                      subtitle: subtitle,
                      progress: saved == null || saved.target <= 0
                          ? null
                          : saved.count / saved.target,
                      onTap: () async {
                        await Navigator.of(
                          context,
                        ).pushNamed(RouteGenerator.tasbih);
                        if (!mounted) return;
                        setState(() {
                          _tasbihProgress = _loadTasbihProgress(_database);
                        });
                      },
                    ),
                  ],
                );
              },
            ),
            FutureBuilder<int>(
              future: _todayAzkarCount,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting ||
                    snapshot.data == null && !snapshot.hasError) {
                  return const SizedBox.shrink();
                }
                final subtitle = snapshot.hasError
                    ? context.tr('Azkar progress could not be loaded.')
                    : '${context.tr('Completed')}: ${snapshot.data}';
                return Column(
                  children: [
                    Divider(height: 1.h),
                    _WorshipRow(
                      icon: Icons.spa_outlined,
                      title: 'Azkars completed today',
                      subtitle: subtitle,
                      progress: null,
                      onTap: () async {
                        await Navigator.of(
                          context,
                        ).pushNamed(RouteGenerator.azkar);
                        if (!mounted) return;
                        setState(() {
                          final database = _database;
                          _todayAzkarCount = database == null
                              ? null
                              : AzkarTrackingRepository(
                                  database,
                                ).getCompletedCount();
                        });
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<_TasbihProgress?> _loadTasbihProgress(Database? database) async {
    if (database == null) return null;
    final rows = await database.query(
      'tasbih',
      columns: ['id', 'name', 'counter'],
      orderBy: 'favorite DESC, id ASC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final tasbih = rows.first;
    final id = tasbih['id'] as int;
    final target = tasbih['counter'] as int;
    final savedRows = await database.query(
      'tasbih_progress',
      columns: ['current_count'],
      where: 'tasbih_id = ?',
      whereArgs: [id],
      limit: 1,
    );
    final count = savedRows.isEmpty
        ? 0
        : (savedRows.first['current_count'] as int).clamp(0, target).toInt();
    return _TasbihProgress(tasbih['name'].toString(), count, target);
  }

  String _wirdSummary(BuildContext context, QuranWirdState state) {
    if (!state.isActive) return context.tr('Set up a daily reading plan');
    if (state.isComplete) {
      return context.tr('Your Quran completion plan is complete.');
    }
    final pageRange = context.isArabic
        ? 'صفحات ${state.todayStartPage}–${state.todayEndPage}'
        : 'Pages ${state.todayStartPage}–${state.todayEndPage}';
    if (state.isTodayComplete) {
      return '${context.tr('Today’s portion is complete')} • $pageRange';
    }
    return '$pageRange • ${state.todayPageCount} ${context.tr('Pages')}';
  }
}

class _TasbihProgress {
  const _TasbihProgress(this.name, this.count, this.target);

  final String name;
  final int count;
  final int target;
}

class _WorshipRow extends StatelessWidget {
  const _WorshipRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final double? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 9.h),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 22.sp),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LocalizedText(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (progress != null) ...[
                    SizedBox(height: 6.h),
                    LinearProgressIndicator(
                      value: progress!.clamp(0.0, 1.0).toDouble(),
                      color: theme.colorScheme.primary,
                      backgroundColor:
                          theme.dividerTheme.color ??
                          theme.colorScheme.surfaceContainerHighest,
                      semanticsLabel: context.tr(title),
                      semanticsValue: '${(progress! * 100).round()}%',
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 7.w),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

String _localDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
