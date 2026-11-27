import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/util/bloc/prayer_timing_bloc/timing_bloc.dart';
import '../../../core/util/model/timing.dart';
import '../../../core/util/bloc/time_format/time_format_bloc.dart';
import '../../../core/util/controller/timing_controller.dart';
import 'kiblat_card.dart';

class _NextPrayerInfo {
  final String name;
  final Duration remaining;
  final String time;
  final double progress;

  _NextPrayerInfo(this.name, this.remaining, this.time, this.progress);
}

class UpcomingPrayerText extends StatefulWidget {
  const UpcomingPrayerText({super.key});

  @override
  State<UpcomingPrayerText> createState() => _UpcomingPrayerTextState();
}

class _UpcomingPrayerTextState extends State<UpcomingPrayerText> {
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

  static String formatCountdown(Duration d) {
    if (d.isNegative) return '00:00:00';
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  static String _formatDuration(Duration d, {required bool isArabic}) {
    if (d.isNegative) return isArabic ? '٠ دقيقة' : '0 minutes';
    if (d.inMinutes < 1) {
      return isArabic ? 'أقل من دقيقة' : 'less than a minute';
    }
    if (d.inMinutes < 60) {
      final mins = d.inMinutes;
      if (isArabic) {
        return _arabicCount(
          mins,
          singular: 'دقيقة',
          singularOne: 'دقيقة واحدة',
          dual: 'دقيقتان',
          plural: 'دقائق',
        );
      }
      return '$mins ${mins == 1 ? 'minute' : 'minutes'}';
    }
    final h = d.inHours;
    final mins = d.inMinutes.remainder(60);
    if (isArabic) {
      final hours = _arabicCount(
        h,
        singular: 'ساعة',
        singularOne: 'ساعة واحدة',
        dual: 'ساعتان',
        plural: 'ساعات',
      );
      if (mins == 0) return hours;
      final minutes = _arabicCount(
        mins,
        singular: 'دقيقة',
        singularOne: 'دقيقة واحدة',
        dual: 'دقيقتان',
        plural: 'دقائق',
      );
      return '$hours و$minutes';
    }
    if (mins == 0) {
      return '$h ${h == 1 ? 'hour' : 'hours'}';
    }
    return '$h ${h == 1 ? 'hour' : 'hours'} $mins ${mins == 1 ? 'minute' : 'minutes'}';
  }

  static String _arabicCount(
    int value, {
    required String singular,
    required String singularOne,
    required String dual,
    required String plural,
  }) {
    if (value == 1) return singularOne;
    if (value == 2) return dual;
    if (value >= 3 && value <= 10) return '$value $plural';
    return '$value $singular';
  }

  static _NextPrayerInfo? _nextPrayer(Timings t) {
    final now = DateTime.now();
    final window = TimingController(t).nextPrayerWindow(now);
    if (window == null) return null;
    return _NextPrayerInfo(
      window.name,
      window.remaining,
      window.rawTime,
      window.progress,
    );
  }

  static const _gold = AppColors.darkAccent;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TimingBloc>().state;
    final is24 = context.watch<TimeFormatBloc>().state.is24;
    final next = state is TimingLoaded
        ? _nextPrayer(state.timing.data.timings)
        : null;
    final locale = Localizations.localeOf(context).languageCode;
    final clock = is24 ? DateFormat.Hm(locale) : DateFormat.jm(locale);
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.x3,
          runSpacing: AppSpacing.x1,
          children: [
            Text(
              context.tr('Next prayer'),
              style: text.labelLarge?.copyWith(color: _gold),
            ),
            Text(
              clock.format(DateTime.now()),
              style: AppTypography.tabular(
                text.labelMedium?.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
        if (next != null) ...[
          const SizedBox(height: AppSpacing.x2),
          AnimatedSwitcher(
            duration: AppMotion.effective(context, AppMotion.selection),
            layoutBuilder: (currentChild, previousChildren) => Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [...previousChildren, currentChild ?? const SizedBox()],
            ),
            child: Wrap(
              key: ValueKey(next.name),
              spacing: AppSpacing.x4,
              runSpacing: AppSpacing.x1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  context.tr(next.name),
                  style: text.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  context.tr(
                    is24 ? next.time : convertTimeTo12HourFormat(next.time),
                  ),
                  style: AppTypography.tabular(
                    text.headlineSmall?.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${context.tr('Time remaining')} · ${_formatDuration(next.remaining, isArabic: context.isArabic)}',
                  style: text.bodySmall?.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(width: AppSpacing.x2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: _gold.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  formatCountdown(next.remaining),
                  style: AppTypography.tabular(
                    text.labelMedium?.copyWith(
                      color: _gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x2),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: next.progress,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation<Color>(_gold),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.x3),
        KiblatCard(nextPrayerName: next?.name),
      ],
    );
  }
}
