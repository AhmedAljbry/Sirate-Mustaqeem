import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../routes/routes.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/design/motivational_celebration.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../azkar/data/azkar_tracking_repository.dart';
import '../../bottom_tab/bloc/tab/tab_bloc.dart';
import '../../fasting/data/fasting_repository.dart';
import '../../quran/cubit/quran_wird_cubit.dart';
import '../../quran/screen/quran_wird_screen.dart';
import '../../salah_tracking/data/salah_statistics.dart';
import '../../salah_tracking/data/salah_tracking_repository.dart';
import '../../tasbih/data/tasbih_session_repository.dart';

class _DunyaTask {
  const _DunyaTask({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.icon,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final IconData icon;
}

const List<_DunyaTask> _defaultDunyaTasks = [
  _DunyaTask(
    id: 'work_study',
    titleAr: 'إنجاز عملي أو دراستي بإتقان',
    titleEn: 'Complete work or study with excellence',
    icon: Icons.work_outline_rounded,
  ),
  _DunyaTask(
    id: 'skill_learn',
    titleAr: 'تطوير مهارة أو علم نافع (30 د)',
    titleEn: 'Learn a useful skill or knowledge (30m)',
    icon: Icons.school_outlined,
  ),
  _DunyaTask(
    id: 'family_kindness',
    titleAr: 'بر الوالدين أو صلة رحم أو نفع الناس',
    titleEn: 'Honor parents, family, or help someone',
    icon: Icons.volunteer_activism_outlined,
  ),
  _DunyaTask(
    id: 'health_order',
    titleAr: 'العناية بالصحة والرياضة والنظام',
    titleEn: 'Care for health, fitness, and order',
    icon: Icons.favorite_border_rounded,
  ),
];

/// Unified Daily Plan card linking Akhirah worship tasks and Dunya
/// productivity goals with live motivational points and celebrations.
class DunyaAkhirahPlanCard extends StatefulWidget {
  const DunyaAkhirahPlanCard({super.key});

  @override
  State<DunyaAkhirahPlanCard> createState() => _DunyaAkhirahPlanCardState();
}

class _DunyaAkhirahPlanCardState extends State<DunyaAkhirahPlanCard> {
  Database? _database;
  String? _loadedDate;
  bool _wasVisible = false;
  int _salahCompleted = 0;
  int _azkarCompleted = 0;
  int _tasbihReps = 0;
  int _quranPagesToday = 0;
  bool _fastingToday = false;
  Set<String> _dunyaDoneIds = {};
  bool _celebratedFullPlan = false;

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    WorshipAutoTracker.revision.addListener(_onAutoActivityChanged);
    unawaited(MotivationalCelebration.getRewardPoints());
    unawaited(_loadDunyaState());
  }

  @override
  void dispose() {
    WorshipAutoTracker.revision.removeListener(_onAutoActivityChanged);
    super.dispose();
  }

  void _onAutoActivityChanged() {
    final db = _database;
    if (db != null) {
      unawaited(_loadWorshipStats(db));
    }
  }

  Future<void> _loadDunyaState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _todayKey();
      final done = prefs.getStringList('dunya_plan_v1_$key') ?? const [];
      final fullCelebrated =
          prefs.getBool('dunya_akhirah_full_celebrated_$key') ?? false;
      if (!mounted) return;
      setState(() {
        _dunyaDoneIds = done.toSet();
        _celebratedFullPlan = fullCelebrated;
      });
    } catch (_) {}
  }

  Future<void> _loadWorshipStats(Database database) async {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    try {
      final salahRows = await SalahTrackingRepository(
        database,
      ).getRecordsBetween(todayStart, today);
      final salahSummary = SalahDaySummary.fromRecords(salahRows);
      final azkarCount = await AzkarTrackingRepository(
        database,
      ).getCompletedCount(date: today);
      final tasbihHistory = await TasbihSessionRepository(
        database,
      ).loadHistory();
      final fastingRecords = await FastingRepository(
        database,
      ).getRecordsBetween(todayStart, todayStart);
      final quranPages = await WorshipAutoTracker.getTodayQuranPagesCount();
      if (!mounted) return;
      setState(() {
        _salahCompleted = salahSummary.completedCount;
        _azkarCompleted = azkarCount;
        _tasbihReps = tasbihHistory.today.repetitions;
        _fastingToday = fastingRecords.isNotEmpty;
        _quranPagesToday = quranPages;
      });
    } catch (_) {}
  }

  Future<void> _toggleDunyaTask(_DunyaTask task, bool allAkhirahDone) async {
    final nowDone = !_dunyaDoneIds.contains(task.id);
    final updated = Set<String>.from(_dunyaDoneIds);
    if (nowDone) {
      updated.add(task.id);
    } else {
      updated.remove(task.id);
    }
    setState(() => _dunyaDoneIds = updated);

    final key = _todayKey();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('dunya_plan_v1_$key', updated.toList());
    } catch (_) {}

    if (!nowDone || !mounted) return;

    final allDunyaDone = _defaultDunyaTasks.every((t) => updated.contains(t.id));
    if (allDunyaDone && allAkhirahDone && !_celebratedFullPlan) {
      _celebratedFullPlan = true;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('dunya_akhirah_full_celebrated_$key', true);
      } catch (_) {}
      if (!mounted) return;
      await MotivationalCelebration.show(
        context,
        titleAr: 'بارك الله لك في دنياك وآخرتك!',
        titleEn: 'Success in Dunya & Akhirah!',
        messageAr:
            'ما شاء الله! أتممت خطة العبادات وإنجازات الدنيا لهذا اليوم بالكامل.',
        messageEn:
            'MashaAllah! You completed your entire Akhirah & Dunya plan today.',
        points: 30,
        icon: Icons.workspace_premium_rounded,
      );
      return;
    }

    await MotivationalCelebration.show(
      context,
      titleAr: 'إنجاز دنيوي مبارك!',
      titleEn: 'Blessed Dunya Achievement!',
      messageAr:
          'المؤمن القوي خير وأحب إلى الله! احتسب نيتك وواصل التقدم.',
      messageEn:
          'Renew your intention and keep excelling in your daily goals!',
      points: 10,
      icon: task.icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final database = context.watch<DatabaseBloc>().db;
    final visible =
        context.watch<TabBloc>().state.index == 2 &&
        (ModalRoute.isCurrentOf(context) ?? true);
    final dateKey = _todayKey();
    if (!identical(_database, database) ||
        _loadedDate != dateKey ||
        (visible && !_wasVisible)) {
      _database = database;
      _loadedDate = dateKey;
      if (database != null) {
        unawaited(_loadWorshipStats(database));
      }
    }
    _wasVisible = visible;

    final wirdState = context.watch<QuranWirdCubit>().state;
    final isArabic = context.isArabic;
    final theme = Theme.of(context);
    final primary = AppColors.primaryColor(context);

    final salahDone = _salahCompleted >= 5;
    final wirdDone = wirdState.todayWirdsCount > 0 || _quranPagesToday > 0;
    final azkarDone = _azkarCompleted > 0;
    final tasbihDone = _tasbihReps > 0;
    final akhirahDoneCount =
        (salahDone ? 1 : 0) +
        (wirdDone ? 1 : 0) +
        (azkarDone ? 1 : 0) +
        (tasbihDone ? 1 : 0);
    final allAkhirahDone = akhirahDoneCount == 4;
    final dunyaDoneCount = _defaultDunyaTasks
        .where((t) => _dunyaDoneIds.contains(t.id))
        .length;
    final totalTasks = 4 + _defaultDunyaTasks.length;
    final totalDone = akhirahDoneCount + dunyaDoneCount;
    final progress = totalTasks == 0 ? 0.0 : totalDone / totalTasks;

    return AppCard(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValueListenableBuilder<int>(
            valueListenable: MotivationalCelebration.pointsNotifier,
            builder: (context, points, _) {
              final rank = MotivationalCelebration.levelTitle(
                points,
                isArabic: isArabic,
              );
              return Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      primary,
                      primary.withValues(alpha: 0.82),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: Colors.amber,
                        size: 26,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic
                                ? 'خطة النجاح في الدنيا والآخرة'
                                : 'Dunya & Akhirah Success Plan',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            isArabic
                                ? 'الرتبة: $rank • $points نقطة'
                                : 'Rank: $rank • $points pts',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Text(
                isArabic ? 'إنجاز اليوم الشامل' : 'Today\'s overall progress',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '$totalDone / $totalTasks (${(progress * 100).round()}%)',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8.h,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              color: primary,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            isArabic
                ? 'أولاً: رصيد الآخرة (يُضاف تلقائياً من نشاطك)'
                : '1. Akhirah Plan (Auto-tracked)',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: primary,
            ),
          ),
          SizedBox(height: 8.h),
          _PlanRow(
            icon: Icons.mosque_outlined,
            title: isArabic
                ? 'الصلوات الخمس ($_salahCompleted / 5)'
                : 'Five Daily Prayers ($_salahCompleted / 5)',
            done: salahDone,
            onTap: () => Navigator.of(context).pushNamed(
              RouteGenerator.salahTracking,
            ),
          ),
          _PlanRow(
            icon: Icons.menu_book_rounded,
            title: isArabic
                ? (wirdState.todayWirdsCount > 0
                      ? 'الورد القرآني (أتممت ${wirdState.todayWirdsCount})'
                      : (_quranPagesToday > 0
                            ? 'قراءة القرآن (قرأت $_quranPagesToday صفحة اليوم)'
                            : 'الورد القرآني وقراءة المصحف'))
                : (wirdState.todayWirdsCount > 0
                      ? 'Daily Quran Wird (${wirdState.todayWirdsCount} done)'
                      : (_quranPagesToday > 0
                            ? 'Quran Reading ($_quranPagesToday pages today)'
                            : 'Daily Quran Wird & Reading')),
            done: wirdDone,
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => const QuranWirdScreen(),
              ),
            ),
          ),
          _PlanRow(
            icon: Icons.spa_outlined,
            title: isArabic
                ? (_azkarCompleted > 0
                      ? 'أذكار اليوم (أتممت $_azkarCompleted)'
                      : 'أذكار الصباح والمساء')
                : (_azkarCompleted > 0
                      ? 'Daily Azkar ($_azkarCompleted done)'
                      : 'Morning & Evening Azkar'),
            done: azkarDone,
            onTap: () => Navigator.of(context).pushNamed(RouteGenerator.azkar),
          ),
          _PlanRow(
            icon: Icons.touch_app_outlined,
            title: isArabic
                ? (_tasbihReps > 0
                      ? 'التسبيح اليومي ($_tasbihReps تسبيحة)'
                      : 'التسبيح اليومي')
                : (_tasbihReps > 0
                      ? 'Daily Tasbih ($_tasbihReps today)'
                      : 'Daily Tasbih'),
            done: tasbihDone,
            onTap: () => Navigator.of(context).pushNamed(RouteGenerator.tasbih),
          ),
          if (_fastingToday)
            _PlanRow(
              icon: Icons.nightlight_round,
              title: isArabic
                  ? 'صيام اليوم مسجل بنجاح'
                  : 'Today\'s fasting recorded',
              done: true,
              onTap: () => Navigator.of(
                context,
              ).pushNamed(RouteGenerator.fastingTracker),
            ),
          SizedBox(height: 14.h),
          Text(
            isArabic
                ? 'ثانياً: نجاح الدنيا (بنية صالحة)'
                : '2. Dunya Plan (With Good Intention)',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: primary,
            ),
          ),
          SizedBox(height: 8.h),
          ..._defaultDunyaTasks.map((task) {
            final done = _dunyaDoneIds.contains(task.id);
            return _PlanRow(
              icon: task.icon,
              title: isArabic ? task.titleAr : task.titleEn,
              done: done,
              isCheckable: true,
              onTap: () => _toggleDunyaTask(task, allAkhirahDone),
            );
          }),
        ],
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.icon,
    required this.title,
    required this.done,
    required this.onTap,
    this.isCheckable = false,
  });

  final IconData icon;
  final String title;
  final bool done;
  final VoidCallback onTap;
  final bool isCheckable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final successColor = AppSemanticColors.of(context).success;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: done
                ? successColor.withValues(alpha: 0.1)
                : theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: done
                  ? successColor.withValues(alpha: 0.45)
                  : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              Icon(
                done ? Icons.check_circle_rounded : icon,
                color: done ? successColor : theme.colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    decoration: done && isCheckable
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
              Icon(
                isCheckable
                    ? (done
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded)
                    : Icons.arrow_forward_ios_rounded,
                size: isCheckable ? 20 : 14,
                color: done
                    ? successColor
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
