import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../routes/routes.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/prayer_time_config/prayer_time_config_bloc.dart';
import '../../../core/util/bloc/time_format/time_format_bloc.dart';
import '../../../core/util/controller/date_controller.dart';
import '../../../core/util/controller/timing_controller.dart';
import '../../../core/util/model/timing.dart';
import '../controller/success_widget_controller.dart';

class SuccessWidget extends StatefulWidget {
  const SuccessWidget(this.timing, {super.key});

  final Timing timing;

  @override
  State<SuccessWidget> createState() => _SuccessWidgetState();
}

class _SuccessWidgetState extends State<SuccessWidget> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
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
    final locale = Localizations.localeOf(context).languageCode;
    final textTheme = Theme.of(context).textTheme;
    final hijriAdjustment = context
        .watch<PrayerTimeConfigBloc>()
        .state
        .hijriAdjustmentDays;
    final is24 = context.watch<TimeFormatBloc>().state.is24;
    final gradient = _periodGradient(controller.timingCount);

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
