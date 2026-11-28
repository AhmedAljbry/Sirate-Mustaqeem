import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran/quran.dart' as quran_pkg;

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/model/surah.dart';
import '../bloc/selected_surah/selected_surah_bloc.dart';
import '../cubit/quran_reading_cubit.dart';
import '../cubit/quran_cubit.dart';
import '../screen/selected_quran_screen.dart';

class SurahCard extends StatelessWidget {
  const SurahCard(this.surahs, this.index, {this.onOpenPageRange});

  final Surahs surahs;
  final int index;
  final void Function(int startPage, int endPage)? onOpenPageRange;

  @override
  Widget build(BuildContext context) {
    final fromNav = context.read<QuranCubit>().state.fromNav;
    QuranReadingCubit? readingCubit;
    try {
      readingCubit = context.read<QuranReadingCubit>();
    } catch (_) {
      readingCubit = null;
    }

    final surah = surahs.surahs[index];
    final page = quran_pkg.getPageNumber(surah.id, 1);
    final endPage = quran_pkg.getPageNumber(
      surah.id,
      quran_pkg.getVerseCount(surah.id),
    );
    return Material(
      color: AppColors.surface(context),
      child: InkWell(
        onTap: () {
          if (onOpenPageRange != null) {
            onOpenPageRange!(page, endPage);
            return;
          }
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider(
                create: (_) => SelectedSurahBloc(surahs, index),
                child: BlocProvider(
                  create: (_) => QuranCubit(fromNav),
                  child: readingCubit != null
                      ? BlocProvider.value(
                          value: readingCubit,
                          child: const SelectedQuranScreen(surah: true),
                        )
                      : BlocProvider(
                          create: (_) => QuranReadingCubit(),
                          child: const SelectedQuranScreen(surah: true),
                        ),
                ),
              ),
            ),
          );
        },
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.x4.w,
            vertical: AppSpacing.x3.h,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.border(context), width: 1),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: AppColors.softSurface(context),
                  borderRadius: BorderRadius.circular(AppRadius.small.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${surah.id}',
                  style: AppTypography.tabular(
                    Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.primaryColor(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.x3.w),
              Expanded(
                child: LocalizedText(
                  context.isArabic ? surah.nameAr : surah.nameEn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.text(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.x2.w),
              AppBadgePill(
                label: context.isArabic ? 'صفحة $page' : 'Page $page',
                foregroundColor: AppColors.secondaryText(context),
                backgroundColor: AppColors.softSurface(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
