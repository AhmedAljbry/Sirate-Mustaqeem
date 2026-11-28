import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../bloc/tab/tab_bloc.dart';

class SiratNavigationBar extends StatelessWidget {
  const SiratNavigationBar();

  @override
  Widget build(BuildContext context) {
    final border = AppColors.border(context);
    final duration = AppMotion.effective(context, AppMotion.selection);

    return BlocBuilder<TabBloc, TabState>(
      builder: (context, state) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface(context),
            border: Border(
              top: BorderSide(
                color: border.withValues(
                  alpha: AppColors.isDark(context) ? 0.8 : 0.9,
                ),
                width: 1,
              ),
            ),
          ),
          child: NavigationBar(
            selectedIndex: state.index,
            animationDuration: AppMotion.effective(context, AppMotion.standard),
            onDestinationSelected: (index) {
              BlocProvider.of<TabBloc>(context).add(SetTab(index));
            },
            destinations: [
              _buildDestination(
                context,
                index: 0,
                selectedIndex: state.index,
                duration: duration,
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: 'Home',
              ),
              _buildDestination(
                context,
                index: 1,
                selectedIndex: state.index,
                duration: duration,
                icon: Icons.menu_book_outlined,
                selectedIcon: Icons.menu_book_rounded,
                label: 'Quran',
              ),
              _buildDestination(
                context,
                index: 2,
                selectedIndex: state.index,
                duration: duration,
                icon: Icons.auto_awesome_outlined,
                selectedIcon: Icons.auto_awesome_rounded,
                label: 'My Worship',
              ),
              _buildDestination(
                context,
                index: 3,
                selectedIndex: state.index,
                duration: duration,
                icon: Icons.grid_view_outlined,
                selectedIcon: Icons.grid_view_rounded,
                label: 'Services',
              ),
              _buildDestination(
                context,
                index: 4,
                selectedIndex: state.index,
                duration: duration,
                icon: Icons.mosque_outlined,
                selectedIcon: Icons.mosque_rounded,
                label: 'Prayer',
              ),
            ],
          ),
        );
      },
    );
  }

  NavigationDestination _buildDestination(
    BuildContext context, {
    required int index,
    required int selectedIndex,
    required Duration duration,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    final isSelected = index == selectedIndex;
    return NavigationDestination(
      icon: AnimatedScale(
        scale: isSelected ? 1.08 : 1.0,
        duration: duration,
        curve: AppMotion.curve,
        child: Icon(icon),
      ),
      selectedIcon: AnimatedScale(
        scale: 1.08,
        duration: duration,
        curve: AppMotion.curve,
        child: Icon(selectedIcon),
      ),
      label: context.tr(label),
    );
  }
}
