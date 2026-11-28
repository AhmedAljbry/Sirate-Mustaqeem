import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/quran.dart' as quran_pkg;

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/model/juz.dart';
import '../bloc/selected_juz/selected_juz_bloc.dart';
import '../cubit/quran_cubit.dart';
import '../cubit/quran_reading_cubit.dart';
import '../screen/selected_quran_screen.dart';

const _juzStartVerses = <List<int>>[
  [1, 1],
  [2, 142],
  [2, 253],
  [3, 93],
  [4, 24],
  [4, 148],
  [5, 82],
  [6, 111],
  [7, 88],
  [8, 41],
  [9, 93],
  [11, 6],
  [12, 53],
  [15, 1],
  [17, 1],
  [18, 75],
  [21, 1],
  [23, 1],
  [25, 21],
  [27, 56],
  [29, 46],
  [33, 31],
  [36, 28],
  [39, 32],
  [41, 47],
  [46, 1],
  [51, 31],
  [58, 1],
  [67, 1],
  [78, 1],
];

class JuzCard extends StatelessWidget {
  const JuzCard(this.juzs, this.index, {this.onOpenPageRange});

  final Juzs juzs;
  final int index;
  final void Function(int startPage, int endPage)? onOpenPageRange;

  @override
  Widget build(BuildContext context) {
    final bool fromNav = context.read<QuranCubit>().state.fromNav;
    QuranReadingCubit? readingCubit;
    try {
      readingCubit = context.read<QuranReadingCubit>();
    } catch (_) {
      readingCubit = null;
    }

    final juz = juzs.juzs[index];
    final startVerse = _juzStartVerses[juz.id - 1];
    final page = quran_pkg.getPageNumber(startVerse[0], startVerse[1]);
    final endPage = juz.id < _juzStartVerses.length
        ? quran_pkg.getPageNumber(
                _juzStartVerses[juz.id][0],
                _juzStartVerses[juz.id][1],
              ) -
              1
        : quran_pkg.totalPagesCount;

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
                create: (_) => SelectedJuzBloc(juzs, index),
                child: BlocProvider(
                  create: (_) => QuranCubit(fromNav),
                  child: readingCubit != null
                      ? BlocProvider.value(
                          value: readingCubit,
                          child: const SelectedQuranScreen(surah: false),
                        )
                      : BlocProvider(
                          create: (_) => QuranReadingCubit(),
                          child: const SelectedQuranScreen(surah: false),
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
                  '${juz.id}',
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
                  context.isArabic ? juz.arabicName : juz.englishName,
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
