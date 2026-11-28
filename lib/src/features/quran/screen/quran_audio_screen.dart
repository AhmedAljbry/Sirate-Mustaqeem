import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/juz/juz_bloc.dart';
import '../../../core/util/bloc/quran/quran_bloc.dart';
import '../../../core/util/bloc/quran_audio/quran_audio_bloc.dart';
import '../../../core/util/bloc/surah/surah_bloc.dart';
import '../../../core/util/model/quran.dart';
import '../../../core/util/model/surah.dart';
import '../audio/quran_audio_catalog.dart';
import '../bloc/quran_theme/quran_theme_bloc.dart';
import '../cubit/quran_section_cubit.dart';
import '../data/alquran_cloud_repository.dart';
import 'option_screen.dart';

class QuranAudioScreen extends StatefulWidget {
  const QuranAudioScreen({super.key});

  @override
  State<QuranAudioScreen> createState() => _QuranAudioScreenState();
}

class _QuranAudioScreenState extends State<QuranAudioScreen> {
  final AlQuranCloudRepository _repository = AlQuranCloudRepository.instance;
  int _selectedSurah = 1;
  int _selectedJuz = 1;
  bool _playByJuz = false;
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

  bool _isSelectedAudioActive(QuranAudioState state) =>
      state.isActive &&
      (_playByJuz
          ? state.mode == QuranAudioMode.juz &&
                state.currentJuzId == _selectedJuz
          : state.mode == QuranAudioMode.playlist &&
                state.currentSurahId == _selectedSurah);

