import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/util/bloc/location/location_bloc.dart';
import '../../../core/util/constants.dart';
import '../../error/widget/failure_widget.dart';
import '../../utils/loading_widget.dart';
import '../blocs/angle_bloc/angle_bloc.dart';
import '../blocs/qibla_bloc/qibla_bloc.dart';
import '../controller/qibla_controller.dart';
import 'compass.dart';

class QiblaScaffold extends StatefulWidget {
  const QiblaScaffold();

  @override
  State<QiblaScaffold> createState() => _QiblaScaffoldState();
}

class _QiblaScaffoldState extends State<QiblaScaffold> {
  @override
  void didChangeDependencies() {
    BlocProvider.of<QiblaBloc>(
      context,
    ).add(RequestQiblahDirection(BlocProvider.of<LocationBloc>(context).state));
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: LocalizedText('Qiblah Direction')),
      body: BlocBuilder<QiblaBloc, QiblaState>(
        builder: (context, state) {
          return AnimatedSwitcher(
            duration: kAnimationDuration,
            reverseDuration: Duration.zero,
            switchInCurve: kAnimationCurve,
            child: (state is QiblaLoading)
                ? LoadingWidget()
                : (state is QiblaLoaded)
                ? SafeArea(
                    child: Container(
                      width: 1.sw,
                      padding: kPagePadding,
                      child: Column(
                        children: [
                          SizedBox(height: AppSpacing.x4.h),
                          AppCard(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.x5.w,
                              vertical: AppSpacing.x3.h,
                            ),
                            child: Column(
                              children: [
                                LocalizedText(
                                  'Qiblah direction is ',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppColors.secondaryText(context),
                                      ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  '${state.direction.toStringAsFixed(0)}°',
                                  style: AppTypography.tabular(
                                    Theme.of(
                                      context,
                                    ).textTheme.headlineMedium?.copyWith(
                                      color: AppColors.primaryColor(context),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                AppBadgePill(
                                  icon: Icons.explore_outlined,
                                  label: getDirectionText(
                                    state.direction.floor(),
                                  ),
                                  localize: true,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: BlocProvider.value(
                              value: AngleBloc(state.direction),
                              child: Compass(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : (state is QiblaFailed)
                ? SafeArea(
                    child: FailureWidget(state.failure, () {
                      BlocProvider.of<LocationBloc>(
                        context,
                      ).add(InitLocation());
                    }, withAppbar: true),
                  )
                : Container(),
          );
        },
      ),
    );
  }
}
