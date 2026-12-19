import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sirat_e_mustaqeem/src/core/util/svg_color_filter.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/quran/quran_bloc.dart';
import '../../../core/util/model/quran.dart';
import '../../bottom_tab/bloc/tab/tab_bloc.dart';
import '../bloc/quran_theme/quran_theme_bloc.dart';
import '../bloc/selected_juz/selected_juz_bloc.dart';
import '../bloc/selected_surah/selected_surah_bloc.dart';
import '../cubit/quran_reading_cubit.dart';
import '../cubit/quran_section_cubit.dart';
import '../widget/juz_content.dart';
import '../widget/quran_audio_mini_player.dart';
import '../widget/quran_cloud_reader.dart';
import '../widget/surah_content.dart';
import 'option_screen.dart';
import 'quran_audio_screen.dart';
import '../../../core/util/bloc/quran_audio/quran_audio_bloc.dart';
import '../controller/quran_controller.dart';

class SelectedQuranScreen extends StatefulWidget {
  const SelectedQuranScreen({required this.surah, this.initialAyatId});

  final bool surah;
  final int? initialAyatId;

  @override
  State<SelectedQuranScreen> createState() => _SelectedQuranScreenState();
}

class _SelectedQuranScreenState extends State<SelectedQuranScreen> {
  bool _useOfflineReader = false;
  int? _currentAyahId;
  int? _activeInitialAyahId;

  @override
  void initState() {
    super.initState();
    _currentAyahId = widget.initialAyatId;
    _activeInitialAyahId = widget.initialAyatId;
  }

  int? _resolveCurrentAyahId(BuildContext context, List<Quran> qurans) {
    final current = _currentAyahId ?? _activeInitialAyahId;
    if (current != null) return current;

    final selectedId = widget.surah
        ? context.read<SelectedSurahBloc>().state.surah.id
        : context.read<SelectedJuzBloc>().state.juz.id;
    for (final ayah in qurans) {
      if (widget.surah
          ? ayah.surahId == selectedId
          : ayah.paraId == selectedId) {
        return ayah.ayatId;
      }
    }
    return null;
  }

