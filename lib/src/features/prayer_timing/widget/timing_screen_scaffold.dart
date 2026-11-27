import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/util/bloc/location/location_bloc.dart';
import '../../../core/util/bloc/prayer_timing_bloc/timing_bloc.dart';
import '../../../../routes/routes.dart';
import '../../error/widget/failure_widget.dart';
import '../../utils/loading_widget.dart';
import 'success_widget.dart';

class TimingScreenScaffold extends StatelessWidget {
  const TimingScreenScaffold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const LocalizedText('Prayer Timing'),
        actions: [
          IconButton(
            tooltip: context.tr('Prayer time settings'),
            onPressed: () => Navigator.of(
              context,
            ).pushNamed(RouteGenerator.prayerTimeSettings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: BlocBuilder<TimingBloc, TimingState>(
        builder: (context, state) {
          return AnimatedSwitcher(
            duration: AppMotion.effective(context, AppMotion.standard),
            reverseDuration: Duration.zero,
            switchInCurve: AppMotion.curve,
            child: (state is TimingLoading)
                ? LoadingWidget()
                : (state is TimingLoaded)
                ? SuccessWidget(state.timing)
                : (state is TimingFailed)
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
