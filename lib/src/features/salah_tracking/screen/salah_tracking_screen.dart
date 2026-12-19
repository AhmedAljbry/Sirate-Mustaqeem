import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui show TextDirection;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/design/motivational_celebration.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/notification/notification_service.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../../core/util/bloc/prayer_timing_bloc/timing_bloc.dart';
import '../../../core/util/controller/share_controller.dart';
import '../../../core/util/model/timing.dart';
import '../data/salah_tracking_repository.dart';
import '../data/salah_statistics.dart';

class SalahTrackingScreen extends StatefulWidget {
  const SalahTrackingScreen({super.key, this.showStatistics = false});

  final bool showStatistics;

  @override
  State<SalahTrackingScreen> createState() => _SalahTrackingScreenState();
}

class _SalahTrackingScreenState extends State<SalahTrackingScreen> {
  Database? _database;
  SalahTrackingRepository? _repository;
  Future<String>? _trackingEnabledFuture;
  int _revision = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final database = context.read<DatabaseBloc>().db;
    if (!identical(database, _database)) {
      _database = database;
      _repository = database == null ? null : SalahTrackingRepository(database);
      _trackingEnabledFuture = database == null
          ? null
          : _repository!.getSetting('tracking_enabled', defaultValue: 'true');
    }
  }

  void _refresh() => setState(() => _revision++);

  Future<void> _openSettings() async {
    final repository = _repository;
    if (repository == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SalahTrackingSettingsScreen(repository: repository),
      ),
    );
    if (!mounted) return;
    setState(() {
      _trackingEnabledFuture = repository.getSetting(
        'tracking_enabled',
        defaultValue: 'true',
      );
      _revision++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final repository = _repository;
    if (repository == null || _trackingEnabledFuture == null) {
      return Scaffold(
        appBar: AppBar(title: const LocalizedText('Salah Tracker')),
        body: const _InfoState(message: 'Prayer tracker is preparing.'),
      );
    }

    return FutureBuilder<String>(
      future: _trackingEnabledFuture,
      builder: (context, enabledSnapshot) {
        final enabled = enabledSnapshot.data != 'false';
        return DefaultTabController(
          length: 4,
          initialIndex: widget.showStatistics ? 2 : 0,
          child: Scaffold(
            appBar: AppBar(
              title: const LocalizedText('Salah Tracker'),
              actions: [
                IconButton(
                  tooltip: context.tr('Salah settings'),
                  onPressed: _openSettings,
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
              bottom: enabled
                  ? TabBar(
                      isScrollable: true,
                      tabs: [
                        Tab(text: context.tr('Today')),
                        Tab(text: context.tr('Calendar')),
                        Tab(text: context.tr('Statistics')),
                        Tab(text: context.tr('Motivation')),
                      ],
                    )
                  : null,
            ),
            body: !enabled
                ? _TrackingDisabledState(
                    onEnable: () async {
                      await repository.setSetting('tracking_enabled', 'true');
                      if (!mounted) return;
                      setState(() {
                        _trackingEnabledFuture = repository.getSetting(
                          'tracking_enabled',
                          defaultValue: 'true',
                        );
                        _revision++;
                      });
                    },
                  )
                : BlocBuilder<TimingBloc, TimingState>(
                    builder: (context, timingState) {
                      final timings = timingState is TimingLoaded
                          ? timingState.timing.data.timings
                          : null;
                      return TabBarView(
                        children: [
                          _TodayTab(
                            key: ValueKey('today-$_revision'),
                            repository: repository,
                            timings: timings,
                            onChanged: _refresh,
                          ),
                          _PrayerCalendarTab(
                            key: ValueKey('calendar-$_revision'),
                            repository: repository,
                            timings: timings,
                            onChanged: _refresh,
                          ),
                          _PrayerStatisticsTab(
                            key: ValueKey('stats-$_revision'),
                            repository: repository,
                          ),
                          const _PrayerMotivationTab(),
                        ],
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}

class _TodayTab extends StatelessWidget {
  const _TodayTab({
    required this.repository,
    required this.timings,
    required this.onChanged,
    super.key,
  });

  final SalahTrackingRepository repository;
  final Timings? timings;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return FutureBuilder<Map<SalahPrayer, PrayerRecord>>(
      future: repository.getRecordsForDay(today),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _InfoState(
            message: 'Prayer records could not be loaded.',
            action: TextButton.icon(
              onPressed: onChanged,
              icon: const Icon(Icons.refresh_rounded),
              label: const LocalizedText('Retry'),
            ),
          );
        }
        final records = snapshot.data ?? const <SalahPrayer, PrayerRecord>{};
        final summary = SalahDaySummary.fromRecords(records.values);
        final completed = summary.completedCount;
        final progress = summary.completionRate;

        return ListView(
          padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 24.h),
          children: [
            _DailyProgressCard(summary: summary),
            SizedBox(height: 12.h),
            if (timings != null) ...[
              _NextPrayerCard(timings: timings!),
              SizedBox(height: 12.h),
            ] else ...[
              const _InlineNotice(message: 'Prayer times are not available.'),
              SizedBox(height: 12.h),
            ],
            for (final prayer in SalahPrayer.values)
              _PrayerStatusCard(
                prayer: prayer,
                record: records[prayer],
                prayerTime: prayer.timeFrom(timings),
                onTap: () => _editPrayer(
                  context,
                  repository: repository,
                  prayer: prayer,
                  date: today,
                  record: records[prayer],
                  prayerTime: prayer.timeFrom(timings),
                  onChanged: onChanged,
                ),
              ),
            SizedBox(height: 6.h),
            FutureBuilder<String>(
              future: repository.getSetting(
                'motivation_enabled',
                defaultValue: 'true',
              ),
              builder: (context, motivationSnapshot) {
                if (motivationSnapshot.data == 'false') {
                  return const SizedBox.shrink();
                }
                final key = switch (completed) {
                  0 => 'Prayer motivation start',
                  1 || 2 => 'Prayer motivation small steps',
                  3 || 4 => 'Prayer motivation continue',
                  _ => 'Prayer motivation complete',
                };
                return _InlineNotice(
                  message: key,
                  icon: Icons.favorite_outline,
                );
              },
            ),
            SizedBox(height: 12.h),
            Text(
              context.tr(
                'Only you decide what to record. Unrecorded prayers stay unrecorded.',
              ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (progress == 1) const SizedBox(height: 2),
          ],
        );
      },
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({required this.summary});

  final SalahDaySummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = summary.completionRate ?? 0.0;
    final progressLabel = summary.completionRate == null
        ? '—'
        : '${(progress * 100).round()}%';
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Row(
          children: [
            SizedBox(
              width: 76.w,
              height: 76.w,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 7.w,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: theme.colorScheme.primary,
                  ),
                  Center(
                    child: Text(
                      progressLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LocalizedText(
                    'Today’s prayer progress',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    '${context.tr('Completed')}: ${summary.completedCount} / ${summary.applicableCount}',
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    '${context.tr('On time')}: ${summary.onTimeCount}  •  '
                    '${context.tr('Late')}: ${summary.lateCount}  •  '
                    '${context.tr('Missed')}: ${summary.missedCount}  •  '
                    '${context.tr('Not applicable')}: ${summary.notApplicableCount}  •  '
                    '${context.tr('Not recorded')}: ${summary.notRecordedCount}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextPrayerCard extends StatefulWidget {
  const _NextPrayerCard({required this.timings});

  final Timings timings;

  @override
  State<_NextPrayerCard> createState() => _NextPrayerCardState();
}

class _NextPrayerCardState extends State<_NextPrayerCard> {
  late DateTime _now;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = <(SalahPrayer, DateTime)>[];
    for (final prayer in SalahPrayer.values) {
      final time = prayer.timeFrom(widget.timings);
      final parsed = _parseClock(time);
      if (parsed == null) continue;
      upcoming.add((
        prayer,
        DateTime(_now.year, _now.month, _now.day, parsed.$1, parsed.$2),
      ));
    }
    (SalahPrayer, DateTime)? next;
    for (final item in upcoming) {
      if (item.$2.isAfter(_now)) {
        next = item;
        break;
      }
    }
    next ??= upcoming.isEmpty
        ? null
        : (upcoming.first.$1, upcoming.first.$2.add(const Duration(days: 1)));
    final remaining = next == null ? Duration.zero : next.$2.difference(_now);
    final clock =
        '${remaining.inHours.toString().padLeft(2, '0')}:'
        '${(remaining.inMinutes % 60).toString().padLeft(2, '0')}';
    return Card(
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: ListTile(
        leading: Icon(
          Icons.notifications_active_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: LocalizedText('Next prayer'),
        subtitle: next == null
            ? Text(context.tr('Prayer times are not available.'))
            : Text(
                '${context.tr(next.$1.label)} • ${next.$2.hour.toString().padLeft(2, '0')}:${next.$2.minute.toString().padLeft(2, '0')}',
              ),
        trailing: Text(
          clock,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _PrayerStatusCard extends StatelessWidget {
  const _PrayerStatusCard({
    required this.prayer,
    required this.record,
    required this.prayerTime,
    required this.onTap,
  });

  final SalahPrayer prayer;
  final PrayerRecord? record;
  final String prayerTime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(theme, record?.status);
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.12),
          child: Icon(
            record == null
                ? Icons.radio_button_unchecked_rounded
                : record!.status == PrayerStatus.missed
                ? Icons.close_rounded
                : record!.status == PrayerStatus.notApplicable
                ? Icons.do_not_disturb_on_outlined
                : Icons.check_rounded,
            color: statusColor,
          ),
        ),
        title: LocalizedText(
          prayer.label,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 3.h),
          child: Text(
            '$prayerTime  •  ${context.tr(_statusLabel(record?.status))}',
            style: TextStyle(color: statusColor),
          ),
        ),
        trailing: IconButton.filledTonal(
          tooltip: context.tr(record == null ? 'Record prayer' : 'Edit record'),
          onPressed: onTap,
          icon: Icon(record == null ? Icons.add_rounded : Icons.edit_outlined),
        ),
      ),
    );
  }
}

class _PrayerCalendarTab extends StatefulWidget {
  const _PrayerCalendarTab({
    required this.repository,
    required this.timings,
    required this.onChanged,
    super.key,
  });

  final SalahTrackingRepository repository;
  final Timings? timings;
  final VoidCallback onChanged;

  @override
  State<_PrayerCalendarTab> createState() => _PrayerCalendarTabState();
}

class _PrayerCalendarTabState extends State<_PrayerCalendarTab> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _month = DateTime(today.year, today.month);
  }

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final start = DateTime(_month.year, _month.month);
    final end = DateTime(_month.year, _month.month + 1, 0);
    final today = DateTime.now();
    return FutureBuilder<List<PrayerRecord>>(
      future: widget.repository.getRecordsBetween(start, end),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const _InfoState(
            message: 'Prayer records could not be loaded.',
          );
        }
        final records = snapshot.data ?? const <PrayerRecord>[];
        final byDate = <String, List<PrayerRecord>>{};
        for (final record in records) {
          byDate.putIfAbsent(localDateKey(record.date), () => []).add(record);
        }
        final emptyCells = start.weekday % 7;
        final daysInMonth = end.day;

        return ListView(
          padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 24.h),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => _changeMonth(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    DateFormat.yMMMM(
                      context.isArabic ? 'ar' : 'en',
                    ).format(_month),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed:
                      _month.year == today.year && _month.month == today.month
                      ? null
                      : () => _changeMonth(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
                IconButton(
                  tooltip: context.tr('Today'),
                  onPressed: () => setState(
                    () => _month = DateTime(today.year, today.month),
                  ),
                  icon: const Icon(Icons.today_rounded),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Row(
              children: [
                for (final day in [
                  'Sun short',
                  'Mon short',
                  'Tue short',
                  'Wed short',
                  'Thu short',
                  'Fri short',
                  'Sat short',
                ])
                  Expanded(
                    child: Center(
                      child: LocalizedText(
                        day,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 8.h),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: emptyCells + daysInMonth,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6.h,
                crossAxisSpacing: 6.w,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                if (index < emptyCells) return const SizedBox.shrink();
                final day = index - emptyCells + 1;
                final date = DateTime(_month.year, _month.month, day);
                final dateRecords = byDate[localDateKey(date)] ?? const [];
                final color = _dayColor(context, dateRecords);
                final isToday = localDateKey(date) == localDateKey(today);
                final isFuture = date.isAfter(
                  DateTime(today.year, today.month, today.day),
                );
                return Material(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12.r),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12.r),
                    onTap: isFuture
                        ? null
                        : () => _showPrayerDay(context, date),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isToday
                              ? Theme.of(context).colorScheme.primary
                              : color.withValues(alpha: 0.28),
                          width: isToday ? 1.8 : 0.8,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$day',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          if (dateRecords.isNotEmpty) ...[
                            SizedBox(height: 3.h),
                            Container(
                              width: 6.w,
                              height: 6.w,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 12.w,
              runSpacing: 6.h,
              children: [
                _LegendDot(
                  color: Theme.of(context).colorScheme.primary,
                  label: 'Complete',
                ),
                _LegendDot(
                  color: Colors.amber.shade800,
                  label: 'Partially recorded',
                ),
                _LegendDot(
                  color: Theme.of(context).colorScheme.error,
                  label: 'Missed prayer recorded',
                ),
                _LegendDot(
                  color: Theme.of(context).colorScheme.outline,
                  label: 'No records',
                ),
                _LegendDot(
                  color: Theme.of(context).colorScheme.tertiary,
                  label: 'No applicable prayers',
                ),
              ],
            ),
            SizedBox(height: 16.h),
            _MonthSummary(
              records: records,
              summaryDays:
                  _month.year == today.year && _month.month == today.month
                  ? today.day
                  : daysInMonth,
            ),
          ],
        );
      },
    );
  }

  Future<void> _showPrayerDay(BuildContext context, DateTime date) async {
    final isToday = localDateKey(date) == localDateKey(DateTime.now());
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 18.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${context.tr('Prayer records for')} ${localDateKey(date)}',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 10.h),
              FutureBuilder<Map<SalahPrayer, PrayerRecord>>(
                future: widget.repository.getRecordsForDay(date),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    );
                  }
                  final records =
                      snapshot.data ?? const <SalahPrayer, PrayerRecord>{};
                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.65,
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final prayer in SalahPrayer.values)
                          _PrayerStatusCard(
                            prayer: prayer,
                            record: records[prayer],
                            prayerTime:
                                records[prayer]?.prayerTime ??
                                (isToday
                                    ? prayer.timeFrom(widget.timings)
                                    : '--:--'),
                            onTap: () async {
                              await _editPrayer(
                                context,
                                repository: widget.repository,
                                prayer: prayer,
                                date: date,
                                record: records[prayer],
                                prayerTime:
                                    records[prayer]?.prayerTime ??
                                    (isToday
                                        ? prayer.timeFrom(widget.timings)
                                        : '--:--'),
                                onChanged: widget.onChanged,
                              );
                              if (sheetContext.mounted) {
                                Navigator.of(sheetContext).pop();
                              }
                            },
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrayerStatisticsTab extends StatefulWidget {
  const _PrayerStatisticsTab({required this.repository, super.key});

  final SalahTrackingRepository repository;

  @override
  State<_PrayerStatisticsTab> createState() => _PrayerStatisticsTabState();
}

class _PrayerStatisticsTabState extends State<_PrayerStatisticsTab> {
  String _period = 'week';

  (DateTime, DateTime) _range(DateTime today) {
    switch (_period) {
      case 'month':
        return (DateTime(today.year, today.month), today);
      case 'year':
        return (DateTime(today.year), today);
      default:
        final start = DateTime(
          today.year,
          today.month,
          today.day,
        ).subtract(Duration(days: today.weekday % 7));
        return (start, today);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final (start, end) = _range(today);
    return FutureBuilder<List<PrayerRecord>>(
      future: widget.repository.getRecordsBetween(DateTime(2000), today),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const _InfoState(
            message: 'Prayer records could not be loaded.',
          );
        }
        final allRecords = snapshot.data ?? const <PrayerRecord>[];
        final records = allRecords
            .where((record) {
              final key = localDateKey(record.date);
              return key.compareTo(localDateKey(start)) >= 0 &&
                  key.compareTo(localDateKey(end)) <= 0;
            })
            .toList(growable: false);
        final summary = SalahDaySummary.fromRecords(records);
        final recorded = summary.recordedCount;
        final onTime = summary.onTimeCount;
        final late = summary.lateCount;
        final missed = summary.missedCount;
        final notApplicable = summary.notApplicableCount;
        final completed = summary.completedCount;
        final days = math.max(1, end.difference(start).inDays + 1);
        final unknown = math.max(
          0,
          days * SalahPrayer.values.length - recorded,
        );
        final applicableRecorded = summary.recordedApplicableCount;
        final completionRate = applicableRecorded == 0
            ? 0.0
            : completed / applicableRecorded;
        final fullDays = _fullPrayerDays(allRecords);
        final streaks = SalahStreaks.calculate(
          records: allRecords,
          today: today,
        );
        final currentStreak = streaks.current;
        final longestStreak = streaks.longest;
        final consistencySummary = applicableRecorded == 0
            ? '${context.tr(recorded == 0 ? 'No prayer records in this period.' : 'No applicable prayers in this period.')} • '
                  '${context.tr('Not recorded')}: $unknown'
            : '${(completionRate * 100).round()}% • '
                  '${context.tr('Not recorded')}: $unknown • '
                  '${context.tr('Not applicable')}: $notApplicable';

        return ListView(
          padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 24.h),
          children: [
            Wrap(
              spacing: 8.w,
              children: [
                for (final period in ['week', 'month', 'year'])
                  ChoiceChip(
                    label: LocalizedText(_periodLabel(period)),
                    selected: _period == period,
                    onSelected: (_) => setState(() => _period = period),
                  ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'Prayers completed',
                    value: '$completed',
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _MetricCard(
                    label: 'On time',
                    value: '$onTime',
                    icon: Icons.schedule_rounded,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'Late',
                    value: '$late',
                    icon: Icons.timelapse_rounded,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _MetricCard(
                    label: 'Missed',
                    value: '$missed',
                    icon: Icons.remove_circle_outline_rounded,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: EdgeInsets.all(14.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LocalizedText(
                      'Consistency among recorded prayers',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    LinearProgressIndicator(
                      value: applicableRecorded == 0 ? 0 : completionRate,
                    ),
                    SizedBox(height: 7.h),
                    Text(consistencySummary),
                    SizedBox(height: 4.h),
                    Text(
                      context.tr(
                        'Unknown records are excluded from completion and missed counts.',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              context.tr('By prayer'),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 6.h),
            for (final prayer in SalahPrayer.values)
              _PrayerAnalyticsRow(
                prayer: prayer,
                records: records
                    .where((record) => record.prayer == prayer)
                    .toList(),
              ),
            SizedBox(height: 12.h),
            _GoalProgressCard(
              repository: widget.repository,
              allRecords: allRecords,
              today: today,
            ),
            SizedBox(height: 12.h),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: EdgeInsets.all(14.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LocalizedText(
                      'Personal consistency',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      '${context.tr('Current streak')}: $currentStreak ${context.tr('days')}',
                    ),
                    Text(
                      '${context.tr('Longest streak')}: $longestStreak ${context.tr('days')}',
                    ),
                    SizedBox(height: 4.h),
                    LocalizedText(
                      'Days with no applicable prayers do not add to or break a streak.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 12.h),
            _AchievementBadges(
              records: allRecords,
              fullDays: fullDays,
              currentStreak: currentStreak,
            ),
          ],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: EdgeInsets.all(12.w),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          SizedBox(width: 9.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocalizedText(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  value,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _PrayerAnalyticsRow extends StatelessWidget {
  const _PrayerAnalyticsRow({required this.prayer, required this.records});

  final SalahPrayer prayer;
  final List<PrayerRecord> records;

  @override
  Widget build(BuildContext context) {
    final applicable = records
        .where((r) => r.status != PrayerStatus.notApplicable)
        .toList(growable: false);
    final done = applicable.where(_isPrayerPerformed).length;
    final ratio = applicable.isEmpty ? 0.0 : done / applicable.length;
    final missed = records.where((r) => r.status == PrayerStatus.missed).length;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: LocalizedText(prayer.label)),
              Text(
                records.isEmpty
                    ? context.tr('No prayer records in this period.')
                    : applicable.isEmpty
                    ? context.tr('No applicable prayers in this period.')
                    : '$done / ${applicable.length}  •  ${context.tr('Missed')}: $missed',
              ),
            ],
          ),
          if (applicable.isNotEmpty) ...[
            SizedBox(height: 5.h),
            LinearProgressIndicator(value: ratio),
          ],
        ],
      ),
    );
  }
}

class _GoalProgressCard extends StatelessWidget {
  const _GoalProgressCard({
    required this.repository,
    required this.allRecords,
    required this.today,
  });

  final SalahTrackingRepository repository;
  final List<PrayerRecord> allRecords;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final weekStart = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: today.weekday % 7));
    final thisWeek = allRecords.where((record) {
      return record.date.compareTo(weekStart) >= 0 &&
          record.date.compareTo(today) <= 0;
    });
    final grouped = <String, List<PrayerRecord>>{};
    for (final record in thisWeek) {
      grouped.putIfAbsent(localDateKey(record.date), () => []).add(record);
    }
    return FutureBuilder<PrayerGoal?>(
      future: repository.getActiveGoal(),
      builder: (context, snapshot) {
        final goal = snapshot.data;
        final target = goal?.targetDays ?? 5;
        final achievedDays = grouped.values
            .where(
              (dayRecords) =>
                  isPrayerDayGoalComplete(dayRecords, prayer: goal?.prayer),
            )
            .length;
        final ratio = (achievedDays / target).clamp(0.0, 1.0);
        return Card(
          margin: EdgeInsets.zero,
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: EdgeInsets.all(14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocalizedText(
                  'Weekly personal goal',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 5.h),
                Text(
                  goal?.prayer == null
                      ? '${context.tr('Complete five prayers on a day')}: $achievedDays / $target'
                      : '${context.tr(goal!.prayer!.label)}: $achievedDays / $target ${context.tr('days')}',
                ),
                SizedBox(height: 7.h),
                LinearProgressIndicator(value: ratio),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AchievementBadges extends StatelessWidget {
  const _AchievementBadges({
    required this.records,
    required this.fullDays,
    required this.currentStreak,
  });

  final List<PrayerRecord> records;
  final Set<String> fullDays;
  final int currentStreak;

  @override
  Widget build(BuildContext context) {
    final badges = <(String, IconData, bool)>[
      (
        'First recorded prayer',
        Icons.flag_outlined,
        records.any(_isPrayerPerformed),
      ),
      ('One complete day', Icons.wb_sunny_outlined, fullDays.isNotEmpty),
      (
        'Three days consistent',
        Icons.local_fire_department_outlined,
        currentStreak >= 3,
      ),
      (
        'Seven days consistent',
        Icons.calendar_month_outlined,
        currentStreak >= 7,
      ),
      ('Thirty days consistent', Icons.stars_outlined, currentStreak >= 30),
      (
        'Fajr recorded on time',
        Icons.wb_twilight_rounded,
        records.any(
          (r) =>
              r.prayer == SalahPrayer.fajr && r.status == PrayerStatus.onTime,
        ),
      ),
    ];
    final unlockedCount = badges.where((b) => b.$3).length;
    return AppCard(
      dimensional: true,
      padding: EdgeInsets.all(AppSpacing.x4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(
            icon: Icons.workspace_premium_outlined,
            title: 'Achievements',
            trailing: AppBadgePill(
              label: '$unlockedCount / ${badges.length}',
              foregroundColor: AppColors.primaryColor(context),
              backgroundColor: AppColors.softSurface(context),
            ),
          ),
          SizedBox(height: AppSpacing.x3.h),
          Wrap(
            spacing: AppSpacing.x2.w,
            runSpacing: AppSpacing.x2.h,
            children: [
              for (final badge in badges)
                Container(
                  width: 150.w,
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.x2.w,
                    vertical: AppSpacing.x2.h,
                  ),
                  decoration: BoxDecoration(
                    color: badge.$3
                        ? AppColors.softSurface(context)
                        : AppColors.surface(context),
                    borderRadius: BorderRadius.circular(AppRadius.medium.r),
                    border: Border.all(
                      color: badge.$3
                          ? AppColors.gold(context).withValues(alpha: 0.4)
                          : AppColors.border(context),
                    ),
                  ),
                  child: Row(
                    children: [
                      AppAchievementBadge(
                        icon: badge.$2,
                        unlocked: badge.$3,
                        size: 34.w,
                      ),
                      SizedBox(width: AppSpacing.x2.w),
                      Expanded(
                        child: LocalizedText(
                          badge.$1,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                fontWeight: badge.$3
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: badge.$3
                                    ? AppColors.text(context)
                                    : AppColors.secondaryText(context),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrayerMotivationTab extends StatelessWidget {
  const _PrayerMotivationTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 24.h),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: EdgeInsets.all(18.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LocalizedText(
                  'A verse about prayer',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  'حَٰفِظُواْ عَلَى ٱلصَّلَوَٰتِ وَٱلصَّلَوٰةِ ٱلۡوُسۡطَىٰ وَقُومُواْ لِلَّهِ قَٰنِتِينَ',
                  textDirection: ui.TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Uthman',
                    fontSize: 24,
                    height: 1.9,
                  ),
                ),
                SizedBox(height: 9.h),
                Text(context.tr('Al-Baqarah 2:238'), textAlign: TextAlign.end),
              ],
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: EdgeInsets.all(18.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LocalizedText(
                  'An authentic hadith about prayer',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  'الصَّلَاةُ الْخَمْسُ وَالْجُمُعَةُ إِلَى الْجُمُعَةِ كَفَّارَةٌ لِمَا بَيْنَهُنَّ مَا لَمْ تُغْشَ الْكَبَائِرُ',
                  textDirection: ui.TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Uthman',
                    fontSize: 21,
                    height: 1.9,
                  ),
                ),
                SizedBox(height: 10.h),
                LocalizedText(
                  'The five daily prayers and one Friday prayer to the next are an expiation for what occurs between them, provided major sins are avoided.',
                  style: theme.textTheme.bodyMedium,
                ),
                SizedBox(height: 8.h),
                const LocalizedText('Sahih Muslim 233a • Book of Purification'),
              ],
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          context.tr('The verse and hadith are shown with their sources.'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class SalahTrackingSettingsScreen extends StatefulWidget {
  const SalahTrackingSettingsScreen({required this.repository, super.key});

  final SalahTrackingRepository repository;

  @override
  State<SalahTrackingSettingsScreen> createState() =>
      _SalahTrackingSettingsScreenState();
}

class _SalahTrackingSettingsScreenState
    extends State<SalahTrackingSettingsScreen> {
  Future<_SalahSettingsValues>? _settingsFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _settingsFuture = _readSettings();
  }

  Future<_SalahSettingsValues> _readSettings() async {
    final values = await Future.wait([
      widget.repository.getSetting('tracking_enabled', defaultValue: 'true'),
      widget.repository.getSetting('motivation_enabled', defaultValue: 'true'),
      widget.repository.getActiveGoal(),
    ]);
    return _SalahSettingsValues(
      trackingEnabled: values[0] == 'true',
      motivationEnabled: values[1] == 'true',
      goal: values[2] as PrayerGoal?,
    );
  }

  Future<void> _updateSetting(String key, bool value) async {
    await widget.repository.setSetting(key, value.toString());
    if (mounted) setState(_load);
  }

  Future<void> _editGoal(PrayerGoal? existing) async {
    var target = existing?.targetDays ?? 5;
    var focus = existing?.prayer?.key ?? 'all';
    final result = await showDialog<(int, String)?>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const LocalizedText('Weekly personal goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LocalizedText('Target days this week'),
              DropdownButton<int>(
                value: target,
                isExpanded: true,
                items: [
                  for (var day = 1; day <= 7; day++)
                    DropdownMenuItem(
                      value: day,
                      child: Text('$day ${context.tr('days')}'),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => target = value);
                },
              ),
              SizedBox(height: 10.h),
              const LocalizedText('Focus prayer'),
              DropdownButton<String>(
                value: focus,
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                    value: 'all',
                    child: Text(context.tr('All prayers')),
                  ),
                  for (final prayer in SalahPrayer.values)
                    DropdownMenuItem(
                      value: prayer.key,
                      child: Text(context.tr(prayer.label)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => focus = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const LocalizedText('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop((target, focus)),
              child: const LocalizedText('Save'),
            ),
          ],
        ),
      ),
    );
    if (result == null) return;
    await widget.repository.saveWeeklyGoal(
      targetDays: result.$1,
      prayer: result.$2 == 'all' ? null : SalahPrayer.fromKey(result.$2),
    );
    if (mounted) setState(_load);
  }

  Future<void> _export() async {
    await onShare(await widget.repository.exportJson());
  }

  Future<void> _deleteData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const LocalizedText('Delete prayer history?'),
        content: const LocalizedText(
          'Delete all prayer records, goals, and tracking settings from this device?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const LocalizedText('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const LocalizedText('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.repository.deleteAllTrackingData();
    if (mounted) {
      setState(_load);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: LocalizedText('Prayer tracking data deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Salah settings')),
      body: FutureBuilder<_SalahSettingsValues>(
        future: _settingsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final settings = snapshot.data;
          if (settings == null) {
            return const _InfoState(
              message: 'Prayer records could not be loaded.',
            );
          }
          return ListView(
            padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 24.h),
            children: [
              SwitchListTile.adaptive(
                title: const LocalizedText('Enable prayer tracking'),
                subtitle: const LocalizedText(
                  'Keep your prayer records private on this device.',
                ),
                value: settings.trackingEnabled,
                onChanged: (value) => _updateSetting('tracking_enabled', value),
              ),
              const Divider(height: 1),
              SwitchListTile.adaptive(
                title: const LocalizedText('Motivation messages'),
                subtitle: const LocalizedText(
                  'Show gentle reminders based on your chosen records.',
                ),
                value: settings.motivationEnabled,
                onChanged: (value) =>
                    _updateSetting('motivation_enabled', value),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const LocalizedText('Weekly personal goal'),
                subtitle: Text(
                  settings.goal == null
                      ? '${context.tr('Complete prayer days')}: 5 ${context.tr('days')}'
                      : '${settings.goal!.prayer == null ? context.tr('All prayers') : context.tr(settings.goal!.prayer!.label)} • ${settings.goal!.targetDays} ${context.tr('days')}',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _editGoal(settings.goal),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: const LocalizedText('Prayer time notifications'),
                subtitle: const LocalizedText(
                  'Prayer notifications remain managed by the existing app settings.',
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(16.w, 8.h, 16.w, 10.h),
                child: const LocalizedText(
                  'Prayer data is stored locally. Cloud synchronization is not enabled.',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.ios_share_rounded),
                title: const LocalizedText('Export prayer history'),
                subtitle: const LocalizedText(
                  'Share a JSON backup that you choose where to send.',
                ),
                onTap: _export,
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: LocalizedText(
                  'Delete prayer history',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                onTap: _deleteData,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SalahSettingsValues {
  const _SalahSettingsValues({
    required this.trackingEnabled,
    required this.motivationEnabled,
    required this.goal,
  });

  final bool trackingEnabled;
  final bool motivationEnabled;
  final PrayerGoal? goal;
}

class _MonthSummary extends StatelessWidget {
  const _MonthSummary({required this.records, required this.summaryDays});

  final List<PrayerRecord> records;
  final int summaryDays;

  @override
  Widget build(BuildContext context) {
    final byDay = <String, List<PrayerRecord>>{};
    for (final record in records) {
      byDay.putIfAbsent(localDateKey(record.date), () => []).add(record);
    }
    final summaries = byDay.values.map(SalahDaySummary.fromRecords);
    final complete = summaries.where((day) => day.isComplete).length;
    final partial = summaries.where((day) => day.isPartiallyRecorded).length;
    final missed = summaries.where((day) => day.hasMissedPrayer).length;
    final notApplicable = summaries
        .where((day) => day.isNoApplicableDay)
        .length;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(14.w),
        child: Wrap(
          spacing: 16.w,
          runSpacing: 8.h,
          children: [
            _SummaryCount(label: 'Complete days', value: complete),
            _SummaryCount(label: 'Partially recorded', value: partial),
            _SummaryCount(
              label: 'Days with a missed prayer recorded',
              value: missed,
            ),
            _SummaryCount(label: 'No applicable prayers', value: notApplicable),
            _SummaryCount(
              label: 'No records',
              value: math.max(0, summaryDays - byDay.length),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCount extends StatelessWidget {
  const _SummaryCount({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Text('${context.tr(label)}: $value');
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 9.w,
        height: 9.w,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      SizedBox(width: 5.w),
      LocalizedText(label, style: Theme.of(context).textTheme.labelSmall),
    ],
  );
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({
    required this.message,
    this.icon = Icons.info_outline_rounded,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: Padding(
      padding: EdgeInsets.all(12.w),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          SizedBox(width: 10.w),
          Expanded(child: LocalizedText(message)),
        ],
      ),
    ),
  );
}

class _TrackingDisabledState extends StatelessWidget {
  const _TrackingDisabledState({required this.onEnable});

  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) => _InfoState(
    message: 'Prayer tracking is turned off.',
    action: FilledButton.icon(
      onPressed: onEnable,
      icon: const Icon(Icons.toggle_on_rounded),
      label: const LocalizedText('Enable prayer tracking'),
    ),
  );
}

class _InfoState extends StatelessWidget {
  const _InfoState({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LocalizedText(message, textAlign: TextAlign.center),
          if (action != null) ...[SizedBox(height: 12.h), action!],
        ],
      ),
    ),
  );
}

Future<void> _editPrayer(
  BuildContext context, {
  required SalahTrackingRepository repository,
  required SalahPrayer prayer,
  required DateTime date,
  required PrayerRecord? record,
  required String prayerTime,
  required VoidCallback onChanged,
}) async {
  final choice = await showModalBottomSheet<(bool, PrayerStatus?)>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.all(14.w),
              child: Text(
                '${context.tr(prayer.label)} • $prayerTime',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            for (final option in PrayerStatus.values)
              ListTile(
                leading: Icon(
                  _statusIcon(option),
                  color: _statusColor(Theme.of(context), option),
                ),
                title: LocalizedText(_statusLabel(option)),
                trailing: record?.status == option
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.of(sheetContext).pop((true, option)),
              ),
            if (record != null)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded),
                title: const LocalizedText('Clear record'),
                onTap: () => Navigator.of(sheetContext).pop((true, null)),
              ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted) return;
  if (choice == null) return;
  await repository.setPrayerStatus(
    date: date,
    prayer: prayer,
    status: choice.$2,
    prayerTime: prayerTime,
  );
  if (localDateKey(date) == localDateKey(DateTime.now())) {
    final status = choice.$2;
    await NotificationService().refreshPrayerLateReminder(
      prayerKey: prayer.key,
      prayerTime: prayerTime,
      shouldRemindToday: status == null || status == PrayerStatus.missed,
    );
  }
  onChanged();
  if (context.mounted &&
      (choice.$2 == PrayerStatus.onTime || choice.$2 == PrayerStatus.late)) {
    await MotivationalCelebration.show(
      context,
      titleAr: 'ما شاء الله! تقبل الله صلاتك',
      titleEn: 'MashaAllah! Prayer Recorded',
      messageAr: 'استمر على المحافظة على صلواتك في وقتها!',
      messageEn: 'Keep up your consistency in your daily prayers!',
      points: choice.$2 == PrayerStatus.onTime ? 15 : 10,
      icon: Icons.mosque_rounded,
    );
  }
}

String _statusLabel(PrayerStatus? status) => switch (status) {
  PrayerStatus.onTime => 'Prayed on time',
  PrayerStatus.late => 'Prayed late',
  PrayerStatus.missed => 'Missed',
  PrayerStatus.notApplicable => 'Not applicable',
  null => 'Not recorded',
};

Color _statusColor(ThemeData theme, PrayerStatus? status) => switch (status) {
  PrayerStatus.onTime => theme.colorScheme.primary,
  PrayerStatus.late => Colors.amber.shade800,
  PrayerStatus.missed => theme.colorScheme.error,
  PrayerStatus.notApplicable => theme.colorScheme.outline,
  null => theme.colorScheme.outline,
};

IconData _statusIcon(PrayerStatus status) => switch (status) {
  PrayerStatus.onTime => Icons.check_circle_outline_rounded,
  PrayerStatus.late => Icons.timelapse_rounded,
  PrayerStatus.missed => Icons.cancel_outlined,
  PrayerStatus.notApplicable => Icons.do_not_disturb_on_outlined,
};

bool _isPrayerPerformed(PrayerRecord record) =>
    record.status == PrayerStatus.onTime || record.status == PrayerStatus.late;

Color _dayColor(BuildContext context, List<PrayerRecord> records) {
  final theme = Theme.of(context);
  final summary = SalahDaySummary.fromRecords(records);
  if (summary.recordedCount == 0) return theme.colorScheme.outline;
  if (summary.isComplete) return theme.colorScheme.primary;
  if (summary.hasMissedPrayer) {
    return theme.colorScheme.error;
  }
  if (summary.isNoApplicableDay) return theme.colorScheme.tertiary;
  return Colors.amber.shade800;
}

Set<String> _fullPrayerDays(List<PrayerRecord> records) {
  final byDate = <String, List<PrayerRecord>>{};
  for (final record in records) {
    byDate.putIfAbsent(localDateKey(record.date), () => []).add(record);
  }
  return byDate.entries
      .where((entry) => SalahDaySummary.fromRecords(entry.value).isComplete)
      .map((entry) => entry.key)
      .toSet();
}

String _periodLabel(String period) => switch (period) {
  'month' => 'This month',
  'year' => 'This year',
  _ => 'This week',
};

(int, int)? _parseClock(String raw) {
  final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(raw.trim());
  if (match == null) return null;
  final hour = int.tryParse(match.group(1)!);
  final minute = int.tryParse(match.group(2)!);
  if (hour == null || minute == null || hour > 23 || minute > 59) return null;
  return (hour, minute);
}
