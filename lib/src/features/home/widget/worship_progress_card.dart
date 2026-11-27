import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../routes/routes.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/database/database_service.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../../core/util/model/tasbih.dart';
import '../../azkar/data/azkar_tracking_repository.dart';
import '../../bottom_tab/bloc/tab/tab_bloc.dart';
import '../../quran/cubit/quran_wird_cubit.dart';
import '../../quran/screen/quran_wird_screen.dart';
import '../../salah_tracking/data/salah_statistics.dart';
import '../../salah_tracking/data/salah_tracking_repository.dart';
import '../../tasbih/screen/selected_tasbih_screen.dart';

class WorshipProgressCard extends StatefulWidget {
  const WorshipProgressCard({super.key, this.compact = false});

  final bool compact;

  @override
  State<WorshipProgressCard> createState() => _WorshipProgressCardState();
}

class _WorshipProgressCardState extends State<WorshipProgressCard> {
  Database? _database;
  String? _recordsDate;
  Future<Map<SalahPrayer, PrayerRecord>>? _todayRecords;
  Future<_TasbihProgress?>? _tasbihProgress;
  Future<int>? _todayAzkarCount;
  bool _wasVisible = false;

  @override
  Widget build(BuildContext context) {
    final database = context.watch<DatabaseBloc>().db;
    final activeTab = context.watch<TabBloc>().state.index;
    final visible =
        activeTab == (widget.compact ? 0 : 2) &&
        (ModalRoute.isCurrentOf(context) ?? true);
    final date = _localDateKey(DateTime.now());
    if (!identical(database, _database) ||
        date != _recordsDate ||
        (visible && !_wasVisible)) {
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
    _wasVisible = visible;

    return AppEntrance(
      child: AppCard(
        dimensional: true,
        padding: EdgeInsets.all(AppSpacing.x4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSectionHeader(
              icon: Icons.auto_awesome_rounded,
              title: 'Worship today',
              trailing: widget.compact
                  ? TextButton(
                      onPressed: () =>
                          context.read<TabBloc>().add(const SetTab(2)),
                      child: const LocalizedText('Details'),
                    )
                  : AppBadgePill(
                      icon: Icons.lock_outline_rounded,
                      label: 'On this device',
                      localize: true,
                      foregroundColor: AppColors.secondaryText(context),
                      backgroundColor: AppColors.softSurface(context),
                    ),
            ),
            SizedBox(height: AppSpacing.x3.h),
            BlocBuilder<QuranWirdCubit, QuranWirdState>(
              builder: (context, state) => _WorshipRow(
                icon: Icons.menu_book_rounded,
                title:
                    widget.compact && state.isActive && !state.isTodayComplete
                    ? 'Continue today’s Wird'
                    : 'Daily Quran Wird',
                subtitle: _wirdSummary(context, state),
                progress: state.isActive ? state.progress : null,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const QuranWirdScreen(),
                  ),
                ),
              ),
            ),
            Divider(height: 12.h),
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
                    : '${context.tr('Completed')}: \u2066${summary.completedCount} / ${summary.applicableCount}\u2069  •  '
                          '${context.tr('Not recorded')}: $pending';

                return _WorshipRow(
                  icon: Icons.mosque_outlined,
                  title: 'Salah Tracker',
                  subtitle: subtitle,
                  progress: summary?.completionRate,
                  trailingRingValue: widget.compact
                      ? null
                      : summary?.completionRate,
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(RouteGenerator.salahTracking),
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
                    Divider(height: 12.h),
                    if (!widget.compact || saved == null)
                      _WorshipRow(
                        icon: Icons.touch_app_rounded,
                        title: 'Saved Tasbih counter',
                        subtitle: subtitle,
                        progress: saved == null || saved.target <= 0
                            ? null
                            : saved.count / saved.target,
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed(RouteGenerator.tasbih),
                      ),
                    if (widget.compact && saved != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.x2,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppSectionHeader(
                              title: 'Daily Tasbih',
                              icon: Icons.touch_app_outlined,
                              trailing: AnimatedIconButton(
                                icon: Icons.add_rounded,
                                tooltip: context.tr('Open counter'),
                                backgroundColor: AppColors.softSurface(context),
                                onPressed: _database == null
                                    ? null
                                    : () => SelectedTasbihScreen.open(
                                        context,
                                        saved.tasbih,
                                        quick: true,
                                      ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.x2),
                            Text(
                              saved.tasbih.name,
                              textAlign: TextAlign.start,
                              style: AppTypography.quranStyle(
                                context,
                                fontSize: 19,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.x1),
                            AppAnimatedCounter(
                              value: saved.count,
                              suffix: ' / ${saved.target}',
                            ),
                            if (saved.target > 0) ...[
                              const SizedBox(height: AppSpacing.x2),
                              AppProgressBar(
                                progress: saved.count / saved.target,
                              ),
                            ],
                          ],
                        ),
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
                    Divider(height: 12.h),
                    _WorshipRow(
                      icon: Icons.spa_outlined,
                      title: 'Azkars completed today',
                      subtitle: subtitle,
                      progress: null,
                      onTap: () =>
                          Navigator.of(context).pushNamed(RouteGenerator.azkar),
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
      columns: ['id', 'name', 'counter', 'favorite'],
      orderBy: 'favorite DESC, id ASC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final tasbihs = Tasbihs()..initializeData(rows);
    final tasbih = tasbihs.tasbihs.first;
    final savedCount = await DatabaseService().getTasbihProgress(
      database,
      tasbih.id,
    );
    final count = savedCount.clamp(0, tasbih.counter).toInt();
    return _TasbihProgress(tasbih, count);
  }

  String _wirdSummary(BuildContext context, QuranWirdState state) {
    if (!state.isActive) return context.tr('Set up a daily reading plan');
    if (state.isComplete) {
      return context.tr('Your Quran completion plan is complete.');
    }
    final pageRange = context.isArabic
        ? 'صفحات \u2066${state.todayStartPage}–${state.todayEndPage}\u2069'
        : 'Pages ${state.todayStartPage}–${state.todayEndPage}';
    if (state.isTodayComplete) {
      return '${context.tr('Today’s portion is complete')} • $pageRange';
    }
    return '$pageRange • ${state.todayPageCount} ${context.tr('Pages')}';
  }
}

class _TasbihProgress {
  const _TasbihProgress(this.tasbih, this.count);

  final Tasbih tasbih;
  final int count;
  String get name => tasbih.name;
  int get target => tasbih.counter;
}

class _WorshipRow extends StatelessWidget {
  const _WorshipRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.onTap,
    this.trailingRingValue,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final double? progress;
  final VoidCallback onTap;
  final double? trailingRingValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AppColors.primaryColor(context);

    return AppPressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.medium.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 2.w),
        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: AppColors.softSurface(context),
                borderRadius: BorderRadius.circular(AppRadius.small.r),
              ),
              child: Icon(icon, color: primary, size: 19.sp),
            ),
            SizedBox(width: AppSpacing.x3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LocalizedText(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.secondaryText(context),
                    ),
                  ),
                  if (progress != null) ...[
                    SizedBox(height: 7.h),
                    AppProgressBar(
                      progress: progress!,
                      height: 5.h,
                      semanticsLabel: context.tr(title),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: AppSpacing.x2.w),
            if (trailingRingValue != null) ...[
              AppProgressRing(
                progress: trailingRingValue!,
                size: 36.w,
                strokeWidth: 3.5,
                semanticsLabel: context.tr(title),
                child: Text(
                  '${(trailingRingValue!.clamp(0.0, 1.0) * 100).round()}%',
                  style: AppTypography.tabular(
                    theme.textTheme.labelSmall?.copyWith(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 4.w),
            ],
            Icon(
              Icons.chevron_right_rounded,
              size: 20.sp,
              color: AppColors.secondaryText(context),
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
