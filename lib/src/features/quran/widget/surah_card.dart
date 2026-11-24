import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qcf_quran/qcf_quran.dart';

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
    final page = getPageNumber(surah.id, 1);
    final endPage = getPageNumber(surah.id, getVerseCount(surah.id));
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
                '${surah.id}.',
                style: TextStyle(
                  color: const Color(0xFF3F5E2E),
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: LocalizedText(
                  context.isArabic ? surah.nameAr : surah.nameEn,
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
