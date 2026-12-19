import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../routes/routes.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/design/motivational_celebration.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/notification/notification_service.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../../core/util/bloc/prayer_timing_bloc/timing_bloc.dart';
import '../../../core/util/model/timing.dart';
import '../../bottom_tab/bloc/tab/tab_bloc.dart';
import '../../salah_tracking/data/salah_tracking_repository.dart';

/// Top-of-Home alert banner prompting the user to record any prayer whose
/// time has passed today and is not yet logged in their Salah plan.
class UnloggedPrayerBanner extends StatefulWidget {
  const UnloggedPrayerBanner({super.key});

  @override
  State<UnloggedPrayerBanner> createState() => _UnloggedPrayerBannerState();
}

class _UnloggedPrayerBannerState extends State<UnloggedPrayerBanner> {
  Database? _database;
  String? _dateKey;
  Future<Map<SalahPrayer, PrayerRecord>>? _recordsFuture;
  bool _wasVisible = false;
  bool _saving = false;

  void _reload(Database? database) {
    _database = database;
    _dateKey = localDateKey(DateTime.now());
    _recordsFuture = database == null
        ? null
        : SalahTrackingRepository(database).getRecordsForDay(DateTime.now());
  }

  List<({SalahPrayer prayer, String time})> _pendingPassedPrayers(
    Timings? timings,
    Map<SalahPrayer, PrayerRecord> records,
  ) {
    if (timings == null) return const [];
    final now = DateTime.now();
    final pending = <({SalahPrayer prayer, String time})>[];
    for (final prayer in SalahPrayer.values) {
      if (records.containsKey(prayer)) continue;
      final clock = prayer.timeFrom(timings);
      final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(clock);
      if (match == null) continue;
      final hour = int.tryParse(match.group(1)!);
      final minute = int.tryParse(match.group(2)!);
      if (hour == null || minute == null) continue;
      final prayerDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (now.isAfter(prayerDateTime)) {
        pending.add((prayer: prayer, time: clock));
      }
    }
    return pending;
  }

  Future<void> _markPrayerOnTime(SalahPrayer prayer, String time) async {
    final db = _database;
    if (db == null || _saving) return;
    setState(() => _saving = true);
    try {
      await SalahTrackingRepository(db).setPrayerStatus(
        date: DateTime.now(),
        prayer: prayer,
        status: PrayerStatus.onTime,
        prayerTime: time,
      );
      unawaited(
        NotificationService().refreshPrayerLateReminder(
          prayerKey: prayer.key,
          prayerTime: time,
          shouldRemindToday: false,
        ),
      );
      if (!mounted) return;
      _reload(db);
      setState(() {});
      await MotivationalCelebration.show(
        context,
        titleAr: 'ما شاء الله! تقبل الله صلاتك',
        titleEn: 'MashaAllah! Prayer Logged',
        messageAr:
            'تم تسجيل صلاة ${context.tr(prayer.label)} في خطتك اليومية. ثبّتك الله!',
        messageEn:
            '${context.tr(prayer.label)} recorded in your Salah plan. Keep going!',
        points: 15,
        icon: Icons.mosque_rounded,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final database = context.watch<DatabaseBloc>().db;
    final timingState = context.watch<TimingBloc>().state;
    final visible =
        context.watch<TabBloc>().state.index == 0 &&
        (ModalRoute.isCurrentOf(context) ?? true);
    final today = localDateKey(DateTime.now());
    if (!identical(database, _database) ||
        today != _dateKey ||
        (visible && !_wasVisible)) {
      _reload(database);
    }
    _wasVisible = visible;

    final timings = timingState is TimingLoaded
        ? timingState.timing.data.timings
        : null;
    if (database == null || timings == null || _recordsFuture == null) {
      return const SizedBox.shrink();
    }

    return FutureBuilder<Map<SalahPrayer, PrayerRecord>>(
      future: _recordsFuture,
      builder: (context, snapshot) {
        final records = snapshot.data;
        if (records == null) return const SizedBox.shrink();
        final pending = _pendingPassedPrayers(timings, records);
        if (pending.isEmpty) return const SizedBox.shrink();

        final nextPending = pending.last;
        final isArabic = context.isArabic;
        final prayerName = context.tr(nextPending.prayer.label);
        final gold = AppColors.gold(context);
        final primary = AppColors.primaryColor(context);

        return AppEntrance(
          child: Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadius.card.r),
              border: Border.all(
                color: gold.withValues(alpha: 0.65),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36.w,
                      height: 36.w,
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_active_rounded,
                        color: primary,
                        size: 20.w,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic
                                ? 'لم تُسجّل صلاة $prayerName بعد'
                                : '$prayerName is not recorded yet',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: primary,
                                ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            isArabic
                                ? 'سجّل صلاتك لمتابعة خطتك والحصول على نقاط التحفيز (${pending.length} بانتظار التسجيل)'
                                : 'Log your prayer for your plan and earn reward points (${pending.length} pending)',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.secondaryText(context),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _saving
                            ? null
                            : () => _markPrayerOnTime(
                                nextPending.prayer,
                                nextPending.time,
                              ),
                        icon: const Icon(Icons.check_circle_rounded, size: 18),
                        label: Text(
                          isArabic ? 'تمت الصلاة ($prayerName)' : 'Prayed ($prayerName)',
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    OutlinedButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(RouteGenerator.salahTracking),
                      child: Text(isArabic ? 'السجل' : 'Tracker'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
