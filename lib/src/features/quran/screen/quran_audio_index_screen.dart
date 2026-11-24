import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qcf_quran/qcf_quran.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/juz/juz_bloc.dart';
import '../../../core/util/bloc/surah/surah_bloc.dart';
import '../../../core/util/model/juz.dart';
import '../../../core/util/model/surah.dart';
import '../../bookmark/screen/bookmark_screen.dart';
import '../bloc/selected_juz/selected_juz_bloc.dart';
import '../bloc/selected_surah/selected_surah_bloc.dart';
import '../cubit/quran_cubit.dart';
import '../cubit/quran_reading_cubit.dart';
import '../cubit/quran_section_cubit.dart';
import 'quran_audio_screen.dart';
import 'quran_page_reader_screen.dart';
import 'quran_search_screen.dart';
import 'selected_quran_screen.dart';

const _indexGreen = Color(0xFF10A65B);
const _indexMint = Color(0xFFD8F1E5);

class QuranAudioIndexScreen extends StatefulWidget {
  const QuranAudioIndexScreen({super.key});

  @override
  State<QuranAudioIndexScreen> createState() => _QuranAudioIndexScreenState();
}

class _QuranAudioIndexScreenState extends State<QuranAudioIndexScreen> {
  late final PageController _pageController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    context.read<SurahBloc>().add(const FetchSurah());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectIndex(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  void _openReciters({int? surahId}) {
    if (surahId != null) {
      context.read<QuranSectionCubit>().selectAudioSurah(surahId);
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const QuranAudioScreen()));
  }

