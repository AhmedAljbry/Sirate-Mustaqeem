import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/app_localization.dart';
import '../../../core/util/constants.dart';
import '../../bottom_tab/bloc/tab/tab_bloc.dart';
import '../bloc/appbar_bloc/appbar_bloc.dart';
import 'appbar_expanded.dart';

class HomeSliverAppbar extends StatelessWidget {
  const HomeSliverAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppbarBloc, AppbarState>(
      builder: (context, state) {
        final brightness = Theme.of(context).brightness;
        final baseOverlay = brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark;
        final collapsedColor = Theme.of(context).scaffoldBackgroundColor;
        final overlay = baseOverlay.copyWith(
          statusBarColor: state.displayAppbar
              ? collapsedColor
              : Colors.transparent,
          statusBarIconBrightness: brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
          statusBarBrightness: brightness == Brightness.dark
              ? Brightness.dark
              : Brightness.light,
        );

        return SliverAppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          systemOverlayStyle: overlay,
          centerTitle: false,
          titleSpacing: 16.w,
          title: AnimatedSwitcher(
            duration: kAnimationDuration,
            switchInCurve: kAnimationCurve,
            reverseDuration: Duration.zero,
            child: state.displayAppbar
                ? LocalizedText(
                    'Sirate Mustaqeem',
                    style: Theme.of(context).textTheme.headlineSmall,
                  )
                : LocalizedText(''),
          ),
          actions: [
            Padding(
              padding: EdgeInsetsDirectional.only(end: 8.w),
              child: IconButton(
                tooltip: context.tr('Notifications and reminders'),
                onPressed: () => context.read<TabBloc>().add(SetTab(4)),
                icon: SvgPicture.asset(
                  'assets/images/home_icon/svg/noti.svg',
                  width: 24.w,
                  colorFilter: ColorFilter.mode(
                    state.displayAppbar
                        ? Theme.of(context).textTheme.bodyMedium!.color!
                        : Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ],
          toolbarHeight: 50,
          collapsedHeight: 50,
          expandedHeight: 0.24.sh,
          elevation: 0,
          pinned: true,
          floating: false,
          snap: false,
          flexibleSpace: FlexibleSpaceBar(
            collapseMode: CollapseMode.pin,
            background: AppBarExpanded(),
          ),
        );
      },
    );
  }
}
