import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/quran_audio/quran_audio_bloc.dart';
import '../../../core/util/bloc/surah/surah_bloc.dart';
import '../../../core/util/model/surah.dart';
import '../audio/quran_audio_catalog.dart';
import '../bloc/quran_theme/quran_theme_bloc.dart';
import '../cubit/quran_section_cubit.dart';
import '../data/alquran_cloud_repository.dart';
import 'option_screen.dart';

const _audioGreen = Color(0xFF3D7900);
const _audioCream = Color(0xFFF2F0E7);

class QuranAudioScreen extends StatefulWidget {
  const QuranAudioScreen({super.key});

  @override
  State<QuranAudioScreen> createState() => _QuranAudioScreenState();
}

class _QuranAudioScreenState extends State<QuranAudioScreen> {
  final AlQuranCloudRepository _repository = AlQuranCloudRepository.instance;
  int _selectedSurah = 1;
  bool _loading = false;

  List<QuranAudioEdition> get _fallbackReciters => quranAudios
      .where(
        (reciter) => reciter.language == 'ar' && reciter.type == 'versebyverse',
      )
      .map(
        (reciter) => QuranAudioEdition(
          id: reciter.id,
          name: reciter.name,
          englishName: reciter.englishName,
          language: reciter.language,
          type: reciter.type,
        ),
      )
      .toList(growable: false);

