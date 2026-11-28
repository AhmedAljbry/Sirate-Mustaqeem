import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';

import '../../../core/design/app_design_system.dart';
import '../../home/widget/waqf_dedication_card.dart';
import '../widget/general_card.dart';
import '../widget/social_media_card.dart';
import '../widget/user_preference_card.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Settings')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 48.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.page.w,
                AppSpacing.x4.h,
                AppSpacing.page.w,
                AppSpacing.x4.h,
              ),
              child: Row(
                children: [
                  Container(
                    width: 48.w,
                    height: 48.w,
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9F5),
                      borderRadius: BorderRadius.circular(AppRadius.medium.r),
                      border: Border.all(
                        color: AppColors.gold(context).withValues(alpha: 0.3),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.small.r),
                      child: Image.asset(
                        'assets/brand/sirate_logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.x3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LocalizedText(
                          'Settings',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        LocalizedText(
                          'Configure your experience',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.secondaryText(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const UserPreferenceCard(),
            SizedBox(height: AppSpacing.x3.h),
            const GeneralCard(),
            SizedBox(height: AppSpacing.x3.h),
            const SocialMediaCard(),
            SizedBox(height: AppSpacing.x3.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.page.w),
              child: const WaqfDedicationCard(),
            ),
            SizedBox(height: AppSpacing.x4.h),
          ],
        ),
      ),
      ),
    );
  }
}
