import 'dart:async';

import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quran/quran.dart' as quran_pkg;

import '../../../core/util/bloc/quran/quran_bloc.dart';
import '../../../core/util/bloc/quran_audio/quran_audio_bloc.dart';
import '../../../core/util/controller/share_controller.dart';
import '../../../core/util/model/quran.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/design/motivational_celebration.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../bottom_tab/bloc/tab/tab_bloc.dart' as app_tabs;
import '../../setting/screen/thankyou_screen.dart';
import '../controller/quran_controller.dart';
import '../cubit/quran_cubit.dart';
import '../cubit/quran_reading_cubit.dart';
import '../cubit/quran_wird_cubit.dart';
import '../data/alquran_cloud_repository.dart';
import 'quran_page_reader_screen.dart';

class QuranWirdScreen extends StatefulWidget {
  const QuranWirdScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<QuranWirdScreen> createState() => _QuranWirdScreenState();
}

class _QuranWirdScreenState extends State<QuranWirdScreen> {
  final TextEditingController _pagesController = TextEditingController(
    text: '20',
  );
  final AlQuranCloudRepository _repository = AlQuranCloudRepository.instance;
  int _setupStep = 0;
  bool _startBySurah = false;
  int _startJuz = 0;
  int _startSurah = 1;
  int _startPage = 1;
  int _durationDays = 30;
  String _portionUnit = 'juz';
  int _dailyPortion = 1;
  bool _startingPlan = false;
  String? _setupError;
  QuranReadingCubit? _fallbackReadingCubit;

  QuranReadingCubit _readingCubit() {
    try {
      return context.read<QuranReadingCubit>();
    } catch (_) {
      return _fallbackReadingCubit ??= QuranReadingCubit();
    }
  }

  @override
  void dispose() {
    _pagesController.dispose();
    final fallbackReadingCubit = _fallbackReadingCubit;
    if (fallbackReadingCubit != null) {
      unawaited(fallbackReadingCubit.close());
    }
    super.dispose();
  }

  int _startPageEstimate() => _startPage;

  int _remainingPages() => QuranWirdState.totalPages - _startPageEstimate() + 1;

  int _remainingJuzCount() => 31 - (_startJuz == 0 ? 1 : _startJuz);

  int _pagesPerDayForSelection() {
    final remainingPages = _remainingPages();
    if (_portionUnit == 'pages') {
      return _dailyPortion.clamp(1, remainingPages);
    }
    final days = (_remainingJuzCount() / _dailyPortion).ceil();
    return (remainingPages / days).ceil();
  }

  void _onDurationChanged(int days) {
    final maxDays = _portionUnit == 'juz'
        ? _remainingJuzCount()
        : _remainingPages();
    final safeDays = days.clamp(1, maxDays);
    setState(() {
      _durationDays = safeDays;
      _dailyPortion = _portionUnit == 'juz'
          ? (_remainingJuzCount() / safeDays).ceil().clamp(1, 30)
          : (_remainingPages() / safeDays).ceil().clamp(1, _remainingPages());
    });
  }

  void _onPortionChanged(int? value) {
    if (value == null) return;
    setState(() {
      _dailyPortion = value;
      _durationDays = _portionUnit == 'juz'
          ? (_remainingJuzCount() / value).ceil().clamp(1, 30)
          : (_remainingPages() / value).ceil().clamp(1, _remainingPages());
    });
  }

  void _onUnitChanged(String? unit) {
    if (unit == null) return;
    setState(() {
      _portionUnit = unit;
      if (unit == 'juz') {
        _durationDays = _durationDays.clamp(1, _remainingJuzCount());
        _dailyPortion = (_remainingJuzCount() / _durationDays)
            .ceil()
            .clamp(1, _remainingJuzCount());
      } else {
        _durationDays = _durationDays.clamp(1, _remainingPages());
        _dailyPortion = (_remainingPages() / _durationDays)
            .ceil()
            .clamp(1, _remainingPages());
      }
    });
  }

