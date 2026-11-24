import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/design/app_design_system.dart';
import '../../../../routes/routes.dart';
import '../../bookmark/screen/bookmark_screen.dart';
import '../../quran/screen/quran_wird_screen.dart';
import '../../search/screen/search_screen.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  static const _favoritesKey = 'service_center_favorites_v1';
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  Set<String> _favorites = {};
  bool _favoritesLoaded = false;
  String _category = 'All';

  static final _services = <_ServiceEntry>[
    _ServiceEntry(
      'Quran',
      'Worship',
      Icons.menu_book_rounded,
      route: RouteGenerator.quran,
    ),
    _ServiceEntry(
      'Daily Quran Wird',
      'Worship',
      Icons.today_outlined,
      builder: (_) => const QuranWirdScreen(),
    ),
    _ServiceEntry(
      'Salah Tracker',
      'Worship',
      Icons.mosque_outlined,
      route: RouteGenerator.salahTracking,
    ),
    _ServiceEntry(
      'Tasbih',
      'Worship',
      Icons.touch_app_outlined,
      route: RouteGenerator.tasbih,
    ),
    _ServiceEntry(
      'Azkars',
      'Worship',
      Icons.spa_outlined,
      route: RouteGenerator.azkar,
    ),
    _ServiceEntry(
      'Fasting Tracker',
      'Worship',
      Icons.nightlight_outlined,
      route: RouteGenerator.fastingTracker,
    ),
    _ServiceEntry(
      'Prayer Timing',
      'Islamic Tools',
      Icons.schedule_rounded,
      route: RouteGenerator.prayerTimingPage,
    ),
    _ServiceEntry(
      'Qibla',
      'Islamic Tools',
      Icons.explore_outlined,
      route: RouteGenerator.qibla,
    ),
    _ServiceEntry(
      'Zakat Calculator',
      'Islamic Tools',
      Icons.calculate_outlined,
      route: RouteGenerator.zakatCalculator,
    ),
    _ServiceEntry(
      'Hadith',
      'Islamic Knowledge',
      Icons.menu_book_outlined,
      route: RouteGenerator.hadith,
    ),
    _ServiceEntry(
      'Dua',
      'Islamic Knowledge',
      Icons.volunteer_activism_outlined,
      route: RouteGenerator.dua,
    ),
    _ServiceEntry(
      'Names of Allah',
      'Islamic Knowledge',
      Icons.auto_awesome_outlined,
      route: RouteGenerator.allahName,
    ),
    _ServiceEntry(
      'Quran Search',
      'Saved and search',
      Icons.search_rounded,
      builder: (_) => const SearchScreen(),
    ),
    _ServiceEntry(
      'Bookmarks',
      'Saved and search',
      Icons.bookmark_border_rounded,
      builder: (_) => const BookmarkScreen(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _favorites = preferences.getStringList(_favoritesKey)?.toSet() ?? {};
      _favoritesLoaded = true;
    });
  }

  Future<void> _toggleFavorite(String title) async {
    final next = {..._favorites};
    if (!next.add(title)) next.remove(title);
    setState(() => _favorites = next);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_favoritesKey, next.toList()..sort());
  }

  Future<void> _openService(_ServiceEntry entry) async {
    if (entry.route != null) {
      await Navigator.of(context).pushNamed(entry.route!);
      return;
    }
    final pageBuilder = entry.builder;
    if (pageBuilder != null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: pageBuilder));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _searchController.text.trim().toLowerCase();
    final categories = [
      'All',
      'Worship',
      'Islamic Tools',
      'Islamic Knowledge',
      'Saved and search',
    ];
    final filtered = _services.where((entry) {
      final matchesCategory = _category == 'All' || entry.category == _category;
      final matchesQuery =
          query.isEmpty ||
          context.tr(entry.title).toLowerCase().contains(query) ||
          entry.title.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.x4,
                AppSpacing.x5,
                AppSpacing.x4,
                120.h,
              ),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: LocalizedText(
                          'Services',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: context.tr('Open Quran search'),
                        onPressed: () => _openService(
                          _services.firstWhere(
                            (entry) => entry.title == 'Quran Search',
                          ),
                        ),
                        icon: const Icon(Icons.search_rounded),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.x3.h),
                  TextField(
                    controller: _searchController,
                    focusNode: _searchFocus,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: context.tr('Find a service'),
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: context.tr('Clear'),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.x3.h),
                  SizedBox(
                    height: 42.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, _) =>
                          SizedBox(width: AppSpacing.x2.w),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return ChoiceChip(
                          label: LocalizedText(category),
                          selected: _category == category,
                          onSelected: (_) =>
                              setState(() => _category = category),
                        );
                      },
                    ),
                  ),
                  if (_favorites.isNotEmpty &&
                      query.isEmpty &&
                      _category == 'All') ...[
                    SizedBox(height: AppSpacing.x5.h),
                    _SectionTitle(title: 'Favorites'),
                    SizedBox(height: AppSpacing.x2.h),
                    _ServiceGrid(
                      entries: _services
                          .where((entry) => _favorites.contains(entry.title))
                          .toList(),
                      favorites: _favorites,
                      onOpen: _openService,
                      onFavorite: _toggleFavorite,
                    ),
                  ],
                  for (final category in categories.skip(1))
                    if (filtered.any(
                      (entry) => entry.category == category,
                    )) ...[
                      SizedBox(height: AppSpacing.x5.h),
                      _SectionTitle(title: category),
                      SizedBox(height: AppSpacing.x2.h),
                      _ServiceGrid(
                        entries: filtered
                            .where((entry) => entry.category == category)
                            .toList(),
                        favorites: _favorites,
                        onOpen: _openService,
                        onFavorite: _toggleFavorite,
                      ),
                    ],
                  if (filtered.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 48.h),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 40.sp,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          SizedBox(height: AppSpacing.x2.h),
                          LocalizedText(
                            'No services found',
                            style: theme.textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  if (!_favoritesLoaded)
                    const LinearProgressIndicator(minHeight: 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceEntry {
  const _ServiceEntry(
    this.title,
    this.category,
    this.icon, {
    this.route,
    this.builder,
  });

  final String title;
  final String category;
  final IconData icon;
  final String? route;
  final WidgetBuilder? builder;
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => LocalizedText(
    title,
    style: Theme.of(
      context,
    ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
  );
}

class _ServiceGrid extends StatelessWidget {
  const _ServiceGrid({
    required this.entries,
    required this.favorites,
    required this.onOpen,
    required this.onFavorite,
  });

  final List<_ServiceEntry> entries;
  final Set<String> favorites;
  final ValueChanged<_ServiceEntry> onOpen;
  final ValueChanged<String> onFavorite;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 800
            ? 4
            : constraints.maxWidth >= 560
            ? 3
            : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entries.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: 148,
            crossAxisSpacing: AppSpacing.x2.w,
            mainAxisSpacing: AppSpacing.x2.h,
          ),
          itemBuilder: (context, index) {
            final entry = entries[index];
            final favorite = favorites.contains(entry.title);
            final theme = Theme.of(context);
            return Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onOpen(entry),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.x3.w,
                    AppSpacing.x2.h,
                    AppSpacing.x2.w,
                    AppSpacing.x2.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38.w,
                            height: 38.w,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(
                                AppRadius.small,
                              ),
                            ),
                            child: Icon(
                              entry.icon,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: context.tr(
                              favorite
                                  ? 'Remove from favorites'
                                  : 'Add to favorites',
                            ),
                            onPressed: () => onFavorite(entry.title),
                            icon: Icon(
                              favorite
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: favorite
                                  ? theme.colorScheme.secondary
                                  : theme.colorScheme.onSurfaceVariant,
                              size: 21,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      LocalizedText(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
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
}
