import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran/quran.dart' as quran_pkg;

import '../../../core/design/app_design_system.dart';
import '../../../core/design/motivational_celebration.dart';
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

String _toArabicDigits(int number) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return number
      .toString()
      .split('')
      .map((ch) => digits[int.parse(ch)])
      .join();
}

Widget _buildMushafSurahHeader(int surahNumber) => Builder(
  builder: (context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final headerWidth = (screenWidth - 36).clamp(240.0, 420.0);
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: SizedBox(
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              'assets/brand/mushaf_surah_banner.png',
              width: headerWidth,
              fit: BoxFit.contain,
            ),
            Text(
              'سُورَةُ ${quran_pkg.getSurahNameArabic(surahNumber)}',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontFamily: 'Uthman',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF433C32),
              ),
            ),
          ],
        ),
      ),
    );
  },
);

class _UthmaniAyahMarker extends StatelessWidget {
  const _UthmaniAyahMarker({required this.verseNumber});

  final int verseNumber;

  @override
  Widget build(BuildContext context) {
    final digits = _toArabicDigits(verseNumber);
    final size = verseNumber >= 100 ? 31.0 : 27.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: const _AyahRosettePainter(),
          child: Center(
            child: Text(
              digits,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'Uthman',
                fontSize: verseNumber >= 100 ? 11.5 : 13,
                fontWeight: FontWeight.w700,
                height: 1.0,
                color: const Color(0xFF2D4A22),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AyahRosettePainter extends CustomPainter {
  const _AyahRosettePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.46;
    final innerR = size.width * 0.34;

    final fillPaint = Paint()
      ..color = const Color(0xFF618750).withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = const Color(0xFF618750)
      ..strokeWidth = 1.25
      ..style = PaintingStyle.stroke;

    // 8-point Uthmani rosette border
    final rect = Rect.fromCircle(center: center, radius: outerR * 0.86);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawRect(rect.shift(-center), fillPaint);
    canvas.drawRect(rect.shift(-center), strokePaint);
    canvas.rotate(0.7853981633974483); // 45 degrees
    canvas.drawRect(rect.shift(-center), fillPaint);
    canvas.drawRect(rect.shift(-center), strokePaint);
    canvas.restore();

    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..color = _mushafCream
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..color = const Color(0xFF618750).withValues(alpha: 0.55)
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OfflineUthmaniMushafPage extends StatelessWidget {
  const _OfflineUthmaniMushafPage({
    required this.pageNumber,
    required this.isPageActive,
    required this.activeInfo,
    required this.onTapVerse,
  });

  final int pageNumber;
  final bool isPageActive;
  final ({int surah, int verse, String surahName})? activeInfo;
  final void Function(int surah, int verse) onTapVerse;

  @override
  Widget build(BuildContext context) {
    final ranges = quran_pkg.getPageData(pageNumber);
    final isOpeningPage = pageNumber == 1 || pageNumber == 2;
    final spans = <InlineSpan>[];

    for (final range in ranges) {
      final surah = int.parse(range['surah'].toString());
      final start = int.parse(range['start'].toString());
      final end = int.parse(range['end'].toString());

      for (var v = start; v <= end; v++) {
        if (v == 1) {
          spans.add(WidgetSpan(child: _buildMushafSurahHeader(surah)));
          if (pageNumber != 1 && pageNumber != 187) {
            spans.add(
              const TextSpan(
                text: '${quran_pkg.basmala}\n',
                style: TextStyle(
                  fontFamily: 'Uthman',
                  fontSize: 21,
                  height: 1.9,
                  color: Color(0xFF17130F),
                ),
              ),
            );
          }
        }

        final isActiveAyah =
            isPageActive &&
            activeInfo?.surah == surah &&
            activeInfo?.verse == v;
        final bgColor = isActiveAyah
            ? AppColors.emerald.withValues(alpha: 0.22)
            : null;
        var verseText = quran_pkg.getVerse(
          surah,
          v,
          verseEndSymbol: false,
        );
        if (v == 1 && surah != 1 && surah != 9) {
          verseText = verseText
              .replaceFirst(quran_pkg.basmala, '')
              .trimLeft();
        }

        spans.add(
          TextSpan(
            text: verseText,
            recognizer: TapGestureRecognizer()
              ..onTap = () => onTapVerse(surah, v),
            style: TextStyle(
              backgroundColor: bgColor,
            ),
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: GestureDetector(
                  onTap: () => onTapVerse(surah, v),
                  child: _UthmaniAyahMarker(verseNumber: v),
                ),
              ),
              const TextSpan(text: ' '),
            ],
          ),
        );
      }
    }

    return Container(
      color: _mushafCream,
      padding: EdgeInsets.symmetric(
        horizontal: 14.w,
        vertical: isOpeningPage ? 16.h : 8.h,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: SizedBox(
              width: constraints.maxWidth,
              child: Text.rich(
                TextSpan(children: spans),
                locale: const Locale('ar'),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Uthman',
                  fontSize: isOpeningPage ? 24.sp : 20.5.sp,
                  height: isOpeningPage ? 2.0 : 1.85,
                  color: const Color(0xFF17130F),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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

  bool _celebratedWirdEnd = false;
  final Set<int> _celebratedReadingMilestones = {};

  int _juzForPage(int page) {
    final ranges = quran_pkg.getPageData(page);
    if (ranges.isEmpty) return 1;
    final first = ranges.first;
    return quran_pkg.getJuzNumber(
      first['surah'] as int,
      first['start'] as int,
    );
  }

  void _maybeCelebrateReadingProgress(int previousPage, int page) {
    if (page <= previousPage) return;
    final prevJuz = _juzForPage(previousPage);
    final currJuz = _juzForPage(page);
    if (currJuz > prevJuz &&
        _celebratedReadingMilestones.add(1000 + prevJuz)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        MotivationalCelebration.show(
          context,
          titleAr: 'ما شاء الله! أتممت الجزء $prevJuz',
          titleEn: 'MashaAllah! Juz $prevJuz Completed',
          messageAr:
              'هنيئاً لك إتمام جزء كامل من كتاب الله، واصل التلاوة بارك الله فيك!',
          messageEn:
              'You completed a full Juz of the Quran. Keep going!',
          points: 25,
          icon: Icons.auto_awesome_rounded,
        );
      });
      return;
    }
    final prevHizb = ((previousPage - 2).clamp(0, 604)) ~/ 10;
    final currHizb = ((page - 2).clamp(0, 604)) ~/ 10;
    if (currHizb > prevHizb &&
        _celebratedReadingMilestones.add(currHizb)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        MotivationalCelebration.show(
          context,
          titleAr: 'أحسنت! أتممت حزباً من القرآن',
          titleEn: 'Well done! Hizb Completed',
          messageAr:
              'خطوة مباركة في تلاوتك اليومية، زادك الله نوراً وتوفيقاً!',
          messageEn:
              'A blessed milestone in your daily reading. Keep it up!',
          points: 15,
          icon: Icons.menu_book_rounded,
        );
      });
    }
  }

  void _maybeCelebrateWirdEnd(int page) {
    if (!widget.isWird || page < widget.endPage || _celebratedWirdEnd) return;
    _celebratedWirdEnd = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      MotivationalCelebration.show(
        context,
        titleAr: 'وصلت لآخر صفحة في الورد!',
        titleEn: 'Reached the end of your Wird!',
        messageAr:
            'ما شاء الله! أنهيت قراءة صفحات وردك اليومي، تقبل الله منك.',
        messageEn:
            'MashaAllah! You reached the last page of today\'s Wird.',
        points: 20,
        icon: Icons.menu_book_rounded,
      );
    });
  }

  void _onPageChanged(int index) {
    final previousPage = _currentPage;
    final page = widget.startPage + index;
    unawaited(WorshipAutoTracker.recordQuranPage(page));
    if (_autoAdvancingPage) {
      _autoAdvancingPage = false;
      setState(() => _currentPage = page);
      widget.onPageChanged?.call(page);
      _maybeCelebrateWirdEnd(page);
      _maybeCelebrateReadingProgress(previousPage, page);
      return;
    }
    if (_activeAudioPage != null && _activeAudioPage != page) {
      context.read<QuranAudioBloc>().add(const StopAudio());
      _activeAudioPage = null;
    }
    setState(() => _currentPage = page);
    widget.onPageChanged?.call(page);
    _maybeCelebrateWirdEnd(page);
    _maybeCelebrateReadingProgress(previousPage, page);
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
            final juzNumber = _juzForPage(_currentPage);
            final juzLabel = context.isArabic
                ? 'الجزء $juzNumber'
                : 'Juz $juzNumber';
            final pageInfo = ayahs == null || ayahs.isEmpty
                ? (context.isArabic
                      ? '$juzLabel • صفحة $_currentPage'
                      : '$juzLabel • Page $_currentPage')
                : context.isArabic
                ? '$juzLabel • ${ayahs.first.surahName} • صفحة $_currentPage'
                : '$juzLabel • ${ayahs.first.surahName} • Page $_currentPage';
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
                        size: 28.sp,
                      ),
              );
            },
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
          if (!widget.isWird)
            PopupMenuButton<String>(
              tooltip: context.tr('Reading actions'),
              onSelected: (action) {
                switch (action) {
                  case 'wird':
                    _openDailyWird();
                  case 'search':
                    _openAyahSearch();
                  case 'bookmark':
                    unawaited(_bookmarkCurrentAyah());
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'wird',
                  child: const LocalizedText('Daily Quran Wird'),
                ),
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
                    duration: AppMotion.effective(
                      context,
                      AppMotion.expandable,
                    ),
                    curve: AppMotion.curve,
                    child: isPageActive
                        ? Container(
                            margin: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 4.h),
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

                                return _OfflineUthmaniMushafPage(
                                  pageNumber: page,
                                  isPageActive: isPageActive,
                                  activeInfo: activeInfo,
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