  Future<void> _toggleAudio(String edition) async {
    final audio = context.read<QuranAudioBloc>();
    final audioState = audio.state;
    if (audioState.mode == QuranAudioMode.playlist &&
        audioState.currentSurahId == _selectedSurah &&
        audioState.isActive) {
      audio.add(const TogglePlayPause());
      return;
    }

    setState(() => _loading = true);
    try {
      final ayahs = await _repository.getSurahAudio(
        surahNumber: _selectedSurah,
        edition: edition,
      );
      final playable = ayahs
          .where(
            (ayah) =>
                ayah.audioUrl != null && ayah.audioUrl!.startsWith('https://'),
          )
          .toList(growable: false);
      if (playable.isEmpty) {
        throw const FormatException('Audio is unavailable for this surah.');
      }

      audio.add(
        PlayAudioPlaylist(
          surahId: _selectedSurah,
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
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedSurah = context.read<QuranSectionCubit>().selectedAudioSurahId;
    context.read<SurahBloc>().add(FetchSurah());
  }

  @override
  Widget build(BuildContext context) {
    final surahs = context.watch<SurahBloc>().state.surahs.surahs;
    final themeState = context.watch<QuranThemeBloc>().state;

    return BlocListener<QuranSectionCubit, int>(
      listenWhen: (previous, current) => previous != current && current == 2,
      listener: (context, state) {
        final requestedSurah = context
            .read<QuranSectionCubit>()
            .selectedAudioSurahId;
        if (requestedSurah != _selectedSurah) {
          setState(() => _selectedSurah = requestedSurah);
        }
      },
      child: Scaffold(
        backgroundColor: _audioCream,
        appBar: AppBar(
          backgroundColor: _audioGreen,
          foregroundColor: Colors.white,
          title: const LocalizedText('Quran audio'),
          actions: [
            IconButton(
              tooltip: context.tr('Quran settings'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const OptionScreen()),
              ),
              icon: const Icon(Icons.settings_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: FutureBuilder<List<QuranAudioEdition>>(
            future: _repository.getArabicReciters(),
            builder: (context, snapshot) {
              final reciters = snapshot.data ?? _fallbackReciters;
              if (reciters.isEmpty) {
                return const Center(
                  child: LocalizedText(
                    'Could not load reciters. Using the saved list.',
                  ),
                );
              }

              final selectedEdition =
                  reciters.any(
                    (reciter) => reciter.id == themeState.audioEdition,
                  )
                  ? themeState.audioEdition
                  : reciters.first.id;
              final selectedReciter = reciters.firstWhere(
                (reciter) => reciter.id == selectedEdition,
              );
              final selectedSurah = surahs.where((s) => s.id == _selectedSurah);
              final surah = selectedSurah.isEmpty ? null : selectedSurah.first;

              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: EdgeInsets.all(22.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 12.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 82.w,
                            height: 82.w,
                            decoration: BoxDecoration(
                              color: _audioGreen.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.headphones_rounded,
                              color: _audioGreen,
                              size: 42.sp,
                            ),
                          ),
                          SizedBox(height: 15.h),
                          LocalizedText(
                            'Listen to the Holy Quran',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: const Color(0xFF334A23),
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 7.h),
                          LocalizedText(
                            'Choose a reciter and Surah to start listening.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 22.h),
                    LocalizedText(
                      'Surah',
                      style: TextStyle(
                        color: const Color(0xFF334A23),
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedSurah,
                      isExpanded: true,
                      style: TextStyle(
                        color: const Color(0xFF252525),
                        fontSize: 16.sp,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: (surahs.isEmpty ? const <Surah>[] : surahs)
                          .map(
                            (item) => DropdownMenuItem<int>(
                              value: item.id,
                              child: Text(
                                context.isArabic ? item.nameAr : item.nameEn,
                                style: TextStyle(
                                  color: const Color(0xFF252525),
                                  fontSize: 16.sp,
                                ),
                                textDirection: context.isArabic
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: surahs.isEmpty
                          ? null
                          : (id) {
                              if (id != null)
                                setState(() => _selectedSurah = id);
                              if (id != null) {
                                context
                                    .read<QuranSectionCubit>()
                                    .selectAudioSurah(id);
                              }
                            },
                    ),
                    SizedBox(height: 18.h),
                    LocalizedText(
                      'Audio reciter',
                      style: TextStyle(
                        color: const Color(0xFF334A23),
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    DropdownButtonFormField<String>(
                      initialValue: selectedEdition,
                      isExpanded: true,
                      style: TextStyle(
                        color: const Color(0xFF252525),
                        fontSize: 16.sp,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: reciters
                          .map(
                            (reciter) => DropdownMenuItem<String>(
                              value: reciter.id,
                              child: Text(
                                context.isArabic
                                    ? (reciter.name.isNotEmpty
                                          ? reciter.name
                                          : reciter.englishName)
                                    : (reciter.englishName.isNotEmpty
                                          ? reciter.englishName
                                          : reciter.name),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: const Color(0xFF252525),
                                  fontSize: 16.sp,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (edition) {
                        if (edition != null) {
                          context.read<QuranThemeBloc>().add(
                            SetAudioEdition(edition),
                          );
                        }
                      },
                    ),
                    if (snapshot.hasError)
                      Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: const LocalizedText(
                          'Could not load reciters. Using the saved list.',
                        ),
                      ),
                    SizedBox(height: 24.h),
                    BlocBuilder<QuranAudioBloc, QuranAudioState>(
                      builder: (context, audioState) {
                        final isSelectedSurahPlaying =
                            audioState.mode == QuranAudioMode.playlist &&
                            audioState.currentSurahId == _selectedSurah &&
                            audioState.isActive;
                        final isPlaying =
                            isSelectedSurahPlaying &&
                            audioState.status == QuranAudioStatus.playing;
                        return Container(
                          padding: EdgeInsets.all(18.w),
                          decoration: BoxDecoration(
                            color: _audioGreen,
                            borderRadius: BorderRadius.circular(18.r),
                          ),
                          child: Row(
                            children: [
                              IconButton.filledTonal(
                                onPressed: _loading
                                    ? null
                                    : () => _toggleAudio(selectedEdition),
                                icon: _loading
                                    ? SizedBox(
                                        width: 20.w,
                                        height: 20.w,
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Icon(
                                        isPlaying
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                      ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      surah == null
                                          ? context.tr('Surah')
                                          : (context.isArabic
                                                ? surah.nameAr
                                                : surah.nameEn),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      context.isArabic
                                          ? selectedReciter.name
                                          : selectedReciter.englishName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.82,
                                        ),
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                    if (isSelectedSurahPlaying &&
                                        audioState.currentAyatId != null)
                                      Text(
                                        context.isArabic
                                            ? 'الآية ${audioState.currentAyatId}'
                                            : 'Ayah ${audioState.currentAyatId}',
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.8,
                                          ),
                                          fontSize: 12.sp,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (audioState.isActive)
                                IconButton(
                                  tooltip: context.tr('Stop audio'),
                                  onPressed: () => context
                                      .read<QuranAudioBloc>()
                                      .add(const StopAudio()),
                                  color: Colors.white,
                                  icon: const Icon(Icons.stop_rounded),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
