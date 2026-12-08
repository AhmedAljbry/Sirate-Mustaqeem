import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/quran.dart' as quran;
import 'package:quran/quran.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import 'editorial_excerpt.dart';

class AyatCard extends StatelessWidget {
  AyatCard({super.key});
  final RandomVerse randomVerse = RandomVerse();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AppColors.primaryColor(context);
    final gold = AppColors.gold(context);

    return AppCard(
      dimensional: true,
      padding: EdgeInsets.all(AppSpacing.x4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSectionHeader(
            icon: Icons.menu_book_rounded,
            title: 'Quran Ayat of the Day',
          ),
          SizedBox(height: AppSpacing.x2.h),
          Text(
            '${quran.getSurahName(randomVerse.surahNumber)} · ${randomVerse.verseNumber}',
            style: theme.textTheme.labelMedium?.copyWith(color: primary),
          ),
          SizedBox(height: AppSpacing.x3.h),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.x4.w,
              vertical: AppSpacing.x4.h,
            ),
            decoration: BoxDecoration(
              color: AppColors.softSurface(
                context,
              ).withValues(alpha: AppColors.isDark(context) ? 0.5 : 0.6),
              borderRadius: BorderRadius.circular(AppRadius.medium.r),
              border: Border.all(color: gold.withValues(alpha: 0.25)),
            ),
            child: Column(
              children: [
                EditorialExcerpt(
                  text: randomVerse.verse,
                  direction: TextDirection.rtl,
                  alignment: TextAlign.center,
                  style: AppTypography.quranStyle(
                    context,
                    fontSize: 21.sp,
                    height: 1.9,
                  ),
                ),
                if (!context.isArabic) ...[
                  SizedBox(height: AppSpacing.x3.h),
                  Divider(color: AppColors.border(context), height: 1),
                  SizedBox(height: AppSpacing.x3.h),
                  EditorialExcerpt(
                    text: randomVerse.translation,
                    direction: TextDirection.ltr,
                    alignment: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.secondaryText(context),
                      height: 1.55,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
