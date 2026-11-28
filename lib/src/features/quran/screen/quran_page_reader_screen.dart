import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran/quran.dart' as quran_pkg;

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/quran/quran_bloc.dart';
import '../../../core/util/bloc/quran_audio/quran_audio_bloc.dart';
import '../../../core/util/model/quran.dart';
import '../controller/quran_controller.dart';
import '../cubit/quran_cubit.dart';
import '../cubit/quran_reading_cubit.dart';
import '../bloc/quran_theme/quran_theme_bloc.dart';
import '../data/alquran_cloud_repository.dart';
import 'quran_search_screen.dart';
import 'quran_wird_screen.dart';

const _mushafCream = Color(0xFFF9F3E7);

Widget _buildMushafSurahHeader(int surahNumber) => Builder(
  builder: (context) {
    final surahName = quran_pkg.getSurahNameArabic(surahNumber);
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFEEE4CE),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFFC9A96E),
          width: 1.4,
        ),
      ),
      child: Text(
        'سُورَةُ $surahName',
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: 'Uthman',
          fontSize: 22.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF2D4B3E),
        ),
      ),
    );
  },
);

class QuranPageReaderScreen extends StatefulWidget {
  const QuranPageReaderScreen({
    super.key,
    required this.startPage,
    required this.endPage,
    this.initialPage,
    this.isWird = true,
    this.onPageChanged,
  });

  final int startPage;
  final int endPage;
  final int? initialPage;
  final bool isWird;
  final ValueChanged<int>? onPageChanged;

  @override
  State<QuranPageReaderScreen> createState() => _QuranPageReaderScreenState();
}

class _QuranPageReaderScreenState extends State<QuranPageReaderScreen> {
  final AlQuranCloudRepository _repository = AlQuranCloudRepository.instance;
  late final PageController _pageController;
  late int _currentPage;
  int? _activeAudioPage;
  final Map<int, Map<int, ({int surah, int verse, String surahName})>>
  _pageAyahMap = {};
  bool _autoAdvancingPage = false;
  int? _lastTappedSurah;
  int? _lastTappedVerse;
  bool _loadingAudio = false;
  bool _loadingBookmark = false;

