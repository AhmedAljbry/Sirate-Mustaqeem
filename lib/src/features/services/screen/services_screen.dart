import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/design/app_design_system.dart';
import '../model/service_entry.dart';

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

  Future<void> _openService(ServiceEntry entry) => entry.open(context);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _searchController.text.trim().toLowerCase();
    final categories = serviceCategories;
    final filtered = serviceCatalog.where((entry) {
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
                          serviceCatalog.firstWhere(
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
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final category in categories)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: AppSpacing.x2,
                            ),
                            child: ChoiceChip(
                              label: LocalizedText(category),
                              selected: _category == category,
                              onSelected: (_) =>
                                  setState(() => _category = category),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_favorites.isNotEmpty &&
                      query.isEmpty &&
                      _category == 'All') ...[
                    SizedBox(height: AppSpacing.x5.h),
                    _SectionTitle(title: 'Favorites'),
                    SizedBox(height: AppSpacing.x2.h),
                    _ServiceGrid(
                      entries: serviceCatalog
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
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: const AppEmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No services found',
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

  final List<ServiceEntry> entries;
  final Set<String> favorites;
  final ValueChanged<ServiceEntry> onOpen;
  final ValueChanged<String> onFavorite;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final columns = (constraints.maxWidth / (145 * textScale))
            .floor()
            .clamp(1, 4);
        return AlignedGridView.count(
          crossAxisCount: columns,
          crossAxisSpacing: AppSpacing.x2,
          mainAxisSpacing: AppSpacing.x2,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            final favorite = favorites.contains(entry.title);
            final theme = Theme.of(context);
            return AppCard(
              onTap: () => onOpen(entry),
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.x3.w,
                AppSpacing.x2.h,
                AppSpacing.x2.w,
                AppSpacing.x3.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.softSurface(context),
                          borderRadius: BorderRadius.circular(
                            AppRadius.small.r,
                          ),
                        ),
                        child: Icon(
                          entry.icon,
                          size: 19.sp,
                          color: AppColors.primaryColor(context),
                        ),
                      ),
                      const Spacer(),
                      AnimatedIconButton(
                        tooltip: context.tr(
                          favorite
                              ? 'Remove from favorites'
                              : 'Add to favorites',
                        ),
                        onPressed: () => onFavorite(entry.title),
                        icon: favorite
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: favorite
                            ? AppColors.gold(context)
                            : AppColors.secondaryText(context),
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  LocalizedText(
                    entry.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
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
