import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../routes/routes.dart';
import '../../../core/database/database_service.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/design/motivational_celebration.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../../core/util/model/tasbih.dart';
import '../../azkar/data/azkar_tracking_repository.dart';
import '../../bottom_tab/bloc/tab/tab_bloc.dart';
import '../../tasbih/screen/selected_tasbih_screen.dart';

class DailyAzkarHomeCard extends StatefulWidget {
  const DailyAzkarHomeCard({super.key});

  @override
  State<DailyAzkarHomeCard> createState() => _DailyAzkarHomeCardState();
}

class _DailyAzkarHomeCardState extends State<DailyAzkarHomeCard> {
  Database? _database;
  Future<int>? _countFuture;
  bool _wasVisible = false;

  @override
  Widget build(BuildContext context) {
    final database = context.watch<DatabaseBloc>().db;
    final visible =
        context.watch<TabBloc>().state.index == 0 &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (!identical(database, _database) || (visible && !_wasVisible)) {
      _database = database;
      _countFuture = database == null
          ? null
          : AzkarTrackingRepository(database).getCompletedCount();
    }
    _wasVisible = visible;
    final isArabic = context.isArabic;

    return FutureBuilder<int>(
      future: _countFuture,
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        return AppCard(
          onTap: () => Navigator.of(context).pushNamed(RouteGenerator.azkar),
          child: Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: AppColors.softSurface(context),
                  borderRadius: BorderRadius.circular(AppRadius.medium.r),
                ),
                child: Icon(
                  Icons.spa_rounded,
                  color: AppColors.primaryColor(context),
                  size: 22.w,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? 'أذكار اليوم' : 'Daily Azkar',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      isArabic
                          ? 'الأذكار المكتملة اليوم: $count'
                          : 'Completed today: $count',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondaryText(context),
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonal(
                onPressed: () =>
                    Navigator.of(context).pushNamed(RouteGenerator.azkar),
                child: Text(isArabic ? 'اقرأ' : 'Open'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class DailyTasbihHomeCard extends StatefulWidget {
  const DailyTasbihHomeCard({super.key});

  @override
  State<DailyTasbihHomeCard> createState() => _DailyTasbihHomeCardState();
}

class _DailyTasbihHomeCardState extends State<DailyTasbihHomeCard> {
  Database? _database;
  Tasbih? _tasbih;
  int _count = 0;
  bool _loaded = false;
  bool _wasVisible = false;

  Future<void> _loadTasbih(Database? db) async {
    _database = db;
    if (db == null) return;
    final rows = await db.query(
      'tasbih',
      columns: ['id', 'name', 'counter', 'favorite'],
      orderBy: 'favorite DESC, id ASC',
      limit: 1,
    );
    if (rows.isEmpty) return;
    final tasbih = (Tasbihs()..initializeData(rows)).tasbihs.first;
    final saved = await DatabaseService().getTasbihProgress(db, tasbih.id);
    if (!mounted) return;
    setState(() {
      _tasbih = tasbih;
      _count = saved.clamp(0, tasbih.counter).toInt();
      _loaded = true;
    });
  }

  Future<void> _increment() async {
    final db = _database;
    final tasbih = _tasbih;
    if (db == null || tasbih == null) return;
    HapticFeedback.lightImpact();
    final target = tasbih.counter > 0 ? tasbih.counter : 100;
    final next = _count + 1 >= target ? 0 : _count + 1;
    final completedRound = _count + 1 >= target;
    setState(() => _count = completedRound ? target : next);
    await DatabaseService().saveTasbihProgress(
      db,
      tasbihId: tasbih.id,
      currentCount: next,
    );
    if (!mounted) return;
    if (completedRound) {
      await MotivationalCelebration.show(
        context,
        titleAr: 'أحسنت! أتممت تسبيحة اليوم',
        titleEn: 'Well done! Tasbih Goal Reached',
        messageAr: 'بارك الله في ذكرك وتقبّل منك. استمر في الطاعات!',
        messageEn: 'May Allah accept your remembrance. Keep going!',
        points: 15,
        icon: Icons.touch_app_rounded,
      );
      if (mounted) setState(() => _count = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final database = context.watch<DatabaseBloc>().db;
    final visible =
        context.watch<TabBloc>().state.index == 0 &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (!identical(database, _database) || (visible && !_wasVisible)) {
      unawaited(_loadTasbih(database));
    }
    _wasVisible = visible;
    if (!_loaded || _tasbih == null) return const SizedBox.shrink();

    final tasbih = _tasbih!;
    final target = tasbih.counter > 0 ? tasbih.counter : 100;
    final isArabic = context.isArabic;

    return AppCard(
      dimensional: true,
      padding: EdgeInsets.all(AppSpacing.x4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(
            icon: Icons.touch_app_rounded,
            title: isArabic ? 'تسبيحة اليوم' : 'Daily Tasbih',
            trailing: TextButton(
              onPressed: () =>
                  SelectedTasbihScreen.open(context, tasbih, quick: true),
              child: Text(isArabic ? 'المسبحة' : 'Open'),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            tasbih.name,
            textAlign: TextAlign.start,
            style: AppTypography.quranStyle(context, fontSize: 19),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppAnimatedCounter(value: _count, suffix: ' / $target'),
                    SizedBox(height: 6.h),
                    AppProgressBar(progress: _count / target),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              FilledButton.icon(
                onPressed: _increment,
                icon: const Icon(Icons.add_rounded),
                label: Text(isArabic ? 'سبّح' : '+1'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