  void _openSearch() {
    final quranCubit = context.read<QuranCubit>();
    final readingCubit = context.read<QuranReadingCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<QuranCubit>.value(value: quranCubit),
            BlocProvider<QuranReadingCubit>.value(value: readingCubit),
          ],
          child: const QuranSearchScreen(),
        ),
      ),
    );
  }

  void _openBookmarks() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const BookmarkScreen()));
  }

  void _openSurah(Surahs surahs, int index, {int? initialAyahId}) {
    final surah = surahs.surahs[index];
    context.read<QuranSectionCubit>().selectAudioSurah(surah.id);
    _openSelectedQuran(
      child: BlocProvider<SelectedSurahBloc>(
        create: (_) => SelectedSurahBloc(surahs, index),
        child: SelectedQuranScreen(surah: true, initialAyatId: initialAyahId),
      ),
    );
  }

  void _openJuz(Juzs juzs, int index, {int? initialAyahId}) {
    _openSelectedQuran(
      child: BlocProvider<SelectedJuzBloc>(
        create: (_) => SelectedJuzBloc(juzs, index),
        child: SelectedQuranScreen(surah: false, initialAyatId: initialAyahId),
      ),
    );
  }

  void _openSelectedQuran({required Widget child}) {
    final quranCubit = context.read<QuranCubit>();
    final readingCubit = context.read<QuranReadingCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<QuranCubit>.value(value: quranCubit),
            BlocProvider<QuranReadingCubit>.value(value: readingCubit),
          ],
          child: child,
        ),
      ),
    );
  }

  void _continueReading(
    BuildContext context,
    QuranReadingState reading,
    Surahs surahs,
    Juzs juzs,
  ) {
    if (reading.lastMode == 'surah' && reading.lastSurahId != null) {
      final index = surahs.surahs.indexWhere(
        (surah) => surah.id == reading.lastSurahId,
      );
      if (index >= 0) {
        _openSurah(surahs, index, initialAyahId: reading.lastAyatId);
        return;
      }
    }

    if (reading.lastMode == 'juz' && reading.lastJuzId != null) {
      final index = juzs.juzs.indexWhere((juz) => juz.id == reading.lastJuzId);
      if (index >= 0) {
        _openJuz(juzs, index, initialAyahId: reading.lastAyatId);
        return;
      }
    }

    final page = reading.bookmarkedPage ?? reading.lastPage;
    if (page == null) return;
    final quranCubit = context.read<QuranCubit>();
    final readingCubit = context.read<QuranReadingCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<QuranCubit>.value(value: quranCubit),
            BlocProvider<QuranReadingCubit>.value(value: readingCubit),
          ],
          child: QuranPageReaderScreen(
            startPage: 1,
            endPage: totalPagesCount,
            initialPage: page,
            isWird: false,
            onPageChanged: (current) =>
                readingCubit.savePageReading(page: current),
          ),
        ),
      ),
    );
  }

  String _continueLabel(
    BuildContext context,
    QuranReadingState reading,
    Surahs surahs,
    Juzs juzs,
  ) {
    if (reading.lastMode == 'surah' && reading.lastSurahId != null) {
      final surah = surahs.surahs.cast<Surah?>().firstWhere(
        (item) => item?.id == reading.lastSurahId,
        orElse: () => null,
      );
      if (surah != null) {
        return context.isArabic
            ? 'متابعة قراءة سورة ${surah.nameAr}'
            : 'Continue Reading Surah ${surah.nameEn}';
      }
    }

    if (reading.lastMode == 'juz' && reading.lastJuzId != null) {
      final juz = juzs.juzs.cast<Juz?>().firstWhere(
        (item) => item?.id == reading.lastJuzId,
        orElse: () => null,
      );
      if (juz != null) {
        return context.isArabic
            ? 'متابعة قراءة الجزء ${juz.id}'
            : 'Continue Reading ${juz.englishName}';
      }
    }

    final page = reading.bookmarkedPage ?? reading.lastPage;
    return page == null
        ? context.tr('Continue reading')
        : context.isArabic
        ? 'متابعة القراءة من صفحة $page'
        : 'Continue reading page $page';
  }

  @override
  Widget build(BuildContext context) {
    final reading = context.watch<QuranReadingCubit>().state;
    final surahs = context.watch<SurahBloc>().state.surahs;
    final juzs = context.watch<JuzBloc>().state.juzs;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF171717),
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.white,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        title: const LocalizedText(
          'Al-Quran',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
        ),
        actions: [
          IconButton(
            tooltip: context.tr('Bookmark'),
            onPressed: _openBookmarks,
            icon: const Icon(Icons.bookmark_border_rounded),
          ),
          IconButton(
            tooltip: context.tr('Search Quran'),
            onPressed: _openSearch,
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: context.tr('Audio reciter'),
            onPressed: () => _openReciters(),
            icon: const Icon(Icons.record_voice_over_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 8.h),
            _AudioIndexTabs(
              selectedIndex: _selectedIndex,
              onSelected: _selectIndex,
            ),
            if (reading.hasLastReading)
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
                child: Material(
                  color: _indexMint,
                  borderRadius: BorderRadius.circular(15.r),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15.r),
                    onTap: () =>
                        _continueReading(context, reading, surahs, juzs),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 18.h,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _continueLabel(context, reading, surahs, juzs),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _indexGreen,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: _indexGreen,
                            size: 28.sp,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) =>
                    setState(() => _selectedIndex = index),
                children: [
                  ListView.builder(
                    itemCount: surahs.surahs.length,
                    itemBuilder: (context, index) => _AudioSurahTile(
                      surah: surahs.surahs[index],
                      onTap: () => _openSurah(surahs, index),
                    ),
                  ),
                  ListView.builder(
                    itemCount: juzs.juzs.length,
                    itemBuilder: (context, index) => _AudioJuzTile(
                      juz: juzs.juzs[index],
                      onTap: () => _openJuz(juzs, index),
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

class _AudioIndexTabs extends StatelessWidget {
  const _AudioIndexTabs({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54.h,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EAF0),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          _AudioIndexTab(
            title: context.tr('Surah'),
            selected: selectedIndex == 0,
            onTap: () => onSelected(0),
          ),
          _AudioIndexTab(
            title: context.tr('Juz'),
            selected: selectedIndex == 1,
            onTap: () => onSelected(1),
          ),
        ],
      ),
    );
  }
}

class _AudioIndexTab extends StatelessWidget {
  const _AudioIndexTab({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? _indexGreen : Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: onTap,
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AudioSurahTile extends StatelessWidget {
  const _AudioSurahTile({required this.surah, required this.onTap});

  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final place = context.isArabic
        ? (surah.place == 'Madina' ? 'مدنية' : 'مكية')
        : surah.place;
    final metadata = context.isArabic
        ? '$place • ${surah.ayats} آية'
        : '$place - ${surah.ayats} ayat';

    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 82.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: const Color(0xFFE6E7EB), width: 1.h),
            ),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                Container(
                  width: 48.w,
                  height: 48.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _indexMint,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    '${surah.id}',
                    style: TextStyle(
                      color: _indexGreen,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: context.isArabic
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.isArabic ? surah.nameAr : surah.nameEn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: context.isArabic
                            ? TextAlign.right
                            : TextAlign.left,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        metadata,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: context.isArabic
                            ? TextAlign.right
                            : TextAlign.left,
                        style: TextStyle(
                          color: const Color(0xFF414141),
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                SizedBox(
                  width: 118.w,
                  child: Text.rich(
                    TextSpan(
                      text: 'surah${surah.id.toString().padLeft(3, '0')}',
                      style: TextStyle(
                        fontFamily: SurahFontHelper.fontFamily,
                        package: 'qcf_quran',
                        fontSize: 28.sp,
                        color: Colors.black,
                      ),
                    ),
                    maxLines: 1,
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.visible,
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AudioJuzTile extends StatelessWidget {
  const _AudioJuzTile({required this.juz, required this.onTap});

  final Juz juz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 82.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: const Color(0xFFE6E7EB), width: 1.h),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _indexMint,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '${juz.id}',
                  style: TextStyle(
                    color: _indexGreen,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: context.isArabic
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.isArabic ? 'الجزء ${juz.id}' : juz.englishName,
                      textAlign: context.isArabic
                          ? TextAlign.right
                          : TextAlign.left,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      juz.arabicName,
                      textDirection: TextDirection.rtl,
                      textAlign: context.isArabic
                          ? TextAlign.right
                          : TextAlign.left,
                      style: TextStyle(
                        color: const Color(0xFF414141),
                        fontFamily: 'Uthman',
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
