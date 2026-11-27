import 'package:material_ui/material_ui.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/error/failures.dart';
import '../../../core/util/constants.dart';
import 'local_failure_content.dart';
import 'remote_failure_content.dart';

class FailureWidget extends StatelessWidget {
  const FailureWidget(
    this.failure,
    this.refreshFunction, {
    this.withAppbar = false,
  });

  final Failure failure;
  final void Function() refreshFunction;
  final bool withAppbar;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        refreshFunction();
      },
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: kPagePadding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (failure is RemoteFailure)
                        RemoteFailureContent(failure as RemoteFailure),
                      if (failure is LocalFailure)
                        LocalFailureContent(failure as LocalFailure),
                      const SizedBox(height: AppSpacing.x3),
                      OutlinedButton.icon(
                        onPressed: refreshFunction,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const LocalizedText('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
