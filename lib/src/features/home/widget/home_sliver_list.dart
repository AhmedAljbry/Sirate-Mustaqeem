import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/localized_text.dart';
import '../../bottom_tab/bloc/tab/tab_bloc.dart';
import 'appbar_expanded.dart';
import 'ayat_card.dart';
import 'collection_card.dart';
import 'daily_azkar_tasbih_cards.dart';
import 'hadees_card.dart';
import 'personal_progress_card.dart';
import 'unlogged_prayer_banner.dart';
import 'worship_progress_card.dart';

class HomeSliverList extends StatefulWidget {
  const HomeSliverList({super.key});

  @override
  State<HomeSliverList> createState() => _HomeSliverListState();
}

class _HomeSliverListState extends State<HomeSliverList> {
  static const _orderKey = 'home_sections_order_v3';
  static const _hiddenKey = 'home_sections_hidden_v1';
  static const _defaultOrder = [
    'ayah',
    'hadith',
    'azkar',
    'tasbih',
    'collection',
  ];

  List<String> _order = [..._defaultOrder];
  Set<String> _hidden = {};
  late final _ayah = AyatCard();

  @override
  void initState() {
    super.initState();
    _loadLayout();
  }

  Future<void> _loadLayout() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedOrder = preferences.getStringList(_orderKey) ?? const [];
      final validOrder = savedOrder
          .where(_defaultOrder.contains)
          .toSet()
          .toList();
      for (final section in _defaultOrder) {
        if (!validOrder.contains(section)) validOrder.add(section);
      }
      final savedHidden = (preferences.getStringList(_hiddenKey) ?? const [])
          .where(_defaultOrder.contains)
          .toSet();
      if (!mounted) return;
      setState(() {
        _order = validOrder;
        _hidden = savedHidden;
      });
    } catch (_) {
      // The default home layout stays usable if local preferences are unavailable.
    }
  }

  Future<void> _customizeLayout() async {
    final order = [..._order];
    final hidden = {..._hidden};
    final result = await showDialog<_HomeLayoutSelection>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const LocalizedText('Customize home'),
          content: SizedBox(
            width: 420,
            height: 300,
            child: ReorderableListView.builder(
              itemCount: order.length,
              // Keep compatibility with Flutter 3.38.
              // ignore: deprecated_member_use
              onReorder: (oldIndex, newIndex) {
                setDialogState(() {
                  if (newIndex > oldIndex) newIndex--;
                  final item = order.removeAt(oldIndex);
                  order.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                final section = order[index];
                return ListTile(
                  key: ValueKey(section),
                  contentPadding: EdgeInsets.zero,
                  leading: ReorderableDragStartListener(
                    index: index,
                    child: const Icon(Icons.drag_handle_rounded),
                  ),
                  title: LocalizedText(_sectionLabel(section)),
                  trailing: Switch.adaptive(
                    value: !hidden.contains(section),
                    onChanged: (visible) => setDialogState(() {
                      if (visible) {
                        hidden.remove(section);
                      } else {
                        hidden.add(section);
                      }
                    }),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () => setDialogState(() {
                order
                  ..clear()
                  ..addAll(_defaultOrder);
                hidden.clear();
              }),
              icon: const Icon(Icons.restart_alt_rounded),
              label: const LocalizedText('Restore defaults'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const LocalizedText('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(
                dialogContext,
              ).pop(_HomeLayoutSelection(order: order, hidden: hidden)),
              child: const LocalizedText('Save'),
            ),
          ],
        ),
      ),
    );

    if (result == null || !mounted) return;
    setState(() {
      _order = result.order;
      _hidden = result.hidden;
    });
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setStringList(_orderKey, _order);
      await preferences.setStringList(_hiddenKey, _hidden.toList());
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: LocalizedText('Could not save home layout.')),
      );
    }
  }

  Widget _sectionWidget(String section) => switch (section) {
    'collection' => const CollectionCard(),
    'ayah' => _ayah,
    'hadith' => const HadessCard(),
    'azkar' => const DailyAzkarHomeCard(),
    'tasbih' => const DailyTasbihHomeCard(),
    _ => const SizedBox.shrink(),
  };

  String _sectionLabel(String section) => switch (section) {
    'collection' => 'All services',
    'ayah' => 'Quran Ayat of the Day',
    'hadith' => 'Hadees of the Day',
    'azkar' => 'Daily Azkar',
    'tasbih' => 'Daily Tasbih',
    _ => section,
  };

  @override
  Widget build(BuildContext context) {
    return SliverList.list(
      children: [
        const _HomeSection(child: UnloggedPrayerBanner()),
        const _HomeSection(
          topGap: AppSpacing.x2,
          child: AppBarExpanded(),
        ),
        const _HomeSection(
          topGap: AppSpacing.sectionGap,
          child: WorshipProgressCard(compact: true),
        ),
        _HomeSection(
          topGap: AppSpacing.sectionGap,
          child: Row(
            children: [
              const Expanded(child: AppSectionHeader(title: 'Explore')),
              Flexible(
                child: TextButton.icon(
                  onPressed: _customizeLayout,
                  icon: Icon(Icons.tune_rounded, size: 16.sp),
                  label: const LocalizedText('Customize home'),
                ),
              ),
            ],
          ),
        ),
        for (final section in _order)
          if (!_hidden.contains(section))
            _HomeSection(
              key: ValueKey(section),
              topGap: AppSpacing.x3,
              child: _sectionWidget(section),
            ),
        const _HomeSection(
          key: ValueKey('personal-progress'),
          topGap: AppSpacing.sectionGap,
          child: PersonalProgressCard(),
        ),
        _HomeSection(
          key: const ValueKey('all-services'),
          topGap: AppSpacing.x3,
          child: AppCard(
            onTap: () => context.read<TabBloc>().add(const SetTab(3)),
            child: const AppSectionHeader(
              icon: Icons.grid_view_rounded,
              title: 'Services',
              trailing: Icon(Icons.arrow_forward_rounded),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.x6 + MediaQuery.paddingOf(context).bottom),
      ],
    );
  }
}

class _HomeSection extends StatelessWidget {
  const _HomeSection({super.key, this.topGap = 0, required this.child});

  final double topGap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.maxContentWidth,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.page,
            topGap,
            AppSpacing.page,
            0,
          ),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

class _HomeLayoutSelection {
  const _HomeLayoutSelection({required this.order, required this.hidden});

  final List<String> order;
  final Set<String> hidden;
}
