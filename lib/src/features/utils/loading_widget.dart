import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';

import '../../core/design/app_design_system.dart';
import '../../core/localization/app_localization.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Semantics(
          label: context.tr('Loading'),
          child: ExcludeSemantics(
            child: SizedBox.square(
              dimension: AppSpacing.x10 * 2,
              child: LottieBuilder.asset(
                'assets/images/core/json/loading.json',
                animate:
                    AppMotion.effective(context, AppMotion.standard) !=
                    Duration.zero,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