  Future<void> _toggleAudio(String edition) async {
    final audio = context.read<QuranAudioBloc>();
    if (_isSelectedAudioActive(audio.state)) {
      audio.add(const TogglePlayPause());
      return;
    }

    setState(() => _loading = true);
    try {
      final ayahs = _playByJuz
          ? await _repository.getJuzAudio(
              juzNumber: _selectedJuz,
              edition: edition,
            )
          : await _repository.getSurahAudio(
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
        throw const FormatException('Audio is unavailable for this selection.');
      }

      audio.add(
        PlayAudioPlaylist(
          surahId: playable.first.surahNumber,
          juzId: _playByJuz ? _selectedJuz : null,
          ayatIds: playable.map((ayah) => ayah.number).toList(),
          audioUrls: playable.map((ayah) => ayah.audioUrl!).toList(),
          mode: _playByJuz ? QuranAudioMode.juz : QuranAudioMode.playlist,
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

  Future<void> _openReciterPicker(
    BuildContext context,
    List<QuranAudioEdition> reciters,
    String selectedEdition,
  ) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        var query = '';
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filtered = reciters.where((r) {
              if (query.trim().isEmpty) return true;
              final q = query.trim().toLowerCase();
              return r.name.toLowerCase().contains(q) ||
                  r.englishName.toLowerCase().contains(q);
            }).toList();
            return DraggableScrollableSheet(
              initialChildSize: 0.72,
              minChildSize: 0.45,
              maxChildSize: 0.92,
              expand: false,
              builder: (context, scrollController) => Padding(
                padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LocalizedText(
                      'Choose reciter voice',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: context.tr('Search reciter'),
                        filled: true,
                        fillColor: AppColors.softSurface(context),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (v) => setSheetState(() => query = v),
                    ),
                    SizedBox(height: 10.h),
                    Expanded(
                      child: ListView.separated(
                        controller: scrollController,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => SizedBox(height: 8.h),
                        itemBuilder: (context, index) {
                          final reciter = filtered[index];
                          final isSelected = reciter.id == selectedEdition;
                          return InkWell(
                            onTap: () =>
                                Navigator.of(sheetContext).pop(reciter.id),
                            borderRadius: BorderRadius.circular(
                              AppRadius.medium.r,
                            ),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 12.h,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryColor(
                                        context,
                                      ).withValues(alpha: 0.12)
                                    : AppColors.surface(context),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.medium.r,
                                ),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryColor(context)
                                      : AppColors.border(context),
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: isSelected
                                        ? AppColors.primaryColor(context)
                                        : AppColors.softSurface(context),
                                    child: Icon(
                                      Icons.record_voice_over_rounded,
                                      size: 18,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.primaryColor(context),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          context.isArabic
                                              ? (reciter.name.isNotEmpty
                                                    ? reciter.name
                                                    : reciter.englishName)
                                              : (reciter.englishName.isNotEmpty
                                                    ? reciter.englishName
                                                    : reciter.name),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                fontWeight: isSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                        ),
                                        if (reciter.name.isNotEmpty &&
                                            reciter.englishName.isNotEmpty)
                                          Text(
                                            context.isArabic
                                                ? reciter.englishName
                                                : reciter.name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: AppColors.secondaryText(
                                                    context,
                                                  ),
                                                ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.primaryColor(context),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (picked != null && mounted) {
      if (context.read<QuranAudioBloc>().state.isActive) {
        context.read<QuranAudioBloc>().add(const StopAudio());
      }
      context.read<QuranThemeBloc>().add(SetAudioEdition(picked));
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedSurah = context.read<QuranSectionCubit>().selectedAudioSurahId;
    context.read<SurahBloc>().add(const FetchSurah());
  }

  @override
  Widget build(BuildContext context) {
    final surahs = context.watch<SurahBloc>().state.surahs.surahs;
    final juzs = context.watch<JuzBloc>().state.juzs.juzs;
    final themeState = context.watch<QuranThemeBloc>().state;

    return Scaffold(
      appBar: AppBar(
        title: const LocalizedText('Quran audio player'),
        actions: [
          IconButton(
            tooltip: context.tr('Quran settings'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const OptionScreen()),
            ),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<QuranAudioEdition>>(
          future: _repository.getArabicReciters(),
          builder: (context, snapshot) {
            final reciters = snapshot.data?.isNotEmpty == true
                ? snapshot.data!
                : _fallbackReciters;
            final selectedEdition =
                reciters.any((reciter) => reciter.id == themeState.audioEdition)
                ? themeState.audioEdition
                : reciters.first.id;
            final selectedReciter = reciters.firstWhere(
              (reciter) => reciter.id == selectedEdition,
            );
            final selectedSurah = surahs.cast<Surah?>().firstWhere(
              (surah) => surah?.id == _selectedSurah,
              orElse: () => null,
            );

            return ListView(
              padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
              children: [
                _FieldLabel(label: 'Audio reciter'),
                SizedBox(height: 8.h),
                InkWell(
                  onTap: () =>
                      _openReciterPicker(context, reciters, selectedEdition),
                  borderRadius: BorderRadius.circular(AppRadius.card.r),
                  child: Container(
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: AppColors.surface(context),
                      borderRadius: BorderRadius.circular(AppRadius.card.r),
                      border: Border.all(
                        color: AppColors.primaryColor(
                          context,
                        ).withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44.w,
                          height: 44.w,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor(
                              context,
                            ).withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.record_voice_over_rounded,
                            color: AppColors.primaryColor(context),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.isArabic
                                    ? (selectedReciter.name.isNotEmpty
                                          ? selectedReciter.name
                                          : selectedReciter.englishName)
                                    : (selectedReciter.englishName.isNotEmpty
                                          ? selectedReciter.englishName
                                          : selectedReciter.name),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              SizedBox(height: 2.h),
                              LocalizedText(
                                'Tap to change reciter voice',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.secondaryText(context),
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.swap_horiz_rounded,
                          color: AppColors.primaryColor(context),
                        ),
                      ],
                    ),
                  ),
                ),
                if (snapshot.hasError)
                  Padding(
                    padding: EdgeInsets.only(top: 8.h),
                    child: const LocalizedText(
                      'Could not load reciters. Using the saved list.',
                    ),
                  ),
                SizedBox(height: 22.h),
                _FieldLabel(label: 'Play by'),
                SizedBox(height: 8.h),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: false,
                      icon: Icon(Icons.menu_book_rounded),
                      label: LocalizedText('Surah'),
                    ),
                    ButtonSegment<bool>(
                      value: true,
                      icon: Icon(Icons.view_agenda_outlined),
                      label: LocalizedText('Juz'),
                    ),
                  ],
                  selected: {_playByJuz},
                  onSelectionChanged: (selection) =>
                      setState(() => _playByJuz = selection.first),
                ),
                SizedBox(height: 16.h),
                _FieldLabel(label: _playByJuz ? 'Juz' : 'Surah'),
                SizedBox(height: 8.h),
                if (_playByJuz)
                  DropdownButtonFormField<int>(
                    initialValue: _selectedJuz,
                    isExpanded: true,
                    decoration: _dropdownDecoration(context),
                    items: List<int>.generate(30, (index) => index + 1)
                        .map(
                          (id) => DropdownMenuItem<int>(
                            value: id,
                            child: Text(
                              '${context.tr('Juz')} $id'
                              '${juzs.length >= id ? ' • ${juzs[id - 1].arabicName}' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (id) {
                      if (id != null) setState(() => _selectedJuz = id);
                    },
                  )
                else
                  DropdownButtonFormField<int>(
                    initialValue:
                        surahs.any((surah) => surah.id == _selectedSurah)
                        ? _selectedSurah
                        : (surahs.isEmpty ? null : surahs.first.id),
                    isExpanded: true,
                    decoration: _dropdownDecoration(context),
                    items: surahs
                        .map(
                          (surah) => DropdownMenuItem<int>(
                            value: surah.id,
                            child: Text(
                              context.isArabic ? surah.nameAr : surah.nameEn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                            if (id != null) {
                              setState(() => _selectedSurah = id);
                              context
                                  .read<QuranSectionCubit>()
                                  .selectAudioSurah(id);
                            }
                          },
                  ),
                SizedBox(height: 22.h),
                const _FieldLabel(label: 'Audio player'),
                SizedBox(height: 9.h),
                BlocBuilder<QuranAudioBloc, QuranAudioState>(
                  builder: (context, audioState) {
                    final selectedIsActive = _isSelectedAudioActive(audioState);
                    final isPlaying =
                        selectedIsActive &&
                        audioState.status == QuranAudioStatus.playing;
                    final title = _playByJuz
                        ? '${context.tr('Juz')} $_selectedJuz'
                        : selectedSurah == null
                        ? context.tr('Surah')
                        : context.isArabic
                        ? selectedSurah.nameAr
                        : selectedSurah.nameEn;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor(context),
                            borderRadius: BorderRadius.circular(
                              AppRadius.sheet.r,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 8.h),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    IconButton.filledTonal(
                                      tooltip: context.tr(
                                        isPlaying
                                            ? 'Pause audio'
                                            : 'Play audio',
                                      ),
                                      onPressed: _loading
                                          ? null
                                          : () => _toggleAudio(selectedEdition),
                                      icon: _loading
                                          ? SizedBox(
                                              width: 21.w,
                                              height: 21.w,
                                              child:
                                                  const CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                  ),
                                            )
                                          : Icon(
                                              isPlaying
                                                  ? Icons.pause_rounded
                                                  : Icons.play_arrow_rounded,
                                            ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onPrimary,
                                              fontSize: 17.sp,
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
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onPrimary
                                                  .withValues(alpha: 0.82),
                                              fontSize: 13.sp,
                                            ),
                                          ),
                                          if (selectedIsActive &&
                                              audioState.currentAyatId != null)
                                            Text(
                                              context.isArabic
                                                  ? 'الآية ${audioState.currentAyatId}'
                                                  : 'Ayah ${audioState.currentAyatId}',
                                              style: TextStyle(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onPrimary
                                                    .withValues(alpha: 0.8),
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
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onPrimary,
                                        icon: const Icon(Icons.stop_rounded),
                                      ),
                                  ],
                                ),
                                if (selectedIsActive) const _AudioProgress(),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        _LiveRecitationTextTracker(
                          playByJuz: _playByJuz,
                          selectedSurah: _selectedSurah,
                          selectedJuz: _selectedJuz,
                          activeAyatId: selectedIsActive
                              ? audioState.currentAyatId
                              : null,
                        ),
                      ],
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration(BuildContext context) => InputDecoration(
    filled: true,
    fillColor: AppColors.surface(context),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium.r),
      borderSide: BorderSide(color: AppColors.border(context)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.medium.r),
      borderSide: BorderSide(color: AppColors.border(context)),
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => LocalizedText(
    label,
    style: Theme.of(
      context,
    ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
  );
}

class _AudioProgress extends StatelessWidget {
  const _AudioProgress();

  @override
  Widget build(BuildContext context) {
    final audio = context.read<QuranAudioBloc>();
    return StreamBuilder<Duration?>(
      stream: audio.durationStream,
      builder: (context, durationSnapshot) {
        final duration = durationSnapshot.data ?? Duration.zero;
        final maxValue = duration.inMilliseconds.toDouble();
        return StreamBuilder<Duration>(
          stream: audio.positionStream,
          builder: (context, positionSnapshot) {
            final position = positionSnapshot.data ?? Duration.zero;
            final value = maxValue <= 0
                ? 0.0
                : position.inMilliseconds
                      .clamp(0, duration.inMilliseconds)
                      .toDouble();
            return Column(
              children: [
                Slider(
                  min: 0,
                  max: maxValue <= 0 ? 1 : maxValue,
                  value: value,
                  onChanged: maxValue <= 0
                      ? null
                      : (milliseconds) => audio.add(
                          SeekAudio(
                            Duration(milliseconds: milliseconds.round()),
                          ),
                        ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDuration(position),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      Text(
                        _formatDuration(duration),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 4.h),
              ],
            );
          },
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _LiveRecitationTextTracker extends StatefulWidget {
  const _LiveRecitationTextTracker({
    required this.playByJuz,
    required this.selectedSurah,
    required this.selectedJuz,
    required this.activeAyatId,
  });

  final bool playByJuz;
  final int selectedSurah;
  final int selectedJuz;
  final int? activeAyatId;

  @override
  State<_LiveRecitationTextTracker> createState() =>
      _LiveRecitationTextTrackerState();
}

class _LiveRecitationTextTrackerState
    extends State<_LiveRecitationTextTracker> {
  final Map<int, GlobalKey> _ayahKeys = {};

  @override
  void didUpdateWidget(covariant _LiveRecitationTextTracker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activeAyatId != null &&
        widget.activeAyatId != oldWidget.activeAyatId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final key = _ayahKeys[widget.activeAyatId!];
        final ctx = key?.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            alignment: 0.35,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final allAyat = context.watch<QuranBloc>().state.qurans.qurans;
    final List<Quran> verses = widget.playByJuz
        ? allAyat.where((q) => q.paraId == widget.selectedJuz).toList()
        : allAyat.where((q) => q.surahId == widget.selectedSurah).toList();

    if (verses.isEmpty) return const SizedBox.shrink();

    return AppCard(
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.subtitles_rounded,
                size: 18,
                color: AppColors.primaryColor(context),
              ),
              SizedBox(width: 8.w),
              LocalizedText(
                'Live recitation tracking',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryColor(context),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          for (final ayah in verses) ...[
            Builder(
              builder: (context) {
                final key = _ayahKeys.putIfAbsent(
                  ayah.ayatId,
                  () => GlobalKey(),
                );
                final isActive = widget.activeAyatId == ayah.ayatId;
                return AnimatedContainer(
                  key: key,
                  duration: const Duration(milliseconds: 260),
                  margin: EdgeInsets.only(bottom: 8.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primaryColor(
                            context,
                          ).withValues(alpha: 0.16)
                        : AppColors.softSurface(context).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(AppRadius.medium.r),
                    border: Border.all(
                      color: isActive
                          ? AppColors.primaryColor(context)
                          : Colors.transparent,
                      width: isActive ? 1.5 : 1,
                    ),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppColors.primaryColor(
                                context,
                              ).withValues(alpha: 0.22),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    ayah.arabicText,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: 'Uthman',
                      fontSize: 21.sp,
                      height: 1.9,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive
                          ? AppColors.primaryColor(context)
                          : AppColors.text(context),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
