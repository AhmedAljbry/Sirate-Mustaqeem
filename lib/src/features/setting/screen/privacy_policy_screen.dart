import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    final theme = Theme.of(context);

    final sections = isArabic
        ? const [
            (
              '1. عدم جمع البيانات الشخصية',
              'لا يتطلب تطبيق صراط مستقيم إنشاء حساب، ولا يجمع أي بيانات تعريف شخصية، ولا يحتوي على إعلانات أو أدوات تتبع.',
            ),
            (
              '2. الموقع الجغرافي (اختياري)',
              'يُستخدم الموقع الجغرافي فقط لحساب مواقيت الصلاة المحلية واتجاه القبلة عبر خدمة AlAdhan، دون ربط الإحداثيات بأي هوية شخصية.',
            ),
            (
              '3. التخزين المحلي الكامل',
              'تُحفظ سجلات الصلاة والختمة والأذكار والتسبيح والصيام والزكاة محلياً على جهازك فقط.',
            ),
            (
              '4. التنبيهات والأذان',
              'تُجدول تنبيهات الصلاة والأذكار محلياً على نظام أندرويد لضمان وصولها في وقتها دون الحاجة لاتصال دائم.',
            ),
          ]
        : const [
            (
              '1. No Personal Data Collection',
              'Sirate Mustaqeem requires no sign-in, collects no personally identifiable information, and contains no ads or analytics trackers.',
            ),
            (
              '2. Location Access (Optional)',
              'Location coordinates are used solely to calculate local prayer times and Qibla direction via AlAdhan API without any personal identifier.',
            ),
            (
              '3. Local-Only Storage',
              'Your prayer logs, Khatmah progress, Adhkar, Tasbih, fasting, and Zakat records stay locally on your device.',
            ),
            (
              '4. Prayer & Azkar Alerts',
              'Prayer and Azkar reminders are scheduled locally on your device so they arrive on time.',
            ),
          ];

    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Privacy Policy')),
      body: SafeArea(
        child: ListView.separated(
          padding: EdgeInsets.all(AppSpacing.page.w),
          itemCount: sections.length,
          separatorBuilder: (_, __) => SizedBox(height: 12.h),
          itemBuilder: (context, index) {
            final section = sections[index];
            return AppCard(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.$1,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryColor(context),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    section.$2,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.6,
                      color: AppColors.secondaryText(context),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
