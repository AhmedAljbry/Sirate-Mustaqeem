import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';

import '../../../../routes/routes.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/util/bloc/prayer_timing_bloc/timing_bloc.dart';
import 'prayer_timing_widget.dart';

class KiblatCard extends StatelessWidget {
  const KiblatCard({super.key, required this.nextPrayerName});

  final String? nextPrayerName;

  static const _fajrIcon = 'assets/images/home_icon/svg/fajr.svg';
  static const _sunriseIcon = 'assets/images/home_icon/svg/sunrise.png';
  static const _dhuhrIcon = 'assets/images/home_icon/svg/sun.png';
  static const _asrIcon = 'assets/images/home_icon/svg/asar.png';
  static const _maghribIcon = 'assets/images/home_icon/svg/maghrib.png';
  static const _ishaIcon = 'assets/images/home_icon/svg/isha.png';

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.x2),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withValues(alpha: 0.92)
            : AppColors.lightSurface.withValues(alpha: 0.96),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder.withValues(alpha: 0.85)
              : Colors.white.withValues(alpha: 0.6),
        ),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: BlocBuilder<TimingBloc, TimingState>(
        builder: (context, state) {
          if (state is TimingLoaded) {
            final items = [
              _PrayerItem('Fajr', state.timing.data.timings.fajr, _fajrIcon),
              _PrayerItem(
                'Sunrise',
                state.timing.data.timings.sunrise,
                _sunriseIcon,
              ),
              _PrayerItem('Dhuhr', state.timing.data.timings.dhuhr, _dhuhrIcon),
              _PrayerItem('Asr', state.timing.data.timings.asr, _asrIcon),
              _PrayerItem(
                'Maghrib',
                state.timing.data.timings.maghrib,
                _maghribIcon,
              ),
              _PrayerItem('Isha', state.timing.data.timings.isha, _ishaIcon),
            ];

            final nextIndex = items.indexWhere(
              (item) => item.title == nextPrayerName,
            );
            final current = nextIndex < 0 || nextIndex == 2
                ? null
                : items[(nextIndex + items.length - 1) % items.length];
            final scale = MediaQuery.textScalerOf(context).scale(12) / 12;

            return LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 300 * scale ? 6 : 3;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      runSpacing: AppSpacing.x1,
                      children: [
                        for (final item in items)
                          SizedBox(
                            width: constraints.maxWidth / columns,
                            child: PrayerTimingWidget(
                              title: item.title,
                              time: item.time,
                              iconAsset: item.iconAsset,
                              selected: item.title == nextPrayerName,
                            ),
                          ),
                      ],
                    ),
                    if (current != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: AppSpacing.x1,
                          top: AppSpacing.x2,
                        ),
                        child: Text(
                          '${context.tr('Current prayer')} · ${context.tr(current.title)}',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: AppColors.secondaryText(context),
                              ),
                        ),
                      ),
                  ],
                );
              },
            );
          }
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.x3),
            child: Column(
              children: [
                LocalizedText(
                  state is TimingFailed
                      ? 'Prayer times are unavailable'
                      : 'Loading prayer times...',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryText(context),
                  ),
                ),
                if (state is TimingFailed)
                  TextButton(
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(RouteGenerator.prayerTimingPage),
                    child: const LocalizedText('Prayer Times'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PrayerItem {
  final String title;
  final String time;
  final String iconAsset;
  const _PrayerItem(this.title, this.time, this.iconAsset);
}
