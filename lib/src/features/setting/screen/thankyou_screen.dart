import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/app_localization.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/util/constants.dart';
import '../../../core/util/controller/url_launcher_controller.dart';
import '../model/contributor.dart';

class ThankyouScreen extends StatelessWidget {
  const ThankyouScreen();

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    final theme = Theme.of(context);
    final primary = AppColors.primaryColor(context);
    final gold = AppColors.gold(context);

    final links = [
      (
        icon: Icons.person_outline_rounded,
        title: isArabic ? 'الملف الشخصي للمطور' : 'Developer Profile',
        subtitle: '@AhmedAljbry • GitHub',
        url: DEVELOPER_GITHUB_URL,
      ),
      (
        icon: Icons.language_rounded,
        title: isArabic ? 'الموقع الرسمي للتطبيق' : 'Official App Website',
        subtitle: 'Sirat-E-Mustaqeem • Releases',
        url: PROJECT_GITHUB_URL,
      ),
      (
        icon: Icons.support_agent_rounded,
        title: isArabic ? 'التواصل والدعم الفني' : 'Support & Feedback',
        subtitle: isArabic ? 'إرسال ملاحظة أو اقتراح' : 'Send feedback or issue',
        url: '$PROJECT_GITHUB_URL/issues',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Thank You!')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(AppSpacing.page.w),
          children: [
            AppCard(
              padding: EdgeInsets.all(18.w),
              child: Column(
                children: [
                  Container(
                    width: 68.w,
                    height: 68.w,
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: AppColors.softSurface(context),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: gold.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/brand/sirate_logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    isArabic ? DEVELOPER_NAME_AR : DEVELOPER_NAME_EN,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: primary,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.pill.r),
                    ),
                    child: Text(
                      isArabic
                          ? 'مطور ومشرف تطبيق صراط مستقيم'
                          : 'Lead Developer & Maintainer',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    isArabic
                        ? 'تم تطوير وتحسين هذا التطبيق ليكون رفيقاً يومياً في الصلاة والقرآن الكريم والأذكار. نسأل الله أن يتقبله عملاً خالصاً وصدقة جارية.'
                        : 'Developed and maintained as a daily companion for Prayer, the Noble Quran, and Adhkar. May Allah accept it as an ongoing charity.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.6,
                      color: AppColors.secondaryText(context),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            AppCard(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.groups_rounded, color: primary, size: 20.w),
                      SizedBox(width: 8.w),
                      Text(
                        isArabic ? 'شارك في التطوير' : 'Development Credits',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  ...Contributors.contributors.map(
                    (contributor) => Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softSurface(context),
                          borderRadius: BorderRadius.circular(
                            AppRadius.medium.r,
                          ),
                          border: Border.all(color: AppColors.border(context)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16.r,
                              backgroundColor: primary.withValues(alpha: 0.12),
                              child: Icon(
                                Icons.code_rounded,
                                size: 16.w,
                                color: primary,
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                contributor.name,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            AppCard(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.public_rounded, color: primary, size: 20.w),
                      SizedBox(width: 8.w),
                      Text(
                        isArabic
                            ? 'الموقع والحسابات الرسمية'
                            : 'Website & Official Accounts',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  ...links.map(
                    (link) => Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: InkWell(
                        onTap: () => launchURL(link.url),
                        borderRadius: BorderRadius.circular(AppRadius.medium.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.softSurface(context),
                            borderRadius: BorderRadius.circular(
                              AppRadius.medium.r,
                            ),
                            border: Border.all(
                              color: AppColors.border(context),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36.w,
                                height: 36.w,
                                decoration: BoxDecoration(
                                  color: primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.small.r,
                                  ),
                                ),
                                child: Icon(
                                  link.icon,
                                  color: primary,
                                  size: 20.w,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      link.title,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      link.subtitle,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: AppColors.secondaryText(
                                              context,
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.open_in_new_rounded,
                                size: 18.w,
                                color: AppColors.secondaryText(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
