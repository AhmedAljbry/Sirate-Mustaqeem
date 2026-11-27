import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/util/bloc/time_format/time_format_bloc.dart';
import '../../../core/util/controller/timing_controller.dart';

class PrayerTimingWidget extends StatelessWidget {
  const PrayerTimingWidget({
    super.key,
    required this.title,
    required this.time,
    required this.iconAsset,
    required this.selected,
  });

  final String title;
  final String time;
  final String iconAsset;
  final bool selected;

  Widget _buildIcon(BuildContext context, Color tint) {
    if (iconAsset.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        iconAsset,
        width: 17.w,
        height: 17.w,
        colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
      );
    }

    return Image.asset(
      iconAsset,
      width: 17.w,
      height: 17.w,
      color: tint,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.high,
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primaryColor(context);
    final titleColor = selected ? primary : AppColors.secondaryText(context);
    final timeColor = selected ? primary : AppColors.text(context);

    return AnimatedContainer(
      duration: AppMotion.effective(context, AppMotion.standard),
      curve: AppMotion.curve,
      padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 2.w),
      decoration: BoxDecoration(
        color: selected ? AppColors.softSurface(context) : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.small.r),
        border: selected
            ? Border.all(color: primary.withValues(alpha: 0.28))
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: LocalizedText(
              title,
              maxLines: 1,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: titleColor,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          SizedBox(height: 4.h),
          _buildIcon(
            context,
            selected ? primary : AppColors.secondaryText(context),
          ),
          SizedBox(height: 4.h),
          BlocBuilder<TimeFormatBloc, TimeFormatState>(
            builder: (context, timeFormatState) {
              final formatted = timeFormatState.is24
                  ? time
                  : convertTimeTo12HourFormat(time);
              return FittedBox(
                fit: BoxFit.scaleDown,
                child: LocalizedText(
                  formatted,
                  maxLines: 1,
                  style: AppTypography.tabular(
                    Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: timeColor,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 10.5.sp,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
