import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart'
    show Theme, Colors, BorderRadius, BoxDecoration, Divider, LinearGradient;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran/quran.dart' as quran;
import 'package:quran/quran.dart';

import '../../utils/sirat_card.dart';

class AyatCard extends StatelessWidget {
  AyatCard({super.key});
  final RandomVerse randomVerse = RandomVerse();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return SiratCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  CupertinoIcons.book,
                  color: primaryColor,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 12.w),
              LocalizedText(
                'Quran Ayat of the Day',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  primaryColor.withValues(alpha: 0.1),
                  primaryColor.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                LocalizedText(
                  randomVerse.verse,
                  style: TextStyle(
                    fontFamily: GoogleFonts.zain().fontFamily,
                    fontSize: 20.sp,
                    height: 1.6,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                Divider(color: primaryColor.withValues(alpha: 0.3), height: 1),
                SizedBox(height: 12.h),
                LocalizedText(
                  randomVerse.translation,
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 1.5,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                LocalizedText(
                  'Surah ${quran.getSurahName(randomVerse.surahNumber)} - Ayah ${randomVerse.verseNumber}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
