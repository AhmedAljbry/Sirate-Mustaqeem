import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database_service.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/design/motivational_celebration.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../../core/util/model/tasbih.dart';
import '../bloc/selected_tasbih/selected_tasbih_bloc.dart';

class SelectedTasbihScreen extends StatelessWidget {
  const SelectedTasbihScreen({super.key, this.inSheet = false});

  final bool inSheet;

  static Future<void> open(
    BuildContext context,
    Tasbih tasbih, {
    bool quick = false,
  }) async {
    final database = context.read<DatabaseBloc>().db;
    if (database == null) return;
    final service = DatabaseService();
    final savedCount = await service.getTasbihProgress(database, tasbih.id);
    final countForTarget = savedCount.clamp(0, tasbih.counter).toInt();
    if (countForTarget != savedCount) {
      await service.saveTasbihProgress(
        database,
        tasbihId: tasbih.id,
        currentCount: countForTarget,
      );
    }
    if (!context.mounted || ModalRoute.isCurrentOf(context) == false) return;

    Widget buildCounter(BuildContext context) => BlocProvider(
      create: (_) => SelectedTasbihBloc(
        tasbih,
        database: database,
        initialCount: countForTarget,
      ),
      child: SelectedTasbihScreen(inSheet: quick),
    );

    if (quick) {
      await showModalBottomSheet<void>(
        context: context,
        builder: buildCounter,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        sheetAnimationStyle: AnimationStyle(
          duration: AppMotion.effective(context, AppMotion.standard),
          reverseDuration: AppMotion.effective(context, AppMotion.quick),
        ),
      );
    } else {
      await Navigator.of(
        context,
      ).push<void>(MaterialPageRoute<void>(builder: buildCounter));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final limit = inSheet ? 180.0 : 248.0;
          final diameter = (constraints.maxWidth - AppSpacing.x8).clamp(
            0.0,
            limit,
          );
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: BlocConsumer<SelectedTasbihBloc, SelectedTasbihState>(
                  listenWhen: (previous, current) {
                    final target = current.tasbih.counter;
                    return target > 0 &&
                        previous.count < target &&
                        current.count >= target;
                  },
                  listener: (context, state) {
                    MotivationalCelebration.show(
                      context,
                      titleAr: 'تقبل الله تسبيحك!',
                      titleEn: 'Tasbih Target Completed!',
                      messageAr:
                          'أتممت ${state.tasbih.counter} تسبيحة، زادك الله قرباً وطمأنينة.',
                      messageEn:
                          'You completed ${state.tasbih.counter} repetitions. Keep up the remembrance!',
                      points: 15,
                      icon: Icons.brightness_7_rounded,
                    );
                  },
                  builder: (context, state) {
                    final bloc = context.read<SelectedTasbihBloc>();
                    final target = state.tasbih.counter;
                    final progress = target <= 0
                        ? 0.0
                        : (state.count / target).clamp(0.0, 1.0);
                    final isCompleted = target > 0 && state.count >= target;
                    final color = isCompleted
                        ? AppSemanticColors.of(context).success
                        : AppColors.primaryColor(context);

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.tasbih.name,
                          textAlign: TextAlign.center,
                          style: AppTypography.quranStyle(
                            context,
                            fontSize: 24,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x5),
                        AppPressableScale(
                          scaleDown: 0.96,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          onTap: () {
                            HapticFeedback.lightImpact();
                            bloc.add(AddCounter());
                          },
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.surface(context),
                              boxShadow: AppShadows.elevated(theme.brightness),
                            ),
                            child: AppProgressRing(
                              progress: progress,
                              size: diameter,
                              strokeWidth: 8,
                              color: color,
                              trackColor: AppColors.softSurface(context),
                              semanticsLabel: state.tasbih.name,
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.x4),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppAnimatedCounter(
                                        value: state.count,
                                        style: theme.textTheme.displayLarge
                                            ?.copyWith(color: color),
                                      ),
                                      Text(
                                        '/ $target',
                                        textDirection: TextDirection.ltr,
                                        style: AppTypography.tabular(
                                          theme.textTheme.titleMedium,
                                        ),
                                      ),
                                      Icon(
                                        isCompleted
                                            ? Icons.check_circle_outline_rounded
                                            : Icons.add_rounded,
                                        color: color,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.x5),
                        Wrap(
                          spacing: AppSpacing.x3,
                          runSpacing: AppSpacing.x2,
                          alignment: WrapAlignment.center,
                          children: [
                            if (!isCompleted)
                              FilledButton.icon(
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  bloc.add(CompleteCounter());
                                },
                                icon: const Icon(Icons.check_circle_rounded),
                                label: Text(
                                  context.isArabic
                                      ? 'إنجاز التسبيح'
                                      : 'Complete Tasbih',
                                ),
                              ),
                            AppSecondaryButton(
                              icon: Icons.refresh_rounded,
                              label: 'Reset',
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                bloc.add(ResetCounter());
                              },
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );

    return inSheet
        ? body
        : Scaffold(
            appBar: AppBar(title: const LocalizedText('Tasbih')),
            body: body,
          );
  }
}
