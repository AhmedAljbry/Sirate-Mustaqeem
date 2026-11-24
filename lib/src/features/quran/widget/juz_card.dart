import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qcf_quran/qcf_quran.dart';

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
    final page = getPageNumber(startVerse[0], startVerse[1]);
    final endPage = juz.id < _juzStartVerses.length
        ? getPageNumber(
                _juzStartVerses[juz.id][0],
                _juzStartVerses[juz.id][1],
              ) -
              1
        : totalPagesCount;

    return Material(
      color: Colors.white,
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
          height: 80.h,
          padding: EdgeInsets.symmetric(horizontal: 28.w),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: const Color(0xFFE0E0E0), width: 1.h),
            ),
          ),
          child: Row(
            children: [
              Text(
                '${juz.id}.',
                style: TextStyle(
                  color: const Color(0xFF3F5E2E),
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: LocalizedText(
                  context.isArabic ? juz.arabicName : juz.englishName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF3F5E2E),
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              LocalizedText(
                context.isArabic ? 'صفحة $page' : 'Page $page',
                style: TextStyle(
                  color: const Color(0xFF888888),
                  fontSize: 18.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
