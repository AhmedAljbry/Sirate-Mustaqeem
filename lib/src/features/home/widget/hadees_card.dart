import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../../routes/routes.dart';
import '../../utils/sirat_card.dart';
import '../../hadith/data/hadith_repository.dart';

class HadessCard extends StatelessWidget {
  const HadessCard({super.key});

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
                  CupertinoIcons.chat_bubble_2,
                  color: primaryColor,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 12.w),
              LocalizedText(
                'Hadees of the Day',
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
            child: FutureBuilder<HadithEntry?>(
              future: HadithRepository.instance.getHadithOfTheDay(
                includeEnglish: !context.isArabic,
              ),
              builder: (context, snapshot) {
                final entry = snapshot.data;
                if (snapshot.connectionState != ConnectionState.done) {
                  return Center(
                    child: CircularProgressIndicator(color: primaryColor),
                  );
                }

                if (entry == null) {
                  return Column(
                    children: [
                      const LocalizedText('Hadith is unavailable right now.'),
                      TextButton(
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed(RouteGenerator.hadith),
                        child: const LocalizedText('Browse Hadiths'),
                      ),
                    ],
                  );
                }

                final body = context.isArabic || entry.englishText.isEmpty
                    ? entry.arabicText
                    : entry.englishText;
                return Column(
                  children: [
                    Icon(
                      CupertinoIcons.quote_bubble,
                      color: primaryColor.withValues(alpha: 0.5),
                      size: 24.sp,
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      body,
                      textDirection:
                          context.isArabic || entry.englishText.isEmpty
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: TextStyle(
                        fontFamily: context.isArabic ? 'Uthman' : null,
                        fontSize: 15.sp,
                        height: 1.7,
                        fontStyle: FontStyle.italic,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16.h),
                    Divider(
                      color: primaryColor.withValues(alpha: 0.3),
                      height: 1,
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      context.isArabic
                          ? '${entry.book.arabicName} • ${entry.number}'
                          : '${entry.book.englishName} • ${entry.number}',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).pushNamed(RouteGenerator.hadith),
                      child: const LocalizedText('Browse Hadiths'),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
