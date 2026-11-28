import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../../routes/routes.dart';

class HomeSliverAppbar extends StatelessWidget {
  const HomeSliverAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      titleSpacing: AppSpacing.page,
      title: LocalizedText(
        'Sirate Mustaqeem',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      actions: [
        PopupMenuButton<_HomeAppBarAction>(
          tooltip: context.tr('Settings'),
          icon: const Icon(Icons.settings_outlined),
          onSelected: (action) {
            switch (action) {
              case _HomeAppBarAction.prayerTime:
                Navigator.of(
                  context,
                ).pushNamed(RouteGenerator.prayerTimeSettings);
              case _HomeAppBarAction.app:
                Navigator.of(context).pushNamed(RouteGenerator.setting);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: _HomeAppBarAction.prayerTime,
              child: const LocalizedText('Prayer time settings'),
            ),
            PopupMenuItem(
              value: _HomeAppBarAction.app,
              child: const LocalizedText('Settings'),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.x3),
          child: AnimatedIconButton(
            tooltip: context.tr('Notifications and reminders'),
            onPressed: () =>
                Navigator.of(context).pushNamed(RouteGenerator.setting),
            backgroundColor: AppColors.softSurface(context),
            color: AppColors.primaryColor(context),
            icon: Icons.notifications_none_rounded,
          ),
        ),
      ],
    );
  }
}

enum _HomeAppBarAction { prayerTime, app }