  int _offlineJuzStartPage(int juz) {
    if (juz <= 1) return 1;
    final surahAndVerses = quran_pkg.getSurahAndVersesFromJuz(juz);
    final firstSurah = surahAndVerses.keys.first;
    final firstVerse = surahAndVerses[firstSurah]!.first;
    return quran_pkg.getPageNumber(firstSurah, firstVerse);
  }

  Future<void> _continueToOptions() async {
    setState(() {
      _setupError = null;
      _startingPlan = true;
    });
    try {
      final startPage = _startBySurah
          ? quran_pkg.getPageNumber(_startSurah, 1)
          : (_startJuz == 0 ? 1 : _offlineJuzStartPage(_startJuz));
      if (!mounted) return;
      final remainingPages = QuranWirdState.totalPages - startPage + 1;
      final remainingJuz = _startBySurah
          ? (31 - quran_pkg.getJuzNumber(_startSurah, 1)).clamp(1, 30)
          : _remainingJuzCount();
      final nextUnit = remainingJuz <= 2 ? 'pages' : _portionUnit;
      final defaultDays = nextUnit == 'juz'
          ? remainingJuz.clamp(1, 30)
          : remainingPages.clamp(1, 30);
      setState(() {
        _startPage = startPage;
        _portionUnit = nextUnit;
        _durationDays = defaultDays;
        _dailyPortion = nextUnit == 'juz'
            ? (remainingJuz / defaultDays).ceil().clamp(1, 30)
            : (remainingPages / defaultDays).ceil().clamp(1, remainingPages);
        _setupStep = 1;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _setupError = 'Could not load the starting juz.');
      }
    } finally {
      if (mounted) setState(() => _startingPlan = false);
    }
  }

  void _startPlan() {
    context.read<QuranWirdCubit>().start(
      pagesPerDay: _pagesPerDayForSelection(),
      startPage: _startPage,
      targetDays: _durationDays,
    );
  }

  void _startNewKhatmah() {
    context.read<QuranWirdCubit>().reset();
    setState(() {
      _setupStep = 0;
      _startJuz = 0;
      _startPage = 1;
      _durationDays = 30;
      _portionUnit = 'juz';
      _dailyPortion = 1;
    });
  }

  void _handleBack() {
    if (!context.read<QuranWirdCubit>().state.isActive && _setupStep == 1) {
      setState(() => _setupStep = 0);
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _editPages(QuranWirdState state) async {
    final controller = TextEditingController(text: '${state.pagesPerDay}');
    final pages = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        String? error;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const LocalizedText('Edit pages per day'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: context.tr('Pages per day'),
                  ),
                ),
                if (error != null) ...[
                  SizedBox(height: 8.h),
                  LocalizedText(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const LocalizedText('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final value = int.tryParse(controller.text.trim());
                  if (value == null ||
                      value < 1 ||
                      value > QuranWirdState.totalPages) {
                    setDialogState(
                      () => error = 'Enter a number from 1 to 604.',
                    );
                    return;
                  }
                  Navigator.of(dialogContext).pop(value);
                },
                child: const LocalizedText('Save'),
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();
    if (pages != null && mounted) {
      context.read<QuranWirdCubit>().updatePagesPerDay(pages);
    }
  }

  Future<void> _confirmReset() async {
    final reset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocalizedText('Reset plan'),
        content: const LocalizedText(
          'Reset your current Quran reading progress?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const LocalizedText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const LocalizedText('Reset plan'),
          ),
        ],
      ),
    );
    if (reset == true && mounted) context.read<QuranWirdCubit>().reset();
  }

  Future<void> _shareCurrentWird(QuranWirdState state) => onShare(
    context.isArabic
        ? 'وردي اليومي: صفحات ${state.todayStartPage} إلى ${state.todayEndPage} من القرآن الكريم.'
        : 'My Quran wird today: pages ${state.todayStartPage} to ${state.todayEndPage}.',
  );

