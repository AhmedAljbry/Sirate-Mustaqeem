import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../data/hadith_repository.dart';

class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key});

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  int _selectedTab = 0;
  int _favoritesRevision = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: LocalizedText(
          _selectedTab == 0 ? 'Hadiths' : 'Favorite Hadiths',
        ),
      ),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          const _HadithBooksTab(),
          _HadithFavoritesTab(key: ValueKey(_favoritesRevision)),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          border: Border(
            top: BorderSide(color: AppColors.border(context), width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedTab,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          backgroundColor: AppColors.surface(context),
          selectedItemColor: AppColors.primaryColor(context),
          unselectedItemColor: AppColors.secondaryText(context),
          onTap: (index) {
            setState(() {
              _selectedTab = index;
              if (index == 1) _favoritesRevision++;
            });
          },
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.menu_book_outlined),
              activeIcon: const Icon(Icons.menu_book_rounded),
              label: context.tr('Books'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.bookmark_border_rounded),
              activeIcon: const Icon(Icons.bookmark_rounded),
              label: context.tr('Favorite Hadiths'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HadithBooksTab extends StatelessWidget {
  const _HadithBooksTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(18.w, 16.h, 18.w, 10.h),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                context.tr('Books'),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
              itemCount: HadithBook.books.length,
              separatorBuilder: (_, _) => SizedBox(height: 8.h),
              itemBuilder: (context, index) {
                final book = HadithBook.books[index];
                final title = context.isArabic
                    ? book.arabicName
                    : book.englishName;
                final subtitle = context.isArabic
                    ? book.englishName
                    : book.arabicName;
                return AnimatedListItem(
                  index: index,
                  child: AppCard(
                    dimensional: true,
                    padding: EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.x3.w,
                      AppSpacing.x3.h,
                      AppSpacing.x3.w,
                      AppSpacing.x3.h,
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => HadithSectionsScreen(book: book),
                      ),
                    ),
                    child: Row(
                      children: [
                        _HadithBookCover(book: book),
                        SizedBox(width: AppSpacing.x3.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                subtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.secondaryText(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.primaryColor(context),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const _SourceAttribution(),
        ],
      ),
    );
  }
}

class _HadithBookCover extends StatelessWidget {
  const _HadithBookCover({required this.book});

  final HadithBook book;

  @override
  Widget build(BuildContext context) {
    final base = switch (book.id) {
      'bukhari' => const Color(0xFF315E46),
      'muslim' => const Color(0xFF1C6C68),
      'abudawud' => const Color(0xFF75553A),
      'tirmidhi' => const Color(0xFF65517D),
      'nasai' => const Color(0xFF3D5E85),
      _ => const Color(0xFF8A4D48),
    };
    final name = context.isArabic ? book.arabicName : book.englishName;
    return Semantics(
      image: true,
      label: '$name cover',
      child: Container(
        width: 76.w,
        height: 104.h,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [base, Color.lerp(base, Colors.black, 0.45)!],
          ),
          borderRadius: BorderRadius.circular(9.r),
          border: Border.all(color: const Color(0xFFD9C48C), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 5.r,
              offset: Offset(1.w, 3.h),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(5.r),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xBFD9C48C),
                      width: 0.8,
                    ),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: 9.w,
              top: 9.h,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 13.sp,
                color: const Color(0xFFE8D8A8),
              ),
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.fromLTRB(8.w, 13.h, 8.w, 6.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.menu_book_rounded,
                      size: 23.sp,
                      color: const Color(0xFFFFF4D5),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      textDirection: context.isArabic
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 8.sp,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HadithSectionsScreen extends StatefulWidget {
  const HadithSectionsScreen({required this.book, super.key});

  final HadithBook book;

  @override
  State<HadithSectionsScreen> createState() => _HadithSectionsScreenState();
}

class _HadithSectionsScreenState extends State<HadithSectionsScreen> {
  static const _pageSize = 10;

  int _page = 0;
  bool _includeEnglish = false;
  bool _localeInitialized = false;
  late Future<List<HadithSection>> _sectionsFuture;

  @override
  void initState() {
    super.initState();
    _sectionsFuture = Future.value(const <HadithSection>[]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final includeEnglish = !context.isArabic;
    if (!_localeInitialized || includeEnglish != _includeEnglish) {
      _localeInitialized = true;
      _includeEnglish = includeEnglish;
      _loadSections();
    }
  }

  void _loadSections() {
    _sectionsFuture = HadithRepository.instance.getSections(
      book: widget.book,
      startNumber: _page * _pageSize + 1,
      count: _pageSize,
      includeEnglish: _includeEnglish,
    );
  }

  void _changePage(int offset) {
    final page = _page + offset;
    if (page < 0) return;
    setState(() {
      _page = page;
      _loadSections();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookName = context.isArabic
        ? widget.book.arabicName
        : widget.book.englishName;
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Sections')),
      body: SafeArea(
        child: Column(
          children: [
            _PageHeading(title: bookName, subtitle: context.tr('Sections')),
            Expanded(
              child: FutureBuilder<List<HadithSection>>(
                future: _sectionsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _MessageState(
                      message: 'Hadiths could not be loaded.',
                      onRetry: () => setState(_loadSections),
                    );
                  }
                  final sections = snapshot.data ?? const <HadithSection>[];
                  if (sections.isEmpty) {
                    return _MessageState(
                      message: _page == 0
                          ? 'No chapters found.'
                          : 'No more sections.',
                      onRetry: () => setState(_loadSections),
                      retryLabel: 'Retry',
                    );
                  }
                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 8.h),
                    itemCount: sections.length,
                    separatorBuilder: (_, _) => SizedBox(height: 4.h),
                    itemBuilder: (context, index) {
                      final section = sections[index];
                      final name = context.isArabic
                          ? section.arabicName
                          : section.englishName;
                      final count = section.entries.length;
                      return Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          contentPadding: EdgeInsetsDirectional.fromSTEB(
                            14.w,
                            6.h,
                            12.w,
                            6.h,
                          ),
                          leading: _NumberBadge(number: section.number),
                          title: Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15.sp,
                            ),
                          ),
                          subtitle: Text(
                            context.isArabic
                                ? 'القسم ${section.number} • $count ${context.tr('Hadiths')}'
                                : 'Section ${section.number} • $count ${context.tr('Hadiths')}',
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  HadithEntriesScreen(section: section),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            FutureBuilder<List<HadithSection>>(
              future: _sectionsFuture,
              builder: (context, snapshot) {
                final sections = snapshot.data ?? const <HadithSection>[];
                final hasNext = sections.length == _pageSize;
                return _PageControls(
                  onPrevious: _page > 0 ? () => _changePage(-1) : null,
                  onNext: hasNext ? () => _changePage(1) : null,
                  page: _page + 1,
                );
              },
            ),
            const _SourceAttribution(),
          ],
        ),
      ),
    );
  }
}

class HadithEntriesScreen extends StatefulWidget {
  const HadithEntriesScreen({required this.section, super.key});

  final HadithSection section;

  @override
  State<HadithEntriesScreen> createState() => _HadithEntriesScreenState();
}

class _HadithEntriesScreenState extends State<HadithEntriesScreen> {
  late Future<Set<String>> _favoriteIdsFuture;

  @override
  void initState() {
    super.initState();
    _favoriteIdsFuture = HadithRepository.instance.getFavoriteIds();
  }

  Future<void> _toggleFavorite(HadithEntry entry) async {
    final isFavorite = await HadithRepository.instance.toggleFavorite(entry);
    if (!mounted) return;
    setState(() {
      _favoriteIdsFuture = HadithRepository.instance.getFavoriteIds();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: LocalizedText(
          isFavorite ? 'Added to favorites.' : 'Removed from favorites.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final sectionName = context.isArabic
        ? section.arabicName
        : section.englishName;
    final bookName = context.isArabic
        ? section.book.arabicName
        : section.book.englishName;
    return Scaffold(
      appBar: AppBar(
        title: Text(sectionName, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _PageHeading(title: bookName, subtitle: sectionName),
            Expanded(
              child: FutureBuilder<Set<String>>(
                future: _favoriteIdsFuture,
                builder: (context, snapshot) {
                  final favorites = snapshot.data ?? const <String>{};
                  return ListView.builder(
                    padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 8.h),
                    itemCount: section.entries.length,
                    itemBuilder: (context, index) {
                      final entry = section.entries[index];
                      return _HadithTile(
                        entry: entry,
                        includeEnglish: !context.isArabic,
                        isFavorite: favorites.contains(entry.favoriteId),
                        onToggleFavorite: () => _toggleFavorite(entry),
                      );
                    },
                  );
                },
              ),
            ),
            const _SourceAttribution(),
          ],
        ),
      ),
    );
  }
}

class _HadithFavoritesTab extends StatefulWidget {
  const _HadithFavoritesTab({super.key});

  @override
  State<_HadithFavoritesTab> createState() => _HadithFavoritesTabState();
}

class _HadithFavoritesTabState extends State<_HadithFavoritesTab> {
  late Future<List<HadithEntry>> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    _favoritesFuture = HadithRepository.instance.getFavoriteEntries();
  }

  Future<void> _removeFavorite(HadithEntry entry) async {
    await HadithRepository.instance.toggleFavorite(entry);
    if (!mounted) return;
    setState(_loadFavorites);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<HadithEntry>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _MessageState(
              message: 'Hadiths could not be loaded.',
              onRetry: () => setState(_loadFavorites),
            );
          }
          final entries = snapshot.data ?? const <HadithEntry>[];
          if (entries.isEmpty) {
            return const _MessageState(
              message: 'No favorite Hadiths yet.',
              showRetry: false,
            );
          }
          return ListView.builder(
            padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
            itemCount: entries.length,
            itemBuilder: (context, index) => _HadithTile(
              entry: entries[index],
              includeEnglish: !context.isArabic,
              isFavorite: true,
              onToggleFavorite: () => _removeFavorite(entries[index]),
            ),
          );
        },
      ),
    );
  }
}

class _HadithTile extends StatelessWidget {
  const _HadithTile({
    required this.entry,
    required this.includeEnglish,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final HadithEntry entry;
  final bool includeEnglish;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grade = entry.grades.join(' • ');
    return Card(
      margin: EdgeInsets.symmetric(vertical: 5.h),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: IconButton(
          tooltip: context.tr(
            isFavorite ? 'Remove from favorites' : 'Save to favorites',
          ),
          onPressed: onToggleFavorite,
          icon: Icon(
            isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            color: theme.colorScheme.primary,
          ),
        ),
        tilePadding: EdgeInsetsDirectional.fromSTEB(8.w, 6.h, 14.w, 6.h),
        title: Text(
          context.isArabic
              ? '${entry.book.arabicName} • الحديث ${entry.number}'
              : '${entry.book.englishName} • Hadith ${entry.number}',
          style: TextStyle(
            color: theme.colorScheme.primary,
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 9.h),
          child: Text(
            entry.arabicText,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Uthman',
              fontSize: 17.sp,
              height: 1.8,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
        ),
        childrenPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
        children: [
          if (includeEnglish && entry.englishText.isNotEmpty) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                entry.englishText,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ),
            SizedBox(height: 12.h),
          ],
          if (grade.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                context.isArabic ? 'الدرجة: $grade' : 'Grade: $grade',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(18.w, 16.h, 18.w, 12.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 48.w,
      height: 48.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(13.r),
      ),
      child: Text(
        '$number',
        style: TextStyle(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w800,
          fontSize: 16.sp,
        ),
      ),
    );
  }
}

class _PageControls extends StatelessWidget {
  const _PageControls({
    required this.onPrevious,
    required this.onNext,
    required this.page,
  });

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final int page;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton.icon(
            onPressed: onPrevious,
            icon: const Icon(Icons.arrow_back_rounded),
            label: const LocalizedText('Previous'),
          ),
          Text('${context.tr('Page')} $page'),
          TextButton.icon(
            onPressed: onNext,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const LocalizedText('Next'),
          ),
        ],
      ),
    );
  }
}

class _SourceAttribution extends StatelessWidget {
  const _SourceAttribution();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h, top: 2.h),
      child: const LocalizedText(
        'Hadith data: fawazahmed0/hadith-api',
        style: TextStyle(fontSize: 11, color: Colors.grey),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.message,
    this.onRetry,
    this.retryLabel = 'Retry',
    this.showRetry = true,
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final bool showRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LocalizedText(message, textAlign: TextAlign.center),
            if (showRetry && onRetry != null) ...[
              SizedBox(height: 12.h),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: LocalizedText(retryLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
