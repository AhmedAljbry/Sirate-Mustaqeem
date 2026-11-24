import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/constants.dart';
import 'ayat_card.dart';
import 'collection_card.dart';
import 'hadees_card.dart';
import 'worship_progress_card.dart';

class HomeSliverList extends StatefulWidget {
  const HomeSliverList({super.key});

  @override
  State<HomeSliverList> createState() => _HomeSliverListState();
}

class _HomeSliverListState extends State<HomeSliverList> {
  static const _orderKey = 'home_sections_order_v1';
  static const _hiddenKey = 'home_sections_hidden_v1';
  static const _defaultOrder = ['collection', 'ayah', 'hadith'];

  List<String> _order = [..._defaultOrder];
  Set<String> _hidden = {};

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
    'ayah' => AyatCard(),
    'hadith' => HadessCard(),
    _ => const SizedBox.shrink(),
  };

  String _sectionLabel(String section) => switch (section) {
    'collection' => 'Quick services',
    'ayah' => 'Quran Ayat of the Day',
    'hadith' => 'Hadees of the Day',
    _ => section,
  };

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: kPagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const WorshipProgressCard(),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: _customizeLayout,
                icon: const Icon(Icons.tune_rounded),
                label: const LocalizedText('Customize home'),
              ),
            ),
            for (final section in _order)
              if (!_hidden.contains(section)) ...[
                _sectionWidget(section),
                SizedBox(height: AppSpacing.x3.h),
              ],
            SizedBox(height: 120.h),
          ],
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