  @override
  void initState() {
    super.initState();
    _currentPage = (widget.initialPage ?? widget.startPage)
        .clamp(widget.startPage, widget.endPage)
        .toInt();
    _pageController = PageController(
      initialPage: _currentPage - widget.startPage,
    );
    if (!widget.isWird && widget.onPageChanged != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onPageChanged!.call(_currentPage);
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    final page = widget.startPage + index;
    if (_autoAdvancingPage) {
      _autoAdvancingPage = false;
      setState(() => _currentPage = page);
      widget.onPageChanged?.call(page);
      return;
    }
    if (_activeAudioPage != null && _activeAudioPage != page) {
      context.read<QuranAudioBloc>().add(const StopAudio());
      _activeAudioPage = null;
    }
    setState(() => _currentPage = page);
    widget.onPageChanged?.call(page);
  }

  void _cachePageAyahs(int page, List<QuranCloudAyah> ayahs) {
    _pageAyahMap[page] = {
      for (final a in ayahs)
        a.number: (
          surah: a.surahNumber,
          verse: a.numberInSurah,
          surahName: a.surahName,
        ),
    };
  }

  Future<void> _playPage(int page) async {
    setState(() => _loadingAudio = true);
    try {
      final edition = context.read<QuranThemeBloc>().state.audioEdition;
      final audioAyahs = await _repository.getPageAudio(page, edition);
      final playable = audioAyahs
          .where(
            (ayah) =>
                ayah.audioUrl != null && ayah.audioUrl!.startsWith('https://'),
          )
          .toList(growable: false);
      if (playable.isEmpty) {
        throw const FormatException('Page audio is unavailable.');
      }

      _cachePageAyahs(page, playable);
      _activeAudioPage = page;
      if (!mounted) return;
      context.read<QuranAudioBloc>().add(
        PlayAudioPlaylist(
          surahId: playable.first.surahNumber,
          ayatIds: playable.map((ayah) => ayah.number).toList(),
          audioUrls: playable.map((ayah) => ayah.audioUrl!).toList(),
          mode: QuranAudioMode.page,
        ),
      );
    } catch (_) {
      _repository.clearPageAudioCache(page);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocalizedText('Could not load audio for this page.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingAudio = false);
    }
  }

  Future<void> _togglePageAudio() async {
    final audioState = context.read<QuranAudioBloc>().state;
    if (audioState.mode == QuranAudioMode.page &&
        audioState.isActive &&
        _activeAudioPage == _currentPage) {
      context.read<QuranAudioBloc>().add(const TogglePlayPause());
      return;
    }
    await _playPage(_currentPage);
  }

  Future<void> _playAyahAudio(int surahNumber, int verseNumber) async {
    _lastTappedSurah = surahNumber;
    _lastTappedVerse = verseNumber;
    setState(() => _loadingAudio = true);
    try {
      final edition = context.read<QuranThemeBloc>().state.audioEdition;
      final pageAyahs = await _repository.getPageAudio(_currentPage, edition);
      final playable = pageAyahs
          .where(
            (ayah) =>
                ayah.audioUrl != null && ayah.audioUrl!.startsWith('https://'),
          )
          .toList(growable: false);
      final startIndex = playable.indexWhere(
        (ayah) =>
            ayah.surahNumber == surahNumber &&
            ayah.numberInSurah == verseNumber,
      );
      if (startIndex < 0) {
        throw const FormatException('Ayah audio is unavailable.');
      }
      final queue = playable.sublist(startIndex);
      _cachePageAyahs(_currentPage, playable);
      _activeAudioPage = _currentPage;
      if (!mounted) return;
      context.read<QuranAudioBloc>().add(
        PlayAudioPlaylist(
          surahId: surahNumber,
          ayatIds: queue.map((ayah) => ayah.number).toList(),
          audioUrls: queue.map((ayah) => ayah.audioUrl!).toList(),
          mode: QuranAudioMode.page,
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocalizedText('Could not load audio for this page.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingAudio = false);
    }
  }

  void _openDailyWird() {
    final readingCubit = context.read<QuranReadingCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<QuranReadingCubit>.value(
          value: readingCubit,
          child: const QuranWirdScreen(),
        ),
      ),
    );
  }

  void _openAyahSearch() {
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

  void _togglePageBookmark() {
    final readingCubit = context.read<QuranReadingCubit>();
    readingCubit.togglePageBookmark(page: _currentPage);
    final isSaved = readingCubit.state.bookmarkedPage == _currentPage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: LocalizedText(
          isSaved ? 'Page saved for later.' : 'Page bookmark removed.',
        ),
      ),
    );
  }

  Future<void> _bookmarkCurrentAyah() async {
    if (_loadingBookmark) return;
    setState(() => _loadingBookmark = true);
    try {
      final pageAyahs = await _repository.getPage(_currentPage);
      if (pageAyahs.isEmpty) throw const FormatException('Page has no ayahs.');

      QuranCloudAyah target = pageAyahs.first;
      if (_lastTappedSurah != null && _lastTappedVerse != null) {
        for (final ayah in pageAyahs) {
          if (ayah.surahNumber == _lastTappedSurah &&
              ayah.numberInSurah == _lastTappedVerse) {
            target = ayah;
            break;
          }
        }
      }

      Quran? localAyah;
      for (final ayah in context.read<QuranBloc>().state.qurans.qurans) {
        if (ayah.surahId == target.surahNumber &&
            ayah.ayatNumber == target.numberInSurah) {
          localAyah = ayah;
          break;
        }
      }
      if (localAyah == null) {
        throw const FormatException('Could not match the ayah locally.');
      }

      final willBookmark = localAyah.favorite == 0;
      await toggleQuranFavorite(context, localAyah);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocalizedText(
            willBookmark ? 'Ayah bookmarked.' : 'Bookmark removed.',
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: LocalizedText('Unable to save bookmark.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingBookmark = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageCount = widget.endPage - widget.startPage + 1;
    final pagesRead = (_currentPage - widget.startPage + 1)
        .clamp(0, pageCount)
        .toInt();
    final wirdProgress = pageCount == 0 ? 0.0 : pagesRead / pageCount;
    return Scaffold(
      backgroundColor: _mushafCream,
      appBar: AppBar(
        backgroundColor: _mushafCream,
        titleSpacing: 8.w,
        title: FutureBuilder<List<QuranCloudAyah>>(
          future: _repository.getPage(_currentPage),
          builder: (context, snapshot) {
            final ayahs = snapshot.data;
            final pageInfo = ayahs == null || ayahs.isEmpty
                ? (context.isArabic
                      ? 'صفحة $_currentPage'
                      : 'Page $_currentPage')
                : context.isArabic
                ? '${ayahs.first.surahName} • صفحة $_currentPage'
                : '${ayahs.first.surahName} • Page $_currentPage';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                LocalizedText(
                  widget.isWird ? 'Current Wird' : 'Uthmani Mushaf',
                ),
                Text(
                  '$pageInfo  •  ${context.isArabic ? '$_currentPage من ${widget.endPage}' : '$_currentPage of ${widget.endPage}'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
        actions: [
          if (!widget.isWird)
            PopupMenuButton<String>(
              tooltip: context.tr('Reading actions'),
              onSelected: (action) {
                switch (action) {
                  case 'search':
                    _openAyahSearch();
                  case 'bookmark':
                    unawaited(_bookmarkCurrentAyah());
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'search',
                  child: const LocalizedText('Search Quran'),
                ),
                PopupMenuItem<String>(
                  value: 'bookmark',
                  child: _loadingBookmark
                      ? SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const LocalizedText('Bookmark ayah'),
                ),
              ],
              icon: const Icon(Icons.more_vert_rounded),
            ),
          if (!widget.isWird)
            IconButton(
              tooltip: context.tr('Daily Quran Wird'),
              onPressed: _openDailyWird,
              icon: const Icon(Icons.event_note_rounded),
            ),
          BlocBuilder<QuranReadingCubit, QuranReadingState>(
            builder: (context, readingState) {
              final isSaved = readingState.bookmarkedPage == _currentPage;
              return IconButton(
                tooltip: context.tr(
                  isSaved ? 'Remove page bookmark' : 'Save page for later',
                ),
                onPressed: _togglePageBookmark,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_add_outlined,
                  color: isSaved ? const Color(0xFF3D7900) : null,
                ),
              );
            },
          ),
          BlocBuilder<QuranAudioBloc, QuranAudioState>(
            builder: (context, audioState) {
              final playingThisPage =
                  audioState.mode == QuranAudioMode.page &&
                  audioState.isActive &&
                  _activeAudioPage == _currentPage;
              return IconButton(
                tooltip: context.tr('Listen to this page'),
                onPressed: _loadingAudio ? null : _togglePageAudio,
                icon:
                    _loadingAudio ||
                        (playingThisPage &&
                            audioState.status == QuranAudioStatus.loading)
                    ? SizedBox(
                        width: 22.w,
                        height: 22.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        playingThisPage &&
                                audioState.status == QuranAudioStatus.playing
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                        size: 30.sp,
                      ),
              );
            },
          ),
        ],
      ),
      body: BlocListener<QuranAudioBloc, QuranAudioState>(
        listenWhen: (previous, current) =>
            previous.status == QuranAudioStatus.playing &&
            current.status == QuranAudioStatus.stopped,
        listener: (context, state) async {
          if (_activeAudioPage != _currentPage ||
              _currentPage >= widget.endPage ||
              _loadingAudio) {
            return;
          }
          final nextPage = _currentPage + 1;
          _autoAdvancingPage = true;
          await _pageController.animateToPage(
            nextPage - widget.startPage,
            duration: AppMotion.effective(context, AppMotion.page),
            curve: AppMotion.curve,
          );
          if (!mounted) return;
          await _playPage(nextPage);
        },
        child: SafeArea(
          child: Column(
            children: [
              BlocBuilder<QuranAudioBloc, QuranAudioState>(
                builder: (context, audioState) {
                  final isPageActive =
                      audioState.mode == QuranAudioMode.page &&
                      audioState.isActive &&
                      _activeAudioPage == _currentPage;
                  final currentPageMap = _pageAyahMap[_currentPage];
                  final ayahInfo =
                      isPageActive &&
                          audioState.currentAyatId != null &&
                          currentPageMap != null
                      ? currentPageMap[audioState.currentAyatId!]
                      : null;

                  return AnimatedSize(
                    duration: AppMotion.effective(context, AppMotion.expandable),
                    curve: AppMotion.curve,
                    child: isPageActive
                        ? Container(
                            margin: EdgeInsets.fromLTRB(
                              12.w,
                              6.h,
                              12.w,
                              4.h,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.emerald,
                              borderRadius: BorderRadius.circular(
                                AppRadius.medium.r,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.graphic_eq_rounded,
                                  color: AppColors.darkAccent,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    ayahInfo != null
                                        ? (context.isArabic
                                              ? '${ayahInfo.surahName} • الآية ${ayahInfo.verse}'
                                              : '${ayahInfo.surahName} • Ayah ${ayahInfo.verse}')
                                        : (context.isArabic
                                              ? 'جاري التلاوة المتزامنة...'
                                              : 'Playing page audio...'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: context.tr(
                                    audioState.status ==
                                            QuranAudioStatus.playing
                                        ? 'Pause audio'
                                        : 'Play audio',
                                  ),
                                  onPressed: () => context
                                      .read<QuranAudioBloc>()
                                      .add(const TogglePlayPause()),
                                  icon: Icon(
                                    audioState.status ==
                                            QuranAudioStatus.playing
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    color: Colors.white,
                                    size: 20.sp,
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: context.tr('Stop audio'),
                                  onPressed: () {
                                    _activeAudioPage = null;
                                    context.read<QuranAudioBloc>().add(
                                      const StopAudio(),
                                    );
                                  },
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: Colors.white.withValues(alpha: 0.85),
                                    size: 18.sp,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  );
                },
              ),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: pageCount,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, index) {
                      final page = widget.startPage + index;
                      return Container(
                        color: _mushafCream,
                        margin: EdgeInsets.symmetric(horizontal: 5.w),
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            border: Border(
                              left: BorderSide(
                                color: Color(0xFFCBC4B5),
                                width: 2,
                              ),
                            ),
                          ),
                          child: Material(
                            color: _mushafCream,
                            child: BlocBuilder<QuranAudioBloc, QuranAudioState>(
                              builder: (context, audioState) {
                                final isPageActive =
                                    audioState.mode == QuranAudioMode.page &&
                                    audioState.isActive &&
                                    _activeAudioPage == page;
                                final pageMap = _pageAyahMap[page];
                                final activeInfo =
                                    isPageActive &&
                                        audioState.currentAyatId != null &&
                                        pageMap != null
                                    ? pageMap[audioState.currentAyatId!]
                                    : null;

                                return _MushafPageView(
                                  pageNumber: page,
                                  activeSurah: activeInfo?.surah,
                                  activeVerse: activeInfo?.verse,
                                  onTapVerse: _playAyahAudio,
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            Container(
              color: _mushafCream,
              padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 12.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.isWird) ...[
                    Row(
                      children: [
                        const LocalizedText(
                          'Daily portion progress',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        Text(
                          context.isArabic
                              ? '$pagesRead من $pageCount صفحة'
                              : '$pagesRead of $pageCount pages',
                          style: TextStyle(
                            color: const Color(0xFF49443D),
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 7.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: LinearProgressIndicator(
                        value: wirdProgress,
                        minHeight: 7.h,
                        backgroundColor: const Color(0xFFD9D8D1),
                        color: const Color(0xFF3D7900),
                      ),
                    ),
                  ],
                  Row(
                    children: [
                      IconButton(
                        tooltip: context.isArabic
                            ? 'الصفحة السابقة'
                            : 'Previous page',
                        onPressed: _currentPage > widget.startPage
                            ? () => _pageController.previousPage(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOut,
                              )
                            : null,
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Expanded(
                        child: Text(
                          context.isArabic
                              ? 'صفحة $_currentPage من ${widget.endPage}'
                              : 'Page $_currentPage of ${widget.endPage}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF49443D),
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: context.isArabic
                            ? 'الصفحة التالية'
                            : 'Next page',
                        onPressed: _currentPage < widget.endPage
                            ? () => _pageController.nextPage(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOut,
                              )
                            : null,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                      SizedBox(width: 6.w),
                    ],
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

class _MushafPageView extends StatefulWidget {
  const _MushafPageView({
    required this.pageNumber,
    required this.onTapVerse,
    this.activeSurah,
    this.activeVerse,
  });

  final int pageNumber;
  final int? activeSurah;
  final int? activeVerse;
  final void Function(int surahNumber, int verseNumber) onTapVerse;

  @override
  State<_MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<_MushafPageView> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();

    final segments = quran_pkg.getPageData(widget.pageNumber);
    final children = <Widget>[];

    for (final rawSegment in segments) {
      final segment = Map<String, dynamic>.from(rawSegment as Map);
      final surah = segment['surah'] as int;
      final start = segment['start'] as int;
      final end = segment['end'] as int;

      if (start == 1) {
        children.add(_buildMushafSurahHeader(surah));
        if (surah != 1 && surah != 9) {
          children.add(
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Text(
                quran_pkg.basmala,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Uthman',
                  fontSize: 21.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF17130F),
                ),
              ),
            ),
          );
        }
      }

      final spans = <InlineSpan>[];
      for (var verse = start; verse <= end; verse++) {
        final isActive =
            widget.activeSurah == surah && widget.activeVerse == verse;
        final recognizer = TapGestureRecognizer()
          ..onTap = () => widget.onTapVerse(surah, verse);
        _recognizers.add(recognizer);

        final text = quran_pkg.getVerse(
          surah,
          verse,
          verseEndSymbol: true,
        );
        spans.add(
          TextSpan(
            text: '$text ',
            recognizer: recognizer,
            style: TextStyle(
              fontFamily: 'Uthman',
              fontSize: 23.sp,
              height: 2.05,
              color: const Color(0xFF17130F),
              backgroundColor: isActive
                  ? AppColors.emerald.withValues(alpha: 0.22)
                  : null,
            ),
          ),
        );
      }

      children.add(
        RichText(
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
          text: TextSpan(children: spans),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
