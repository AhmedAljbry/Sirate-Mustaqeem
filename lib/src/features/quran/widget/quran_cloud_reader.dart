import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran/quran.dart' as quran_pkg;

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/quran/quran_bloc.dart';
import '../../../core/util/bloc/quran_audio/quran_audio_bloc.dart';
import '../../../core/util/model/quran.dart';
import '../bloc/quran_theme/quran_theme_bloc.dart';
import '../controller/quran_controller.dart';
import '../data/alquran_cloud_repository.dart';

enum QuranCloudContentType { surah, juz }

class QuranCloudReader extends StatefulWidget {
  const QuranCloudReader({
    super.key,
    required this.contentType,
    required this.contentNumber,
    required this.onLastAyahChanged,
    required this.onUseOffline,
    this.initialAyahNumber,
  });

  final QuranCloudContentType contentType;
  final int contentNumber;
  final int? initialAyahNumber;
  final ValueChanged<int> onLastAyahChanged;
  final VoidCallback onUseOffline;

  @override
  State<QuranCloudReader> createState() => _QuranCloudReaderState();
}

class _QuranCloudReaderState extends State<QuranCloudReader> {
  final AlQuranCloudRepository _repository = AlQuranCloudRepository.instance;
  late final ScrollController _scrollController;
  late Future<List<QuranCloudAyah>> _contentFuture;
  final Map<int, GlobalKey> _ayahKeys = {};
  List<QuranCloudAyah> _ayahs = const [];
  bool _didScrollToInitialAyah = false;
  bool _loadingPlaylist = false;
  Axis _scrollDirection = Axis.vertical;
  String? _activePlaylistKey;
  int? _lastSavedAyah;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _contentFuture = _loadContent();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<List<QuranCloudAyah>> _loadContent() {
    return widget.contentType == QuranCloudContentType.surah
        ? _repository.getSurahText(widget.contentNumber)
        : _repository.getJuzText(widget.contentNumber);
  }

  Future<void> _toggleFullAudio(QuranThemeState themeState) async {
    final audioBloc = context.read<QuranAudioBloc>();
    final audioState = audioBloc.state;
    final playlistKey = '${widget.contentType.name}:${widget.contentNumber}';
    if (audioState.mode == QuranAudioMode.playlist &&
        audioState.isActive &&
        _activePlaylistKey == playlistKey) {
      audioBloc.add(const TogglePlayPause());
      return;
    }

    setState(() => _loadingPlaylist = true);
    try {
      final audioAyahs = widget.contentType == QuranCloudContentType.surah
          ? await _repository.getSurahAudio(
              surahNumber: widget.contentNumber,
              edition: themeState.audioEdition,
            )
          : await _repository.getJuzAudio(
              juzNumber: widget.contentNumber,
              edition: themeState.audioEdition,
            );
      final playable = audioAyahs
          .where(
            (ayah) =>
                ayah.audioUrl != null && ayah.audioUrl!.startsWith('https://'),
          )
          .toList(growable: false);
      if (playable.isEmpty) {
        throw const FormatException('Audio is unavailable for this selection.');
      }

      _activePlaylistKey = playlistKey;
      audioBloc.add(
        PlayAudioPlaylist(
          surahId: playable.first.surahNumber,
          ayatIds: playable.map((ayah) => ayah.number).toList(),
          audioUrls: playable.map((ayah) => ayah.audioUrl!).toList(),
          mode: QuranAudioMode.playlist,
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: LocalizedText('Could not load audio for this selection.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingPlaylist = false);
    }
  }

  void _scheduleInitialAyahScroll() {
    final targetNumber = widget.initialAyahNumber;
    if (_didScrollToInitialAyah || targetNumber == null || _ayahs.isEmpty) {
      return;
    }
    final targetIndex = _ayahs.indexWhere(
      (ayah) => ayah.number == targetNumber,
    );
    if (targetIndex < 0) return;

    _didScrollToInitialAyah = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_scrollToAyah(targetIndex, targetNumber));
    });
  }

