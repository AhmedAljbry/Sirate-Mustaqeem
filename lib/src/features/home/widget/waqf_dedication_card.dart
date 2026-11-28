import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';

class WaqfDedicationCard extends StatelessWidget {
  const WaqfDedicationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    final theme = Theme.of(context);
    final isDark = AppColors.isDark(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.sheet.r),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: isDark
              ? const [Color(0xFF062E26), Color(0xFF0A4336), Color(0xFF03211B)]
              : const [Color(0xFF032D25), Color(0xFF064E3B), Color(0xFF043B2E)],
        ),
        border: Border.all(
          color: const Color(0xFFC9A96E).withValues(alpha: 0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF032D25).withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sheet.r),
        child: Stack(
          children: [
            const Positioned.fill(
              child: IslamicPatternOverlay(
                color: Color(0xFFC9A96E),
                opacity: 0.08,
                tileSize: 54,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC9A96E).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0xFFC9A96E).withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.volunteer_activism_rounded,
                          size: 15,
                          color: Color(0xFFC9A96E),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          isArabic
                              ? 'وقفٌ لله تعالى • صدقة جارية'
                              : 'Waqf & Sadaqah Jariyah',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: const Color(0xFFE7C77A),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    isArabic
                        ? 'على روح المغفور له بإذن الله'
                        : 'Dedicated in loving memory of',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    isArabic
                        ? 'ضيف الله أحمد قاسم الجبري'
                        : 'Daifallah Ahmed Qasim Al-Jabri',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: const Color(0xFFF8F9F5),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Container(
                    width: 96.w,
                    height: 1.5,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Color(0xFFC9A96E),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    isArabic
                        ? 'اللهم اغفر له وارحمه، وعافه واعفُ عنه، وأكرم نزله، ووسّع مدخله، واجعل هذا التطبيق صدقةً جاريةً في ميزان حسناته.'
                        : 'O Allah, forgive him, have mercy upon him, pardon him, honor his resting place, and make this app an ongoing charity in his scale of good deeds.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      height: 1.65,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(
                        0xFFC9A96E,
                      ).withValues(alpha: 0.2),
                      foregroundColor: const Color(0xFFE7C77A),
                      side: BorderSide(
                        color: const Color(0xFFC9A96E).withValues(alpha: 0.45),
                      ),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isArabic
                                ? 'اللهم آمين، تقبل الله دعاءكم.'
                                : 'Ameen. May Allah accept your supplication.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.favorite_rounded, size: 17),
                    label: Text(
                      isArabic
                          ? 'اللهم آمين • ادعُ له بالرحمة'
                          : 'Ameen • Pray for him',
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
