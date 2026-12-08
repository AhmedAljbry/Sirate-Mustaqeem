import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/util/bloc/location/location_bloc.dart';
import '../../../core/util/constants.dart';
import '../../../core/util/location_display.dart';

class AddressWidget extends StatelessWidget {
  const AddressWidget({super.key});

  void _onTap(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: kBottomSheetBorderRadius),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24.w,
          20.h,
          24.w,
          24.h + MediaQuery.paddingOf(ctx).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LocalizedText(
              'Location',
              style: Theme.of(
                ctx,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12.h),
            LocalizedText(
              'Prayer times use your saved location. To change it, update '
              'location permission and accuracy in your device settings.',
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.read<LocationBloc>().add(InitLocation());
                    },
                    icon: const Icon(Icons.my_location_rounded),
                    label: const LocalizedText('Retry'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const LocalizedText('OK'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationBloc, LocationState>(
      builder: (context, state) {
        final line = state is LocationSuccess
            ? cityCountryFromPlacemark(state.placemark)
            : '';
        final label = state is LocationLoading
            ? 'Locating...'
            : line.isNotEmpty
            ? line
            : state is LocationSuccess
            ? '${state.latitude.toStringAsFixed(2)}, ${state.longitude.toStringAsFixed(2)}'
            : 'Location unavailable';

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _onTap(context),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: Ink(
              decoration: BoxDecoration(
                color: AppColors.softSurface(context),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.border(context)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.x3,
                  vertical: AppSpacing.x3,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primaryColor(context),
                      size: 16.sp,
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: LocalizedText(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: AppColors.text(context),
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.secondaryText(context),
                      size: 18.sp,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