  Future<void> _scrollToAyah(int targetIndex, int targetNumber) async {
    if (!mounted || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    final step = _scrollDirection == Axis.horizontal
        ? MediaQuery.sizeOf(context).width
        : 190.0;
    final estimate = targetIndex * step;
    _scrollController.jumpTo(
      estimate
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble(),
    );

    for (var attempt = 0; attempt < 24; attempt++) {
      if (!mounted || !_scrollController.hasClients) return;
      final targetContext = _ayahKeys[targetNumber]?.currentContext;
      if (targetContext != null) {
        await Scrollable.ensureVisible(
          targetContext,
          alignment: 0.08,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
        widget.onLastAyahChanged(targetNumber);
        _lastSavedAyah = targetNumber;
        return;
      }

      final visibleIndexes = <int>[];
      for (var index = 0; index < _ayahs.length; index++) {
        if (_ayahKeys[_ayahs[index].number]?.currentContext != null) {
          visibleIndexes.add(index);
        }
      }
      if (visibleIndexes.isNotEmpty) {
        final first = visibleIndexes.first;
        final last = visibleIndexes.last;
        final viewport = _scrollController.position.viewportDimension;
        if (targetIndex < first) {
          _scrollController.jumpTo(
            (_scrollController.offset - viewport * 0.8)
                .clamp(position.minScrollExtent, position.maxScrollExtent)
                .toDouble(),
          );
        } else if (targetIndex > last) {
          _scrollController.jumpTo(
            (_scrollController.offset + viewport * 0.8)
                .clamp(position.minScrollExtent, position.maxScrollExtent)
                .toDouble(),
          );
        }
      }
      await Future<void>.delayed(const Duration(milliseconds: 24));
    }
  }

  void _saveVisibleAyah() {
    for (final ayah in _ayahs) {
      if (_ayahKeys[ayah.number]?.currentContext != null &&
          _lastSavedAyah != ayah.number) {
        _lastSavedAyah = ayah.number;
        widget.onLastAyahChanged(ayah.number);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<QuranCloudAyah>>(
      future: _contentFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || snapshot.data == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LocalizedText(
                  'Unable to load Quran text from AlQuran Cloud.',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12.h),
                FilledButton.icon(
                  onPressed: () =>
                      setState(() => _contentFuture = _loadContent()),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const LocalizedText('Retry'),
                ),
                TextButton.icon(
                  onPressed: widget.onUseOffline,
                  icon: const Icon(Icons.download_done_rounded),
                  label: const LocalizedText('Use offline Quran'),
                ),
              ],
            ),
          );
        }

        _ayahs = snapshot.data!;
        for (final ayah in _ayahs) {
          _ayahKeys.putIfAbsent(ayah.number, GlobalKey.new);
        }
        _scheduleInitialAyahScroll();

        return BlocBuilder<QuranThemeBloc, QuranThemeState>(
          builder: (context, themeState) {
            _scrollDirection =
                themeState.quranType == 'QCF' &&
                    themeState.qcfScrollDirection == 'Horizontal'
                ? Axis.horizontal
                : Axis.vertical;
            final localQurans = context.watch<QuranBloc>().state.qurans.qurans;
            final localByNumber = {
              for (final quran in localQurans) quran.ayatId: quran,
            };

            return BlocListener<QuranAudioBloc, QuranAudioState>(
              listenWhen: (previous, current) =>
                  current.isActive &&
                  current.currentAyatId != null &&
                  previous.currentAyatId != current.currentAyatId,
              listener: (context, audioState) {
                final targetNumber = audioState.currentAyatId!;
                final targetIndex = _ayahs.indexWhere(
                  (ayah) => ayah.number == targetNumber,
                );
                if (targetIndex >= 0) {
                  unawaited(_scrollToAyah(targetIndex, targetNumber));
                }
              },
              child: Column(
                children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 4.h),
                  child: SizedBox(
                    width: double.infinity,
                    child: BlocBuilder<QuranAudioBloc, QuranAudioState>(
                      builder: (context, audioState) {
                        final playlistKey =
                            '${widget.contentType.name}:${widget.contentNumber}';
                        final isCurrent =
                            audioState.mode == QuranAudioMode.playlist &&
                            audioState.isActive &&
                            _activePlaylistKey == playlistKey;
                        return FilledButton.icon(
                          onPressed: _loadingPlaylist
                              ? null
                              : () => _toggleFullAudio(themeState),
                          icon: _loadingPlaylist
                              ? SizedBox(
                                  width: 18.w,
                                  height: 18.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  isCurrent &&
                                          audioState.status ==
                                              QuranAudioStatus.playing
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                          label: LocalizedText(
                            context.tr(
                              widget.contentType == QuranCloudContentType.surah
                                  ? 'Play full Surah'
                                  : 'Play full Juz',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: NotificationListener<ScrollEndNotification>(
                    onNotification: (_) {
                      _saveVisibleAyah();
                      return false;
                    },
                    child: ListView.builder(
                      controller: _scrollController,
                      scrollDirection: _scrollDirection,
                      padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 28.h),
                      itemCount: _ayahs.length,
                      itemBuilder: (context, index) {
                        final ayah = _ayahs[index];
                        final localAyah = localByNumber[ayah.number];
                        final isNewSurah =
                            index == 0 ||
                            _ayahs[index - 1].surahNumber != ayah.surahNumber;
                        final key = _ayahKeys.putIfAbsent(
                          ayah.number,
                          GlobalKey.new,
                        );

                        final card = QuranCloudAyahCard(
                          key: key,
                          ayah: ayah,
                          localAyah: localAyah,
                          showSurahHeading: isNewSurah,
                          showTranslation: themeState.showTranslation,
                          translationMode: themeState.translationMode,
                          quranType: themeState.quranType,
                          quranFontFamily: themeState.quranFontFamily,
                          quranFontSize: themeState.quranFontSize,
                          translationFontFamily:
                              themeState.translationFontFamily,
                          translationFontSize: themeState.translationFontSize,
                        );
                        return _scrollDirection == Axis.horizontal
                            ? SizedBox(width: 1.sw, child: card)
                            : card;
                      },
                    ),
                  ),
                ),
              ],
              ),
            );
          },
        );
      },
    );
  }
}

class QuranCloudAyahCard extends StatelessWidget {
  const QuranCloudAyahCard({
    super.key,
    required this.ayah,
    required this.showSurahHeading,
    required this.showTranslation,
    required this.translationMode,
    required this.quranType,
    required this.quranFontFamily,
    required this.quranFontSize,
    required this.translationFontFamily,
    required this.translationFontSize,
    this.localAyah,
  });

  final QuranCloudAyah ayah;
  final Quran? localAyah;
  final bool showSurahHeading;
  final bool showTranslation;
  final String translationMode;
  final String quranType;
  final String quranFontFamily;
  final double quranFontSize;
  final String translationFontFamily;
  final double translationFontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final audioState = context.watch<QuranAudioBloc>().state;
    final themeState = context.watch<QuranThemeBloc>().state;
    final isCurrentAyah = audioState.currentAyatId == ayah.number;
    final isPlaying =
        isCurrentAyah && audioState.status == QuranAudioStatus.playing;
    final isLoading =
        isCurrentAyah && audioState.status == QuranAudioStatus.loading;
    final translation = localAyah?.getTranslationText(translationMode) ?? '';
    final quranText = quranType == 'QCF'
        ? Text(
            quran_pkg.getVerse(
              ayah.surahNumber,
              ayah.numberInSurah,
              verseEndSymbol: true,
            ),
            textAlign: TextAlign.end,
            textDirection: TextDirection.rtl,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontFamily: 'Uthman',
              fontSize: quranFontSize.sp,
              height: 1.9,
              color: theme.textTheme.displaySmall?.color ?? theme.primaryColor,
            ),
          )
        : LocalizedText(
            ayah.text,
            textAlign: TextAlign.end,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontFamily: quranFontFamily,
              fontSize: quranFontSize.sp,
              height: 1.9,
            ),
          );
    final translationStyle = translationMode == 'Urdu'
        ? GoogleFonts.notoNastaliqUrdu(
            textStyle: theme.textTheme.bodyLarge?.copyWith(
              fontSize: translationFontSize.sp,
              height: 1.55,
            ),
          )
        : GoogleFonts.getFont(
            translationFontFamily,
            textStyle: theme.textTheme.bodyLarge?.copyWith(
              fontSize: translationFontSize.sp,
              height: 1.55,
            ),
          );

