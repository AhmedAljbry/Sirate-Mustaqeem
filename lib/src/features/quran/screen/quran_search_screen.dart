import 'dart:async';

import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/util/bloc/juz/juz_bloc.dart';
import '../../../core/util/bloc/surah/surah_bloc.dart';
import '../../../core/util/constants.dart';
import '../widget/juz_card.dart';
import '../widget/surah_card.dart';
import '../data/alquran_cloud_repository.dart';
import '../bloc/selected_surah/selected_surah_bloc.dart';
import '../cubit/quran_cubit.dart' as qc;
import '../cubit/quran_reading_cubit.dart';
import 'selected_quran_screen.dart';

class QuranSearchScreen extends StatefulWidget {
  const QuranSearchScreen({super.key});

  @override
  State<QuranSearchScreen> createState() => _QuranSearchScreenState();
}

class _QuranSearchScreenState extends State<QuranSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  String _ayahQuery = '';
  Timer? _searchDebounce;

  void _clear() {
    _searchDebounce?.cancel();
    _controller.clear();
    setState(() {
      _query = '';
      _ayahQuery = '';
    });
    FocusScope.of(context).unfocus();
  }

  void _onSearchChanged(String value) {
    final query = value.trim();
    setState(() => _query = query);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _ayahQuery = query);
    });
  }

  void _submitSearch(String value) {
    _searchDebounce?.cancel();
    final query = value.trim();
    setState(() {
      _query = query;
      _ayahQuery = query;
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const LocalizedText('Search Quran'),
          centerTitle: false,
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(52.h),
            child: Padding(
              padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 10.h),
              child: Container(
                height: 42.h,
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : primary.withValues(alpha: 0.12),
                  ),
                ),
                child: TabBar(
                  indicator: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: isDark
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicatorPadding: EdgeInsets.zero,
                  labelPadding: EdgeInsets.zero,
                  dividerColor: Colors.transparent,
                  labelColor: primary,
                  unselectedLabelColor: theme.textTheme.bodyMedium?.color
                      ?.withValues(alpha: 0.7),
                  labelStyle: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelStyle: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: [
                    Tab(height: double.infinity, text: context.tr('Surah')),
                    Tab(height: double.infinity, text: context.tr('Juz')),
                    Tab(height: double.infinity, text: context.tr('Ayat')),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 8.h),
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.05),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withValues(alpha: 0.25)
                            : Colors.black.withValues(alpha: 0.06),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _controller,
                    onChanged: _onSearchChanged,
                    onSubmitted: _submitSearch,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: context.tr('Search Surah, Juz, or ayah text…'),
                      prefixIcon: Icon(Icons.search, color: primary),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: _clear,
                              icon: Icon(Icons.close, color: primary),
                            ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),
                    ),
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              Expanded(
                child: TabBarView(
                  children: [
                    _SurahSearchTab(query: _query),
                    _JuzSearchTab(query: _query),
                    _AyahSearchTab(query: _ayahQuery),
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

class _AyahSearchTab extends StatelessWidget {
  const _AyahSearchTab({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = query.trim();
    if (normalizedQuery.length < 2) {
      return _SearchEmptyState(
        title: 'Search Quran ayahs',
        subtitle: 'Enter at least two characters to search the Quran text.',
      );
    }

    return FutureBuilder<List<QuranCloudAyah>>(
      future: AlQuranCloudRepository.instance.searchAyahs(normalizedQuery),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _SearchEmptyState(
            title: 'Quran search unavailable',
            subtitle: 'Check your internet connection and try again.',
          );
        }

        final results = snapshot.data ?? const <QuranCloudAyah>[];
        if (results.isEmpty) {
          return _SearchEmptyState(
            title: 'No results',
            subtitle: 'No Quran ayahs matched “$normalizedQuery”.',
          );
        }

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 20.h),
          itemCount: results.length,
          separatorBuilder: (_, __) =>
              Divider(height: 1, color: Theme.of(context).dividerColor),
          itemBuilder: (context, index) {
            final ayah = results[index];
            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _openAyah(context, ayah),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 14.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: LocalizedText(
                              '${ayah.surahName} • ${context.isArabic ? 'الآية' : 'Ayah'} ${ayah.numberInSurah}',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          LocalizedText(
                            context.isArabic
                                ? 'صفحة ${ayah.page}'
                                : 'Page ${ayah.page}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      SizedBox(height: 9.h),
                      Text(
                        ayah.text,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.end,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontFamily: 'Uthman',
                          height: 1.9,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: LocalizedText(
                          'Open this ayah',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openAyah(BuildContext context, QuranCloudAyah ayah) {
    final surahs = context.read<SurahBloc>().state.surahs;
    final surahIndex = surahs.surahs.indexWhere(
      (surah) => surah.id == ayah.surahNumber,
    );
    if (surahIndex < 0) return;

    final fromNav = context.read<qc.QuranCubit>().state.fromNav;
    final readingCubit = context.read<QuranReadingCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => SelectedSurahBloc(surahs, surahIndex),
          child: BlocProvider(
            create: (_) => qc.QuranCubit(fromNav),
            child: BlocProvider.value(
              value: readingCubit,
              child: SelectedQuranScreen(
                surah: true,
                initialAyatId: ayah.number,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SurahSearchTab extends StatelessWidget {
  const _SurahSearchTab({required this.query});
  final String query;

  bool _matches(String haystack, String q) =>
      haystack.toLowerCase().contains(q.toLowerCase());

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurahBloc, SurahState>(
      builder: (context, state) {
        final surahs = state.surahs.surahs;
        final q = query.trim();

        final indices = <int>[];
        for (var i = 0; i < surahs.length; i++) {
          final s = surahs[i];
          if (q.isEmpty ||
              _matches(s.nameEn, q) ||
              _matches(s.nameAr, q) ||
              _matches(s.place, q) ||
              _matches('${s.id}', q)) {
            indices.add(i);
          }
        }

        if (indices.isEmpty) {
          return _SearchEmptyState(
            title: q.isEmpty ? 'Search Surahs' : 'No results',
            subtitle: q.isEmpty
                ? 'Type a Surah name (English/Arabic) or number.'
                : 'Nothing matched “$q”. Try a different spelling.',
          );
        }

        return ListView.builder(
          padding: EdgeInsets.only(bottom: 16.h),
          itemCount: indices.length,
          itemBuilder: (context, idx) {
            return SurahCard(state.surahs, indices[idx]);
          },
        );
      },
    );
  }
}

class _JuzSearchTab extends StatelessWidget {
  const _JuzSearchTab({required this.query});
  final String query;

  bool _matches(String haystack, String q) =>
      haystack.toLowerCase().contains(q.toLowerCase());

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JuzBloc, JuzState>(
      builder: (context, state) {
        final juzs = state.juzs.juzs;
        final q = query.trim();

        final indices = <int>[];
        for (var i = 0; i < juzs.length; i++) {
          final j = juzs[i];
          if (q.isEmpty ||
              _matches(j.englishName, q) ||
              _matches(j.arabicName, q) ||
              _matches('${j.id}', q)) {
            indices.add(i);
          }
        }

        if (indices.isEmpty) {
          return _SearchEmptyState(
            title: q.isEmpty ? 'Search Juz' : 'No results',
            subtitle: q.isEmpty
                ? 'Type a Juz name or number (e.g. “2”).'
                : 'Nothing matched “$q”. Try searching by number.',
          );
        }

        return ListView.builder(
          padding: EdgeInsets.only(bottom: 16.h),
          itemCount: indices.length,
          itemBuilder: (context, idx) {
            return JuzCard(state.juzs, indices[idx]);
          },
        );
      },
    );
  }
}

class _SearchEmptyState extends StatelessWidget {
  const _SearchEmptyState({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return Center(
      child: Padding(
        padding: kPagePadding,
        child: Container(
          constraints: BoxConstraints(maxWidth: 520.w),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : primary.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.search, color: primary, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LocalizedText(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    LocalizedText(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.4,
                        color: theme.textTheme.bodyMedium?.color?.withValues(
                          alpha: 0.8,
                        ),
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
