import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/design/app_design_system.dart';
import '../../../../routes/routes.dart';
import '../../bottom_tab/bloc/tab/tab_bloc.dart';
import '../../home/widget/worship_progress_card.dart';

class WorshipDashboardScreen extends StatelessWidget {
  const WorshipDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                  LocalizedText(
                    'Worship dashboard',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: AppSpacing.x1.h),
                  LocalizedText(
                    'Resume your worship from here.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: AppSpacing.x5.h),
                  const WorshipProgressCard(),
                  SizedBox(height: AppSpacing.x5.h),
                  LocalizedText(
                    'Continue activities',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: AppSpacing.x3.h),
                  _WorshipAction(
                    icon: Icons.menu_book_rounded,
                    title: 'Quran',
                    subtitle: 'Continue your Quran reading and Wird',
                    onTap: () => context.read<TabBloc>().add(const SetTab(1)),
                  ),
                  _WorshipAction(
                    icon: Icons.mosque_outlined,
                    title: 'Salah Tracker',
                    subtitle: 'View and update your prayer records',
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(RouteGenerator.salahTracking),
                  ),
                  _WorshipAction(
                    icon: Icons.touch_app_outlined,
                    title: 'Tasbih',
                    subtitle: 'Continue your saved counter',
                    onTap: () =>
                        Navigator.of(context).pushNamed(RouteGenerator.tasbih),
                  ),
                  _WorshipAction(
                    icon: Icons.spa_outlined,
                    title: 'Azkars',
                    subtitle: 'Open daily remembrance and track completion',
                    onTap: () =>
                        Navigator.of(context).pushNamed(RouteGenerator.azkar),
                  ),
                  _WorshipAction(
                    icon: Icons.nightlight_outlined,
                    title: 'Fasting Tracker',
                    subtitle: 'Review your locally saved fasting days',
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(RouteGenerator.fastingTracker),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorshipAction extends StatelessWidget {
  const _WorshipAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.only(bottom: AppSpacing.x2.h),
      child: ListTile(
        onTap: onTap,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.x4.w,
          vertical: AppSpacing.x1.h,
        ),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          foregroundColor: theme.colorScheme.primary,
          child: Icon(icon),
        ),
        title: LocalizedText(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: LocalizedText(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Icon(
          context.isArabic
              ? Icons.chevron_left_rounded
              : Icons.chevron_right_rounded,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