    final isHighlighted = isCurrentAyah && audioState.isActive;
    final primary = AppColors.primaryColor(context);

    return AnimatedContainer(
      duration: AppMotion.effective(context, AppMotion.selection),
      curve: AppMotion.curve,
      margin: EdgeInsets.symmetric(vertical: 6.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: isHighlighted
            ? AppColors.softSurface(context)
            : theme.cardColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isHighlighted
              ? primary
              : theme.primaryColor.withValues(alpha: 0.10),
          width: isHighlighted ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isHighlighted) ...[
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                children: [
                  AppBadgePill(
                    icon: Icons.graphic_eq_rounded,
                    label: context.isArabic
                        ? 'جاري التلاوة • الآية ${ayah.numberInSurah}'
                        : 'Reciting • Ayah ${ayah.numberInSurah}',
                    foregroundColor: Colors.white,
                    backgroundColor: primary,
                  ),
                ],
              ),
            ),
          ],
          if (showSurahHeading) ...[
            Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: LocalizedText(
                ayah.surahName,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          quranText,
          if (showTranslation && translation.isNotEmpty) ...[
            SizedBox(height: 10.h),
            LocalizedText(translation, style: translationStyle),
          ],
          SizedBox(height: 6.h),
          Row(
            children: [
              LocalizedText(
                context.isArabic
                    ? 'الآية ${ayah.numberInSurah}'
                    : 'Ayah ${ayah.numberInSurah}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: context.tr('Listen to this ayah'),
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  context.read<QuranAudioBloc>().add(
                    ToggleAyahPlayPause(
                      ayatId: ayah.number,
                      surahId: ayah.surahNumber,
                      edition: themeState.audioEdition,
                      bitrate: themeState.audioBitrate,
                    ),
                  );
                },
                icon: isLoading
                    ? SizedBox(
                        width: 19.w,
                        height: 19.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        isPlaying
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                        color: theme.primaryColor,
                      ),
              ),
              if (localAyah != null)
                IconButton(
                  tooltip: context.tr(
                    localAyah!.favorite == 1
                        ? 'Remove bookmark'
                        : 'Bookmark ayah',
                  ),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => toggleQuranFavorite(context, localAyah!),
                  icon: Icon(
                    localAyah!.favorite == 1
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: theme.primaryColor,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
