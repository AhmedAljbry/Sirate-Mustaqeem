import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../routes/routes.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/notification/notification_service.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../../core/util/bloc/prayer_time_config/prayer_time_config_bloc.dart';
import '../../../core/util/bloc/time_format/time_format_bloc.dart';
import '../../../core/util/controller/date_controller.dart';
import '../../../core/util/controller/timing_controller.dart';
import '../../../core/util/model/timing.dart';
import '../../salah_tracking/data/salah_tracking_repository.dart';
import '../controller/success_widget_controller.dart';

class SuccessWidget extends StatefulWidget {
  const SuccessWidget(this.timing, {super.key});

  final Timing timing;

  @override
  State<SuccessWidget> createState() => _SuccessWidgetState();
}

class _SuccessWidgetState extends State<SuccessWidget> {
  Timer? _ticker;
  Map<SalahPrayer, PrayerStatus> _todayStatuses = {};
  bool _loadingPlan = true;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    unawaited(_loadTodayPlan());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _loadTodayPlan() async {
    final db = context.read<DatabaseBloc>().db;
    if (db == null) {
      if (mounted) setState(() => _loadingPlan = false);
      return;
    }
    try {
      final today = DateTime.now();
      final records = await SalahTrackingRepository(
        db,
      ).getRecordsBetween(today, today);
      if (!mounted) return;
      setState(() {
        _todayStatuses = {
          for (final record in records) record.prayer: record.status,
        };
        _loadingPlan = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingPlan = false);
    }
  }

  Future<void> _togglePrayer(SalahPrayer prayer) async {
    final db = context.read<DatabaseBloc>().db;
    if (db == null) return;
    final current = _todayStatuses[prayer];
    final next = current == PrayerStatus.onTime ? null : PrayerStatus.onTime;
    final timeStr = prayer.timeFrom(widget.timing.data.timings);

    setState(() {
      if (next == null) {
        _todayStatuses.remove(prayer);
      } else {
        _todayStatuses[prayer] = next;
      }
    });

    await SalahTrackingRepository(db).setPrayerStatus(
      date: DateTime.now(),
      prayer: prayer,
      status: next,
      prayerTime: timeStr,
    );
    await NotificationService().refreshPrayerLateReminder(
      prayerKey: prayer.key,
      prayerTime: timeStr,
      shouldRemindToday: next == null,
    );
  }

  static List<Color> _periodGradient(int timingCount) {
    return switch (timingCount) {
      0 => const [Color(0xFF14243B), Color(0xFF1E3E52), Color(0xFF0A141E)],
      1 => const [Color(0xFF0D3D35), Color(0xFF165B4F), Color(0xFF07231E)],
      2 => const [Color(0xFF2B3A2C), Color(0xFF475534), Color(0xFF141D16)],
      3 => const [Color(0xFF3E222A), Color(0xFF5A2E2A), Color(0xFF170E14)],
      _ => const [Color(0xFF0B1520), Color(0xFF132635), Color(0xFF060C12)],
    };
  }

  static String _formatCountdown(Duration d) {
    if (d.isNegative) return '00:00:00';
    final h = d.inHours.toString().padLeft(2, '0');
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final timing = widget.timing;
    final controller = SuccessWidgetController(timing.data.timings, context);
    final timingController = TimingController(timing.data.timings);
    final nextWindow = timingController.nextPrayerWindow();
    final currentWindow = timingController.currentPrayerWindow();
    final locale = Localizations.localeOf(context).languageCode;
    final textTheme = Theme.of(context).textTheme;
    final hijriAdjustment = context
        .watch<PrayerTimeConfigBloc>()
        .state
        .hijriAdjustmentDays;
    final is24 = context.watch<TimeFormatBloc>().state.is24;
    final gradient = _periodGradient(controller.timingCount);
    final prayedCount = _todayStatuses.values
        .where((s) => s == PrayerStatus.onTime || s == PrayerStatus.late)
        .length;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradient,
            ),
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0.22,
            child: SvgPicture.asset(
              controller.setBackgroundImage(),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const Positioned.fill(
          child: IslamicPatternOverlay(
            color: Colors.white,
            opacity: 0.06,
            tileSize: 64,
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sheet),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: SvgPicture.asset(
                              controller.setBackgroundImage(),
                              fit: BoxFit.cover,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.x5),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0x88101C16), Color(0xD80B1511)],
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                InkWell(
                                  onTap: () => Navigator.of(
                                    context,
                                  ).pushNamed(RouteGenerator.hijriCalendar),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.small,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              getIslamicDate(
                                                adjustmentDays: hijriAdjustment,
                                                locale: locale,
                                              ),
                                              style: textTheme.headlineSmall
                                                  ?.copyWith(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.x1,
                                            ),
                                            Text(
                                              getTodayDate(locale: locale),
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color: Colors.white
                                                        .withValues(
                                                          alpha: 0.85,
                                                        ),
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.calendar_month_rounded,
                                        color: AppColors.darkAccent,
                                      ),
                                    ],
                                  ),
                                ),
                                if (nextWindow != null) ...[
                                  const SizedBox(height: AppSpacing.x4),
                                  Container(
                                    padding: const EdgeInsets.all(AppSpacing.x4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.card,
                                      ),
                                      border: Border.all(
                                        color: AppColors.darkAccent.withValues(
                                          alpha: 0.45,
                                        ),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            LocalizedText(
                                              'Next prayer',
                                              style: textTheme.labelLarge
                                                  ?.copyWith(
                                                    color: AppColors.darkAccent,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                            Text(
                                              is24
                                                  ? nextWindow.rawTime
                                                  : convertTimeTo12HourFormat(
                                                      nextWindow.rawTime,
                                                    ),
                                              style: AppTypography.tabular(
                                                textTheme.labelLarge?.copyWith(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.x2),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.baseline,
                                          textBaseline: TextBaseline.alphabetic,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                context.tr(nextWindow.name),
                                                style: textTheme.headlineMedium
                                                    ?.copyWith(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                            Text(
                                              _formatCountdown(
                                                nextWindow.remaining,
                                              ),
                                              style: AppTypography.tabular(
                                                textTheme.headlineMedium
                                                    ?.copyWith(
                                                      color:
                                                          AppColors.darkAccent,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (currentWindow != null) ...[
                                          const SizedBox(height: AppSpacing.x2),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.x3,
                                              vertical: AppSpacing.x1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withValues(
                                                alpha: 0.08,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.timelapse_rounded,
                                                  size: 15,
                                                  color: AppColors.darkAccent,
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    context.isArabic
                                                        ? 'بدأت صلاة ${context.tr(currentWindow.name)} منذ'
                                                        : '${context.tr(currentWindow.name)} started',
                                                    style: textTheme.labelMedium
                                                        ?.copyWith(
                                                          color: Colors.white
                                                              .withValues(
                                                                alpha: 0.9,
                                                              ),
                                                        ),
                                                  ),
                                                ),
                                                Text(
                                                  _formatCountdown(
                                                    currentWindow.elapsed,
                                                  ),
                                                  style: AppTypography.tabular(
                                                    textTheme.labelMedium
                                                        ?.copyWith(
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: AppSpacing.x3),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          child: LinearProgressIndicator(
                                            value: nextWindow.progress,
                                            minHeight: 6,
                                            backgroundColor: Colors.white
                                                .withValues(alpha: 0.16),
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                  Color
                                                >(AppColors.darkAccent),
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.x2),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '${context.tr('Sunrise')}: ${is24 ? timing.data.timings.sunrise : convertTimeTo12HourFormat(timing.data.timings.sunrise)}',
                                              style: textTheme.labelMedium
                                                  ?.copyWith(
                                                    color: Colors.white
                                                        .withValues(
                                                          alpha: 0.82,
                                                        ),
                                                  ),
                                            ),
                                            Text(
                                              '${(nextWindow.progress * 100).round()}%',
                                              style: AppTypography.tabular(
                                                textTheme.labelMedium?.copyWith(
                                                  color: AppColors.darkAccent,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    AppCard(
                      backgroundColor: Colors.black.withValues(alpha: 0.36),
                      borderColor: Colors.white.withValues(alpha: 0.14),
                      child: Column(children: controller.generateTimingList()),
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    // Today's Prayer Plan (Salah Tracker)
                    AppCard(
                      backgroundColor: Colors.black.withValues(alpha: 0.36),
                      borderColor: Colors.white.withValues(alpha: 0.14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.mosque_rounded,
                                color: AppColors.darkAccent,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.x2),
                              Expanded(
                                child: LocalizedText(
                                  'Today’s prayer plan',
                                  style: textTheme.titleSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                '$prayedCount / 5',
                                style: AppTypography.tabular(
                                  textTheme.labelLarge?.copyWith(
                                    color: AppColors.darkAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.x3),
                          if (_loadingPlan)
                            const Center(child: CircularProgressIndicator())
                          else
                            Wrap(
                              spacing: AppSpacing.x2,
                              runSpacing: AppSpacing.x2,
                              children: SalahPrayer.values.map((prayer) {
                                final status = _todayStatuses[prayer];
                                final completed =
                                    status == PrayerStatus.onTime ||
                                    status == PrayerStatus.late;
                                return Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => _togglePrayer(prayer),
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                    child: AnimatedContainer(
                                      duration: AppMotion.effective(
                                        context,
                                        AppMotion.selection,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.x3,
                                        vertical: AppSpacing.x2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: completed
                                            ? AppColors.darkAccent
                                            : Colors.white.withValues(
                                                alpha: 0.14,
                                              ),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                        border: Border.all(
                                          color: completed
                                              ? AppColors.darkAccent
                                              : Colors.white.withValues(
                                                  alpha: 0.30,
                                                ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (completed) ...[
                                            const Icon(
                                              Icons.check_rounded,
                                              size: 16,
                                              color: Color(0xFF032D25),
                                            ),
                                            const SizedBox(width: 6),
                                          ],
                                          Text(
                                            context.tr(prayer.label),
                                            style: textTheme.labelLarge
                                                ?.copyWith(
                                                  color: completed
                                                      ? const Color(0xFF032D25)
                                                      : Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          const SizedBox(height: AppSpacing.x2),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.darkAccent,
                              ),
                              onPressed: () => Navigator.of(
                                context,
                              ).pushNamed(RouteGenerator.salahTracking),
                              icon: const Icon(Icons.analytics_outlined),
                              label: const LocalizedText('Full prayer plan'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.28),
                              ),
                            ),
                            onPressed: () => Navigator.of(
                              context,
                            ).pushNamed(RouteGenerator.hijriCalendar),
                            icon: const Icon(Icons.calendar_month_rounded),
                            label: const LocalizedText('Hijri Calendar'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x3),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.28),
                              ),
                            ),
                            onPressed: () => Navigator.of(
                              context,
                            ).pushNamed(RouteGenerator.prayerTimeSettings),
                            icon: const Icon(Icons.tune_rounded),
                            label: const LocalizedText('Prayer time settings'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
