import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../routes/routes.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/util/bloc/prayer_time_config/prayer_time_config_bloc.dart';
import '../../../core/util/controller/date_controller.dart';
import 'address_widget.dart';
import 'upcoming_prayer_text.dart';

class AppBarExpanded extends StatelessWidget {
  const AppBarExpanded({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final locale = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.x3),
          child: Wrap(
            spacing: AppSpacing.x3,
            runSpacing: AppSpacing.x1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const AddressWidget(),
              BlocBuilder<PrayerTimeConfigBloc, PrayerTimeConfigState>(
                builder: (context, prayerConfig) {
                  final hijri = getIslamicDate(
                    adjustmentDays: prayerConfig.hijriAdjustmentDays,
                    locale: locale,
                  );
                  final gregorian = getTodayDate(locale: locale);
                  return InkWell(
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(RouteGenerator.hijriCalendar),
                    borderRadius: BorderRadius.circular(AppRadius.small),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$hijri  •  $gregorian',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: AppColors.secondaryText(context),
                                ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.calendar_month_rounded,
                            size: 14,
                            color: AppColors.primaryColor(context),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.sheet),
            boxShadow: AppShadows.elevated(Theme.of(context).brightness),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sheet),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: isDark
                      ? [AppColors.darkSurface, AppColors.darkElevatedSurface]
                      : [AppColors.deepEmerald, AppColors.emerald],
                ),
              ),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: IslamicPatternOverlay(
                      color: Colors.white,
                      opacity: 0.08,
                      tileSize: 58,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.x4),
                    child: UpcomingPrayerText(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