  Future<void> _bookmarkWirdStart(QuranWirdState state) async {
    try {
      final ayahs = await _repository.getPage(state.todayStartPage);
      if (ayahs.isEmpty || !mounted) return;
      final ayahId = ayahs.first.number;
      Quran? localAyah;
      for (final ayah in context.read<QuranBloc>().state.qurans.qurans) {
        if (ayah.ayatId == ayahId) {
          localAyah = ayah;
          break;
        }
      }
      if (localAyah == null) return;
      await toggleQuranFavorite(context, localAyah);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: LocalizedText('Wird beginning bookmarked.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: LocalizedText('Unable to save bookmark.')),
      );
    }
  }

  void _openReader(QuranWirdState state) {
    if (!state.isActive || state.isComplete) return;
    final readingCubit = _readingCubit();
    final savedPage = readingCubit.state.lastPage;
    final bookmarkedPage = readingCubit.state.bookmarkedPage;
    final startPage = state.todayStartPage;
    final endPage = state.todayEndPage;
    final resumePage =
        bookmarkedPage != null &&
            bookmarkedPage >= startPage &&
            bookmarkedPage <= endPage
        ? bookmarkedPage
        : savedPage != null && savedPage >= startPage && savedPage <= endPage
        ? savedPage
        : startPage;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<QuranReadingCubit>.value(
          value: readingCubit,
          child: QuranPageReaderScreen(
            startPage: startPage,
            endPage: endPage,
            initialPage: resumePage,
            onPageChanged: (page) => readingCubit.savePageReading(page: page),
          ),
        ),
      ),
    );
  }

  void _openFullMushafReader() {
    if (!widget.embedded) return;
    final reading = context.read<QuranReadingCubit>();
    final quran = context.read<QuranCubit>();
    final audio = context.read<QuranAudioBloc>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<QuranReadingCubit>.value(value: reading),
            BlocProvider<QuranCubit>.value(value: quran),
            BlocProvider<QuranAudioBloc>.value(value: audio),
          ],
          child: QuranPageReaderScreen(
            startPage: 1,
            endPage: QuranWirdState.totalPages,
            initialPage: reading.state.bookmarkedPage ?? reading.state.lastPage,
            isWird: false,
            onPageChanged: (page) => reading.savePageReading(page: page),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        leading: BlocBuilder<QuranWirdCubit, QuranWirdState>(
          builder: (context, state) =>
              state.isActive || (widget.embedded && _setupStep == 0)
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: _handleBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
        ),
        title: BlocBuilder<QuranWirdCubit, QuranWirdState>(
          builder: (context, state) => LocalizedText(
            state.isActive ? 'Current Wird' : 'New Khatmah',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w700),
          ),
        ),
        actions: [
          if (widget.embedded)
            IconButton(
              tooltip: context.tr('Read Quran'),
              onPressed: _openFullMushafReader,
              icon: const Icon(Icons.menu_book_rounded),
            ),
          BlocBuilder<QuranWirdCubit, QuranWirdState>(
            builder: (context, state) => state.isActive
                ? PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'share') _shareCurrentWird(state);
                      if (value == 'bookmark') _bookmarkWirdStart(state);
                      if (value == 'support') {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ThankyouScreen(),
                          ),
                        );
                      }
                      if (value == 'edit') _editPages(state);
                      if (value == 'reset') _confirmReset();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'share',
                        child: const LocalizedText('Share'),
                      ),
                      PopupMenuItem(
                        value: 'bookmark',
                        child: const LocalizedText('Bookmark ayah'),
                      ),
                      PopupMenuItem(
                        value: 'edit',
                        child: const LocalizedText('Edit pages per day'),
                      ),
                      PopupMenuItem(
                        value: 'support',
                        child: const LocalizedText('Support this project'),
                      ),
                      PopupMenuItem(
                        value: 'reset',
                        child: const LocalizedText('Reset plan'),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<QuranWirdCubit, QuranWirdState>(
          builder: (context, state) {
            if (!state.isActive) {
              return _setupStep == 0
                  ? _buildStartSelection(context)
                  : _buildKhatmahOptions(context);
            }
            return ListView(
              padding: EdgeInsets.fromLTRB(18.w, 22.h, 18.w, 30.h),
              children: [
                if (!state.isComplete) _buildActivePlan(context, state),
                if (state.isComplete) _buildCompletedPlan(context, state),
                SizedBox(height: 30.h),
                _buildKhatmahProgress(context, state),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: BlocBuilder<QuranWirdCubit, QuranWirdState>(
        builder: (context, state) => state.isActive && !widget.embedded
            ? _buildBottomNavigation(context)
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
    return BlocBuilder<app_tabs.TabBloc, app_tabs.TabState>(
      builder: (context, tabState) => BottomNavigationBar(
        backgroundColor: AppColors.surface(context),
        type: BottomNavigationBarType.fixed,
        currentIndex: tabState.index,
        selectedItemColor: AppColors.primaryColor(context),
        unselectedItemColor: AppColors.secondaryText(context),
        selectedIconTheme: IconThemeData(size: 27.sp),
        unselectedIconTheme: IconThemeData(size: 25.sp),
        selectedFontSize: 13.sp,
        unselectedFontSize: 13.sp,
        onTap: (index) {
          final tabs = context.read<app_tabs.TabBloc>();
          Navigator.of(context).pop();
          tabs.add(app_tabs.SetTab(index));
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            label: context.tr('Home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.search_rounded),
            label: context.tr('Search'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.menu_book_rounded),
            label: context.tr('Quran'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bookmark_border_rounded),
            label: context.tr('Bookmark'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.more_horiz_rounded),
            label: context.tr('Setting'),
          ),
        ],
      ),
    );
  }

  Widget _buildStartSelection(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Padding(
        padding: EdgeInsets.fromLTRB(28.w, 16.h, 28.w, 34.h),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Center(
                child: LocalizedText(
                  'Choose the place or Juz where you want to begin the Khatmah.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.secondaryText(context),
                    fontSize: 26.sp,
                    fontWeight: FontWeight.w800,
                    height: 1.45,
                  ),
                ),
              ),
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment<bool>(
                  value: false,
                  icon: Icon(Icons.view_agenda_outlined),
                  label: LocalizedText('By Juz'),
                ),
                ButtonSegment<bool>(
                  value: true,
                  icon: Icon(Icons.menu_book_rounded),
                  label: LocalizedText('By Surah'),
                ),
              ],
              selected: {_startBySurah},
              onSelectionChanged: (selection) {
                setState(() => _startBySurah = selection.first);
              },
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                LocalizedText(
                  'Start from:',
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: AppColors.secondaryText(context),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  flex: 2,
                  child: _startBySurah
                      ? DropdownButtonFormField<int>(
                          initialValue: _startSurah,
                          isExpanded: true,
                          alignment: AlignmentDirectional.centerEnd,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.surface(context),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 15.h,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.r),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: [
                            for (var surah = 1; surah <= 114; surah++)
                              DropdownMenuItem(
                                value: surah,
                                child: Text(
                                  context.isArabic
                                      ? '$surah. ${quran_pkg.getSurahNameArabic(surah)}'
                                      : '$surah. ${quran_pkg.getSurahNameEnglish(surah)}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _startSurah = value);
                            }
                          },
                        )
                      : DropdownButtonFormField<int>(
                          initialValue: _startJuz,
                          isExpanded: true,
                          alignment: AlignmentDirectional.centerEnd,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.surface(context),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 15.h,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.r),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 0,
                              child: LocalizedText('Beginning of the Mushaf'),
                            ),
                            for (var juz = 1; juz <= 30; juz++)
                              DropdownMenuItem(
                                value: juz,
                                child: LocalizedText(_juzLabel(context, juz)),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _startJuz = value);
                            }
                          },
                        ),
                ),
              ],
            ),
            if (_setupError != null) ...[
              SizedBox(height: 10.h),
              LocalizedText(
                _setupError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const Spacer(flex: 3),
            _fullWidthWizardButton(
              label: 'Continue',
              onPressed: _startingPlan ? null : _continueToOptions,
              isLoading: _startingPlan,
            ),
            if (widget.embedded) ...[SizedBox(height: 4.h), _readQuranAction()],
          ],
        ),
      ),
    );
  }

  Widget _buildKhatmahOptions(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(28.w, 14.h, 28.w, 34.h),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 48.h),
          child: Column(
            children: [
              SizedBox(
                height: constraints.maxHeight * 0.30,
                child: Center(
                  child: LocalizedText(
                    'Choose how long you want to take to finish, or how much you want to read each day.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.secondaryText(context),
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  LocalizedText(
                    'Khatmah duration:',
                    style: TextStyle(
                      fontSize: 17.sp,
                      color: AppColors.secondaryText(context),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: 66.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surface(context),
                        borderRadius: BorderRadius.circular(9.r),
                      ),
                      child: Text(
                        context.isArabic
                            ? '$_durationDays يومًا'
                            : '$_durationDays days',
                        style: TextStyle(
                          color: AppColors.primaryColor(context),
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  _StepperButtons(
                    onPlus: () => _onDurationChanged(_durationDays + 1),
                    onMinus: () => _onDurationChanged(_durationDays - 1),
                  ),
                ],
              ),
              SizedBox(height: 28.h),
              Row(
                children: [
                  LocalizedText(
                    'Daily wird amount:',
                    style: TextStyle(
                      fontSize: 17.sp,
                      color: AppColors.secondaryText(context),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _whiteDropdown<String>(
                      value: _portionUnit,
                      items: [
                        DropdownMenuItem(
                          value: 'juz',
                          child: LocalizedText('Juz'),
                        ),
                        DropdownMenuItem(
                          value: 'pages',
                          child: LocalizedText('Pages'),
                        ),
                      ],
                      onChanged: _onUnitChanged,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: _whiteDropdown<int>(
                      value: _dailyPortion,
                      items: [
                        for (
                          var amount = 1;
                          amount <= (_portionUnit == 'juz' ? 30 : 604);
                          amount++
                        )
                          DropdownMenuItem(
                            value: amount,
                            child: Text('$amount'),
                          ),
                      ],
                      onChanged: _onPortionChanged,
                    ),
                  ),
                ],
              ),
              if (_setupError != null) ...[
                SizedBox(height: 10.h),
                LocalizedText(
                  _setupError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              SizedBox(height: constraints.maxHeight * 0.12),
              _fullWidthWizardButton(label: 'Continue', onPressed: _startPlan),
              if (widget.embedded) ...[
                SizedBox(height: 4.h),
                _readQuranAction(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _whiteDropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      height: 58.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  Widget _fullWidthWizardButton({
    required String label,
    required VoidCallback? onPressed,
    bool isLoading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 68.h,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryColor(context),
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 24.w,
                height: 24.w,
                child: CircularProgressIndicator(
                  color: Theme.of(context).colorScheme.primary,
                  strokeWidth: 2,
                ),
              )
            : LocalizedText(
                label,
                style: TextStyle(fontSize: 23.sp, fontWeight: FontWeight.w800),
              ),
      ),
    );
  }

  Widget _readQuranAction() => Material(
    color: Colors.transparent,
    child: TextButton.icon(
      onPressed: _openFullMushafReader,
      icon: const Icon(Icons.menu_book_rounded),
      label: const LocalizedText('Read Quran'),
    ),
  );

  String _juzLabel(BuildContext context, int juz) {
    if (!context.isArabic) return 'Juz $juz';
    const ordinals = [
      '',
      'الأول',
      'الثاني',
      'الثالث',
      'الرابع',
      'الخامس',
      'السادس',
      'السابع',
      'الثامن',
      'التاسع',
      'العاشر',
      'الحادي عشر',
      'الثاني عشر',
      'الثالث عشر',
      'الرابع عشر',
      'الخامس عشر',
      'السادس عشر',
      'السابع عشر',
      'الثامن عشر',
      'التاسع عشر',
      'العشرون',
      'الحادي والعشرون',
      'الثاني والعشرون',
      'الثالث والعشرون',
      'الرابع والعشرون',
      'الخامس والعشرون',
      'السادس والعشرون',
      'السابع والعشرون',
      'الثامن والعشرون',
      'التاسع والعشرون',
      'الثلاثون',
    ];
    return 'الجزء ${ordinals[juz]}';
  }

  Widget _buildActivePlan(BuildContext context, QuranWirdState state) {
    return Column(
      children: [
        _WirdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.isArabic ? 'من قوله تعالى' : 'FROM THE QURAN',
                    style: TextStyle(
                      color: AppColors.text(context),
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  FutureBuilder<List<QuranCloudAyah>>(
                    future: _repository.getPage(state.todayStartPage),
                    builder: (context, snapshot) {
                      final juz = _firstAyah(snapshot.data)?.juz ?? 0;
                      return Text(
                        juz > 0
                            ? _juzLabel(context, juz)
                            : context.tr('Daily portion'),
                        style: TextStyle(
                          color: AppColors.text(context),
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      );
                    },
                  ),
                ],
              ),
              SizedBox(height: 34.h),
              SizedBox(
                height: 158.h,
                child: _WirdQuote(
                  repository: _repository,
                  page: state.todayStartPage,
                ),
              ),
              SizedBox(height: 24.h),
              FutureBuilder<List<QuranCloudAyah>>(
                future: _repository.getPage(state.todayStartPage),
                builder: (context, snapshot) {
                  final first = _firstAyah(snapshot.data);
                  return _ReferenceRow(
                    label: first == null
                        ? _pageLabel(context, state.todayStartPage)
                        : _ayahReference(context, first),
                    page: _pageLabel(context, state.todayStartPage),
                  );
                },
              ),
              Divider(
                height: 20.h,
                thickness: 1,
                color: AppColors.border(context),
              ),
              FutureBuilder<List<QuranCloudAyah>>(
                future: _repository.getPage(state.todayEndPage),
                builder: (context, snapshot) {
                  final last = _lastAyah(snapshot.data);
                  return _ReferenceRow(
                    label: last == null
                        ? _pageLabel(context, state.todayEndPage)
                        : _ayahReference(context, last),
                    page: _pageLabel(context, state.todayEndPage),
                  );
                },
              ),
            ],
          ),
        ),
        SizedBox(height: 20.h),
        Row(
          children: [
            Expanded(
              child: _ActionButton(
                label: state.isTodayComplete && !state.isComplete
                    ? (context.isArabic
                          ? 'قراءة ورد إضافي'
                          : 'Read another Wird')
                    : 'Continue reading',
                icon: Icons.menu_book_rounded,
                onPressed: () {
                  if (state.isTodayComplete && !state.isComplete) {
                    context.read<QuranWirdCubit>().startNextWirdToday();
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      _openReader(context.read<QuranWirdCubit>().state);
                    });
                    return;
                  }
                  _openReader(state);
                },
                background: AppColors.primaryColor(context),
                foreground: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _ActionButton(
                label: state.isTodayComplete
                    ? (context.isArabic
                          ? 'ورد إضافي (${state.wirdsCompletedToday})'
                          : 'Start next (${state.wirdsCompletedToday})')
                    : 'Mark today complete',
                icon: state.isTodayComplete
                    ? Icons.add_task_rounded
                    : Icons.check_circle_outline_rounded,
                onPressed: state.isComplete
                    ? null
                    : () {
                        final cubit = context.read<QuranWirdCubit>();
                        if (state.isTodayComplete) {
                          cubit.startNextWirdToday();
                          return;
                        }
                        cubit.completeCurrentWird();
                        unawaited(
                          MotivationalCelebration.show(
                            context,
                            titleAr: 'ما شاء الله! أتممت وردك',
                            titleEn: 'MashaAllah! Wird Completed',
                            messageAr:
                                'تقبل الله تلاوتك وجعل القرآن ربيع قلبك. يمكنك قراءة ورد آخر اليوم!',
                            messageEn:
                                'May Allah accept your recitation. You can start another Wird today!',
                            points: 20,
                            icon: Icons.auto_awesome_rounded,
                          ),
                        );
                      },
                background: AppColors.softSurface(context),
                foreground: AppColors.primaryColor(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _logExtraPages(QuranWirdState state) async {
    final controller = TextEditingController(text: '5');
    final pages = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        String? error;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const LocalizedText('Log extra pages read'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: context.tr('Extra pages'),
                  ),
                ),
                if (error != null) ...[
                  SizedBox(height: 8.h),
                  LocalizedText(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const LocalizedText('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final value = int.tryParse(controller.text.trim());
                  if (value == null || value < 1 || value > state.remainingPages) {
                    setDialogState(
                      () => error = 'Enter a valid number of pages.',
                    );
                    return;
                  }
                  Navigator.of(dialogContext).pop(value);
                },
                child: const LocalizedText('Save'),
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();
    if (pages != null && mounted) {
      context.read<QuranWirdCubit>().logExtraPages(pages);
    }
  }

  Widget _buildKhatmahProgress(BuildContext context, QuranWirdState state) {
    final locale = Localizations.localeOf(context).languageCode;
    final finishDate = DateFormat.yMMMd(locale).format(
      state.estimatedCompletionDate,
    );
    final isBehind = state.daysLate > 0 || state.pagesBehind > 0;
    final isAhead = !isBehind && state.pagesAhead > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LocalizedText(
          'Current Khatmah',
          style: TextStyle(fontSize: 21.sp, fontWeight: FontWeight.w800),
        ),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: AppColors.softSurface(context),
            borderRadius: BorderRadius.circular(AppRadius.medium.r),
            border: Border.all(color: AppColors.border(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    color: AppColors.primaryColor(context),
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      context.isArabic
                          ? 'ستكمل القرآن خلال ${state.estimatedDaysToFinish} يوم ($finishDate)'
                          : 'Estimated completion in ${state.estimatedDaysToFinish} days ($finishDate)',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5.sp,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              if (isBehind)
                Row(
                  children: [
                    Icon(
                      Icons.warning_rounded,
                      color: Theme.of(context).colorScheme.error,
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        context.isArabic
                            ? 'متأخر بـ ${state.daysLate} يوم (${state.pagesBehind} صفحة) • تحتاج ${state.requiredPagesPerDayToCatchUp} صفحة/يوم للتعويض'
                            : 'Behind by ${state.daysLate} days (${state.pagesBehind} pages) • Read ${state.requiredPagesPerDayToCatchUp} pages/day to catch up',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                  ],
                )
              else if (isAhead)
                Row(
                  children: [
                    Icon(
                      Icons.trending_up_rounded,
                      color: AppColors.primaryColor(context),
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        context.isArabic
                            ? 'أنت متقدم بـ ${state.daysAhead} يوم (${state.pagesAhead} صفحة إضافية) عن خطتك'
                            : 'You are ahead by ${state.daysAhead} days (${state.pagesAhead} extra pages)!',
                        style: TextStyle(
                          color: AppColors.primaryColor(context),
                          fontWeight: FontWeight.w700,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.primaryColor(context),
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        context.isArabic
                            ? 'أنت على المسار الصحيح في ختمتك'
                            : 'You are right on track with your Khatmah.',
                        style: TextStyle(
                          color: AppColors.primaryColor(context),
                          fontWeight: FontWeight.w600,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(30.r),
          child: LinearProgressIndicator(
            value: state.progress,
            minHeight: 13.h,
            color: AppColors.primaryColor(context),
            backgroundColor: AppColors.border(context),
          ),
        ),
        SizedBox(height: 14.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _ProgressCount(
              label: 'Previous awrad',
              value: '${state.completedDays}',
            ),
            _ProgressCount(
              label: 'Upcoming awrad',
              value: '${state.daysRemaining}',
              alignEnd: true,
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () => _logExtraPages(state),
            icon: const Icon(Icons.add_circle_outline_rounded),
            label: const LocalizedText('Log extra pages read'),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedPlan(BuildContext context, QuranWirdState state) {
    return _WirdCard(
      child: Column(
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 56,
            color: AppColors.primaryColor(context),
          ),
          SizedBox(height: 14.h),
          LocalizedText(
            'Your Quran completion plan is complete.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.text(context),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 20.h),
          _ActionButton(
            label: 'Start a new Khatmah',
            icon: Icons.restart_alt_rounded,
            onPressed: _startNewKhatmah,
            background: AppColors.primaryColor(context),
            foreground: Theme.of(context).colorScheme.onPrimary,
          ),
        ],
      ),
    );
  }
}

String _pageLabel(BuildContext context, int page) =>
    context.isArabic ? 'صفحة $page' : 'Page $page';

String _ayahReference(BuildContext context, QuranCloudAyah ayah) =>
    context.isArabic
    ? '${ayah.surahName} - آية ${ayah.numberInSurah}'
    : '${ayah.surahName} • Ayah ${ayah.numberInSurah}';

QuranCloudAyah? _firstAyah(List<QuranCloudAyah>? ayahs) =>
    ayahs == null || ayahs.isEmpty ? null : ayahs.first;

QuranCloudAyah? _lastAyah(List<QuranCloudAyah>? ayahs) =>
    ayahs == null || ayahs.isEmpty ? null : ayahs.last;

class _WirdQuote extends StatelessWidget {
  const _WirdQuote({required this.repository, required this.page});

  final AlQuranCloudRepository repository;
  final int page;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<QuranCloudAyah>>(
      future: repository.getPage(page),
      builder: (context, snapshot) {
        final ayah = _firstAyah(snapshot.data);
        if (ayah == null) {
          return Center(
            child: snapshot.hasError
                ? const LocalizedText('Unable to load this Quran page.')
                : const CircularProgressIndicator(strokeWidth: 2),
          );
        }
        return Center(
          child: Text(
            ayah.text,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.secondaryText(context),
              fontFamily: 'Uthman',
              fontSize: 27.sp,
              height: 1.8,
            ),
          ),
        );
      },
    );
  }
}

class _ReferenceRow extends StatelessWidget {
  const _ReferenceRow({required this.label, required this.page});

  final String label;
  final String page;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.text(context),
              fontSize: 17.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            page,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: AppColors.text(context),
              fontSize: 17.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.background,
    required this.foreground,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 66.h,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 22.sp),
        label: LocalizedText(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17.r),
          ),
          elevation: 3,
        ),
      ),
    );
  }
}

class _StepperButtons extends StatelessWidget {
  const _StepperButtons({required this.onPlus, required this.onMinus});

  final VoidCallback onPlus;
  final VoidCallback onMinus;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58.h,
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        border: Border.all(color: AppColors.primaryColor(context), width: 1.5),
        borderRadius: BorderRadius.circular(28.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onPlus,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.add_rounded,
              color: AppColors.primaryColor(context),
              size: 28.sp,
            ),
          ),
          Container(
            width: 1.5,
            height: 56.h,
            color: AppColors.primaryColor(context),
          ),
          IconButton(
            onPressed: onMinus,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.remove_rounded,
              color: AppColors.primaryColor(context),
              size: 28.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCount extends StatelessWidget {
  const _ProgressCount({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        LocalizedText(
          label,
          style: TextStyle(
            color: AppColors.secondaryText(context),
            fontSize: 13.sp,
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          value,
          style: TextStyle(color: AppColors.text(context), fontSize: 18.sp),
        ),
      ],
    );
  }
}

class _WirdCard extends StatelessWidget {
  const _WirdCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(dimensional: true, child: child);
  }
}
