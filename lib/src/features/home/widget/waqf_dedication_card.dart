import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';

class WaqfDedicationDialog {
  WaqfDedicationDialog._();

  static const String _seenKey = 'waqf_dedication_seen_v1';

  /// Shows the Waqf dedication once on the very first launch after install.
  static Future<void> showIfFirstLaunch(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_seenKey) == true) return;
      if (!context.mounted) return;

      await prefs.setBool(_seenKey, true);
      if (!context.mounted) return;

      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierLabel: 'Waqf Dedication',
        barrierColor: Colors.black.withValues(alpha: 0.72),
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (dialogContext, animation, secondaryAnimation) {
          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: WaqfDedicationCard(
                    onContinue: () => Navigator.of(dialogContext).pop(),
                  ),
                ),
              ),
            ),
          );
        },
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      );
    } catch (_) {
      // Never block app launch if preferences or dialog fail.
    }
  }
}

class WaqfDedicationCard extends StatelessWidget {
  const WaqfDedicationCard({super.key, this.onContinue});

  final VoidCallback? onContinue;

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
          color: const Color(0xFFC9A96E).withValues(alpha: 0.65),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF032D25).withValues(alpha: 0.45),
            blurRadius: 28,
            offset: const Offset(0, 12),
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
                opacity: 0.09,
                tileSize: 54,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 24.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC9A96E).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0xFFC9A96E).withValues(alpha: 0.5),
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
                  SizedBox(height: 16.h),
                  Text(
                    isArabic
                        ? 'على روح المغفور له بإذن الله'
                        : 'Dedicated in loving memory of',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.82),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    isArabic
                        ? 'ضيف الله أحمد قاسم الجبري'
                        : 'Daifallah Ahmed Qasim Al-Jabri',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFFF8F9F5),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    width: 110.w,
                    height: 1.6,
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
                  SizedBox(height: 14.h),
                  Text(
                    isArabic
                        ? 'اللهم اغفر له وارحمه، وعافه واعفُ عنه، وأكرم نزله، ووسّع مدخله، واجعل هذا التطبيق صدقةً جاريةً في ميزان حسناته.'
                        : 'O Allah, forgive him, have mercy upon him, pardon him, honor his resting place, and make this app an ongoing charity in his scale of good deeds.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                      height: 1.7,
                    ),
                  ),
                  SizedBox(height: 18.h),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFC9A96E),
                        foregroundColor: const Color(0xFF032D25),
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppRadius.medium.r,
                          ),
                        ),
                      ),
                      onPressed: () {
                        if (onContinue != null) {
                          onContinue!();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isArabic
                                    ? 'اللهم آمين، تقبل الله دعاءكم.'
                                    : 'Ameen. May Allah accept your supplication.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.favorite_rounded, size: 18),
                      label: Text(
                        onContinue != null
                            ? (isArabic
                                  ? 'اللهم آمين • الدخول للتطبيق'
                                  : 'Ameen • Enter App')
                            : (isArabic
                                  ? 'اللهم آمين • ادعُ له بالرحمة'
                                  : 'Ameen • Pray for him'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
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
