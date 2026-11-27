import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim_data_flutter/muslim_data_flutter.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';

import '../../../core/design/app_design_system.dart';
import '../screen/name_screen.dart';

class NameCard extends StatelessWidget {
  const NameCard(this.name);

  final NameOfAllah name;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primaryColor(context);
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.x2.h),
      child: AppCard(
        dimensional: true,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.x4.w,
          vertical: AppSpacing.x3.h,
        ),
        onTap: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => NameScreen(name)));
        },
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LocalizedText(
                    name.transliteration,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  LocalizedText(
                    name.translation,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.secondaryText(context),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.x3.w),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.x3.w,
                vertical: AppSpacing.x2.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.softSurface(context),
                borderRadius: BorderRadius.circular(AppRadius.medium.r),
              ),
              child: Text(
                name.name,
                textDirection: TextDirection.rtl,
                style: AppTypography.quranStyle(
                  context,
                  fontSize: 20.sp,
                  height: 1.4,
                  color: primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
