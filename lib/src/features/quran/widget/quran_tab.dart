import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../bloc/tab/tab_bloc.dart';

class QuranTab extends StatelessWidget {
  const QuranTab();

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final headerColor = isDark ? AppColors.darkSurface : AppColors.emerald;

    return BlocBuilder<TabBloc, TabState>(
      builder: (context, state) => Container(
        height: 50.h,
        color: headerColor,
        child: Row(
          children: [
            Expanded(
              child: _QuranIndexTab(
                title: context.tr('Surah'),
                selected: state.firstTab,
                headerColor: headerColor,
                onTap: () => _select(context, state, 0, false),
              ),
            ),
            Expanded(
              child: _QuranIndexTab(
                title: context.tr('Juz'),
                selected: !state.firstTab,
                headerColor: headerColor,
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
      duration: AppMotion.effective(context, AppMotion.card),
      curve: AppMotion.curve,
    );
    context.read<TabBloc>().add(ToggleTab(isJuz));
  }
}

class _QuranIndexTab extends StatelessWidget {
  const _QuranIndexTab({
    required this.title,
    required this.selected,
    required this.headerColor,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final Color headerColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final indicatorColor = AppColors.isDark(context)
        ? AppColors.darkPrimary
        : AppColors.darkAccent;

    return Material(
      color: headerColor,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AnimatedDefaultTextStyle(
                  duration: AppMotion.effective(context, AppMotion.selection),
                  style:
                      (Theme.of(context).textTheme.titleMedium ??
                              const TextStyle())
                          .copyWith(
                            color: selected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.6),
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                  child: Text(title),
                ),
              ),
            ),
            AnimatedContainer(
              duration: AppMotion.effective(context, AppMotion.selection),
              curve: AppMotion.curve,
              height: 3.h,
              margin: EdgeInsets.symmetric(horizontal: 28.w),
              decoration: BoxDecoration(
                color: selected ? indicatorColor : Colors.transparent,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadius.pill),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
