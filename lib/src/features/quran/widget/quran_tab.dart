import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/localization/app_localization.dart';
import '../bloc/tab/tab_bloc.dart';

const _indexGreen = Color(0xFF3D7900);

class QuranTab extends StatelessWidget {
  const QuranTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TabBloc, TabState>(
      builder: (context, state) => Container(
        height: 58.h,
        color: _indexGreen,
        child: Row(
          children: [
            Expanded(
              child: _QuranIndexTab(
                title: context.tr('Surah'),
                selected: state.firstTab,
                onTap: () => _select(context, state, 0, false),
              ),
            ),
            Expanded(
              child: _QuranIndexTab(
                title: context.tr('Juz'),
                selected: !state.firstTab,
                onTap: () => _select(context, state, 1, true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _select(BuildContext context, TabState state, int page, bool isJuz) {
    if (state.firstTab == !isJuz) return;
    state.controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
    context.read<TabBloc>().add(ToggleTab(isJuz));
  }
}

class _QuranIndexTab extends StatelessWidget {
  const _QuranIndexTab({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _indexGreen,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Text(
                  title,
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.55),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Container(
              height: 3.h,
              color: selected ? Colors.white : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}