  void _saveReadingPosition() {
    final qurans = context.read<QuranBloc>().state.qurans.qurans;
    final ayahId = _resolveCurrentAyahId(context, qurans);
    if (ayahId == null) return;

    if (widget.surah) {
      context.read<QuranReadingCubit>().saveSurahReading(
        surahId: context.read<SelectedSurahBloc>().state.surah.id,
        ayatId: ayahId,
      );
    } else {
      context.read<QuranReadingCubit>().saveJuzReading(
        juzId: context.read<SelectedJuzBloc>().state.juz.id,
        ayatId: ayahId,
      );
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: const LocalizedText('Reading position saved.')),
    );
  }

  Future<void> _toggleCurrentBookmark() async {
    final qurans = context.read<QuranBloc>().state.qurans.qurans;
    final ayahId = _resolveCurrentAyahId(context, qurans);
    Quran? currentAyah;
    for (final ayah in qurans) {
      if (ayah.ayatId == ayahId) {
        currentAyah = ayah;
        break;
      }
    }
    if (currentAyah == null) return;

    final willBookmark = currentAyah.favorite == 0;
    await toggleQuranFavorite(context, currentAyah);
    if (!mounted) return;
    setState(() => _currentAyahId = ayahId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: LocalizedText(
          willBookmark ? 'Ayah bookmarked.' : 'Bookmark removed.',
        ),
      ),
    );
  }

  void _returnToQuranSection(int sectionIndex) {
    final section = context.read<QuranSectionCubit>();
    if (sectionIndex == 2) section.selectAudioSurah(_currentSurahId());
    section.select(sectionIndex);
    BlocProvider.of<TabBloc>(context).add(SetTab(1));
    Navigator.of(context).popUntil((route) {
      final name = route.settings.name;
      return route.isFirst || name == '/tab' || name == '/quran';
    });
  }

  void _openAudioReciters() {
    context.read<QuranSectionCubit>().selectAudioSurah(_currentSurahId());
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const QuranAudioScreen()));
  }

  void _selectQuranItem(int index) {
    setState(() {
      _currentAyahId = null;
      _activeInitialAyahId = null;
      _useOfflineReader = false;
    });
    context.read<QuranAudioBloc>().add(const StopAudio());
    if (widget.surah) {
      context.read<SelectedSurahBloc>().add(SelectSurah(index));
    } else {
      context.read<SelectedJuzBloc>().add(SelectJuz(index));
    }
  }

  Widget _buildSelectionSwitcher(BuildContext context, int selectedIndex) {
    final totalItems = widget.surah
        ? context.read<SelectedSurahBloc>().surahs.surahs.length
        : context.read<SelectedJuzBloc>().juzs.juzs.length;
    final end = (selectedIndex + 2).clamp(0, totalItems - 1);
    final start = (end - 2).clamp(0, totalItems - 1);
    final indexes = [for (var index = end; index >= start; index--) index];

    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 10.h),
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          for (final index in indexes)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Material(
                  color: index == selectedIndex
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(24.r),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24.r),
                    onTap: index == selectedIndex
                        ? null
                        : () => _selectQuranItem(index),
                    child: SizedBox(
                      height: 42.h,
                      child: Center(
                        child: Text(
                          widget.surah
                              ? _surahLabel(context, index)
                              : _juzLabel(context, index),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 13.sp,
                            fontWeight: index == selectedIndex
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _surahLabel(BuildContext context, int index) {
    final surah = context.read<SelectedSurahBloc>().surahs.surahs[index];
    return context.isArabic ? surah.nameAr : surah.nameEn;
  }

  String _juzLabel(BuildContext context, int index) {
    final juz = context.read<SelectedJuzBloc>().juzs.juzs[index];
    return context.isArabic ? 'الجزء ${juz.id}' : 'Juz ${juz.id}';
  }

  @override
  Widget build(BuildContext context) {
    final selectedSurahState = widget.surah
        ? context.watch<SelectedSurahBloc>().state
        : null;
    final selectedJuzState = widget.surah
        ? null
        : context.watch<SelectedJuzBloc>().state;
    final surahId = selectedSurahState?.surah.id;
    final juzId = selectedJuzState?.juz.id;
    final selectedSurah = widget.surah ? selectedSurahState!.surah : null;
    final selectedJuz = widget.surah ? null : selectedJuzState!.juz;
    final readerTitle = widget.surah
        ? (context.isArabic ? selectedSurah!.nameAr : selectedSurah!.nameEn)
        : (context.isArabic
              ? 'الجزء ${selectedJuz!.id}'
              : selectedJuz!.englishName);
    final readerSubtitle = widget.surah
        ? (context.isArabic ? '' : selectedSurah!.nameAr)
        : selectedJuz!.arabicName;

    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        toolbarHeight: 68.h,
        leading: IconButton(
          onPressed: () {
            BlocProvider.of<QuranAudioBloc>(context).add(const StopAudio());
            Navigator.of(context).pop();
          },
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
        title: Column(
          crossAxisAlignment: context.isArabic
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              readerTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
            ),
            if (readerSubtitle.isNotEmpty)
              Text(
                readerSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.sp, fontFamily: 'Uthman'),
              ),
          ],
        ),
        actions: [
          BlocBuilder<QuranReadingCubit, QuranReadingState>(
            builder: (context, readingState) {
              final currentAyahId = _resolveCurrentAyahId(
                context,
                context.read<QuranBloc>().state.qurans.qurans,
              );
              final isSaved =
                  currentAyahId != null &&
                  readingState.lastAyatId == currentAyahId &&
                  readingState.lastMode == (widget.surah ? 'surah' : 'juz');
              return IconButton(
                tooltip: context.tr('Save position'),
                onPressed: _saveReadingPosition,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_add_outlined,
                  color: Colors.white,
                ),
              );
            },
          ),
          IconButton(
            tooltip: context.tr('Audio reciter'),
            onPressed: _openAudioReciters,
            icon: const Icon(Icons.record_voice_over_rounded),
          ),
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const OptionScreen()),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: SvgPicture.asset(
                'assets/images/navigation_icon/svg/setting_nfill.svg',
                width: 24.w,
                colorFilter: svgColorFilter(Colors.white),
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: context.tr('Reading actions'),
            onSelected: (action) {
              if (action == 'bookmark') {
                unawaited(_toggleCurrentBookmark());
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'bookmark',
                child: const LocalizedText('Mark ayah'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSelectionSwitcher(
            context,
            widget.surah ? selectedSurahState!.index : selectedJuzState!.index,
          ),
          Expanded(
            child: BlocBuilder<QuranThemeBloc, QuranThemeState>(
              builder: (context, themeState) {
                final offlineContent = _buildOfflineReader(
                  context,
                  themeState,
                  surahId,
                  juzId,
                );

                if (_useOfflineReader) {
                  if (!widget.surah || surahId == null) return offlineContent;
                  return Stack(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(bottom: 86.h),
                        child: offlineContent,
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: QuranAudioMiniPlayer(surahId: surahId),
                      ),
                    ],
                  );
                }

                return QuranCloudReader(
                  key: ValueKey(
                    '${widget.surah ? 'surah' : 'juz'}:${widget.surah ? surahId : juzId}',
                  ),
                  contentType: widget.surah
                      ? QuranCloudContentType.surah
                      : QuranCloudContentType.juz,
                  contentNumber: widget.surah ? surahId! : juzId!,
                  initialAyahNumber: _activeInitialAyahId,
                  onLastAyahChanged: (ayahId) {
                    if (_currentAyahId != ayahId && mounted) {
                      setState(() => _currentAyahId = ayahId);
                    }
                    final reading = context.read<QuranReadingCubit>();
                    if (widget.surah) {
                      reading.saveSurahReading(
                        surahId: surahId!,
                        ayatId: ayahId,
                      );
                    } else {
                      reading.saveJuzReading(juzId: juzId!, ayatId: ayahId);
                    }
                  },
                  onUseOffline: () => setState(() => _useOfflineReader = true),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 2,
        onTap: _returnToQuranSection,
        backgroundColor: const Color(0xFF111111),
        selectedItemColor: const Color(0xFF74C934),
        unselectedItemColor: Colors.white,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_rounded),
            label: context.tr('Index'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.menu_book_rounded),
            label: context.tr('Quran'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.headphones_rounded),
            label: context.tr('Quran audio'),
          ),
        ],
      ),
    );
  }

  int _currentSurahId() {
    if (widget.surah) return context.read<SelectedSurahBloc>().state.surah.id;

    final qurans = context.read<QuranBloc>().state.qurans.qurans;
    final ayahId = _resolveCurrentAyahId(context, qurans);
    for (final ayah in qurans) {
      if (ayah.ayatId == ayahId) return ayah.surahId;
    }
    return 1;
  }

  Widget _buildOfflineReader(
    BuildContext context,
    QuranThemeState themeState,
    int? surahId,
    int? juzId,
  ) {
    final axis =
        themeState.quranType == 'QCF' &&
            themeState.qcfScrollDirection == 'Horizontal'
        ? Axis.horizontal
        : Axis.vertical;

    if (widget.surah && surahId != null) {
      return SurahContent(
        scrollDirection: axis,
        initialAyatId: _activeInitialAyahId,
        onLastAyatChanged: (ayatId) => context
            .read<QuranReadingCubit>()
            .saveSurahReading(surahId: surahId, ayatId: ayatId),
      );
    }

    return JuzContent(
      scrollDirection: axis,
      initialAyatId: _activeInitialAyahId,
      onLastAyatChanged: (ayatId) => context
          .read<QuranReadingCubit>()
          .saveJuzReading(juzId: juzId!, ayatId: ayatId),
    );
  }
}
