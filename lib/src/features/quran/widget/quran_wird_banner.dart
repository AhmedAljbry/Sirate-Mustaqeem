import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../cubit/quran_wird_cubit.dart';
import '../screen/quran_wird_screen.dart';

class QuranWirdBanner extends StatelessWidget {
  const QuranWirdBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranWirdCubit, QuranWirdState>(
      builder: (context, state) {
        final title = state.isActive
            ? 'Daily Quran Wird'
            : 'Set up a daily reading plan';
        final subtitle = !state.isActive
            ? context.tr(
                'Choose how many Quran pages to read each day. Your plan is saved on this device.',
              )
            : state.isComplete
            ? context.tr('Your Quran completion plan is complete.')
            : context.isArabic
            ? 'الصفحات ${state.todayStartPage}–${state.todayEndPage}  •  ${state.pagesPerDay} صفحات يوميًا'
            : 'Pages ${state.todayStartPage}–${state.todayEndPage}  •  ${state.pagesPerDay} per day';

        return Padding(
          padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 4.h),
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(14.r),
            child: InkWell(
              borderRadius: BorderRadius.circular(14.r),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const QuranWirdScreen(),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          color: Theme.of(context).primaryColor,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LocalizedText(
                                title,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              SizedBox(height: 3.h),
                              LocalizedText(
                                subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: Theme.of(context).hintColor,
                        ),
                      ],
                    ),
                    if (state.isActive) ...[
                      SizedBox(height: 8.h),
                      LinearProgressIndicator(
                        value: state.progress,
                        minHeight: 4.h,
                        borderRadius: BorderRadius.circular(99.r),
                      ),
                    ],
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
