import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:muslim_data_flutter/muslim_data_flutter.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/util/constants.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/design/motivational_celebration.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/language_cubit.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../../core/util/controller/share_controller.dart';
import '../../utils/loading_widget.dart';
import '../data/azkar_tracking_repository.dart';
import '../cubit/azkar_items_cubit.dart';
import '../cubit/azkar_categories_cubit.dart';
import '../widget/azkar_language.dart';
import '../widget/azkar_speech_button.dart';

class AzkarItemsScreen extends StatelessWidget {
  const AzkarItemsScreen({
    super.key,
    required this.categoryId,
    required this.chapterId,
    required this.chapterTitle,
    required this.language,
  });

  final int categoryId;
  final int chapterId;
  final String chapterTitle;
  final Language language;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AzkarItemsCubit(
        categoryId: categoryId,
        chapterId: chapterId,
        chapterTitle: chapterTitle,
        language: language,
      )..load(),
      child: const _AzkarItemsView(),
    );
  }
}

class _AzkarItemsView extends StatefulWidget {
  const _AzkarItemsView();

  @override
  State<_AzkarItemsView> createState() => _AzkarItemsViewState();
}

class _AzkarItemsViewState extends State<_AzkarItemsView> {
  final Set<int> _completedItemIds = {};
  final Set<int> _pendingItemIds = {};
  final Map<int, int> _repeatCounts = {};
  bool _loadingCompletion = true;
  bool _completionLoadFailed = false;
  bool _didLoadCompletion = false;
  bool _hideCompleted = false;

  static int _targetCountFor(AzkarItem item) {
    final combined = '${item.item} ${item.translation} ${item.reference}';
    final normalized = combined
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9');

    final numericMatch = RegExp(
      r'\b(\d{1,3})\s*(?:مرة|مرات|times?|x)\b',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (numericMatch != null) {
      final parsed = int.tryParse(numericMatch.group(1)!);
      if (parsed != null && parsed > 0) return parsed;
    }

    final parenMatch = RegExp(r'\((\d{1,3})\)').firstMatch(normalized);
    if (parenMatch != null) {
      final parsed = int.tryParse(parenMatch.group(1)!);
      if (parsed != null && parsed > 0 && parsed <= 200) return parsed;
    }

    final lower = normalized.toLowerCase();
    if (normalized.contains('مائة مرة') ||
        normalized.contains('مئة مرة') ||
        lower.contains('hundred times')) {
      return 100;
    }
    if (normalized.contains('ثلاثا وثلاثين') ||
        normalized.contains('ثلاثاً وثلاثين') ||
        normalized.contains('ثلاث وثلاثين')) {
      return 33;
    }
    if (normalized.contains('أربعا وثلاثين') ||
        normalized.contains('أربعاً وثلاثين')) {
      return 34;
    }
    if (normalized.contains('عشر مرات') ||
        normalized.contains('عشراً') ||
        lower.contains('ten times')) {
      return 10;
    }
    if (normalized.contains('سبع مرات') || lower.contains('seven times')) {
      return 7;
    }
    if (normalized.contains('أربع مرات') || lower.contains('four times')) {
      return 4;
    }
    if (normalized.contains('ثلاث مرات') ||
        normalized.contains('ثلاثا') ||
        normalized.contains('ثلاثاً') ||
        lower.contains('three times') ||
        lower.contains('thrice')) {
      return 3;
    }
    return 1;
  }

  @override
  void dispose() {
    unawaited(AzkarSpeechService.instance.stop());
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoadCompletion) return;
    _didLoadCompletion = true;
    final database = context.read<DatabaseBloc>().db;
    if (database == null) {
      _loadingCompletion = false;
      _completionLoadFailed = true;
      return;
    }
    _loadCompletion(database);
  }

  Future<void> _loadCompletion(Database database) async {
    try {
      final completed = await AzkarTrackingRepository(database)
          .getCompletedItemIds(
            chapterId: context.read<AzkarItemsCubit>().state.chapterId,
          );
      if (!mounted) return;
      setState(() {
        _completedItemIds
          ..clear()
          ..addAll(completed);
        _loadingCompletion = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingCompletion = false;
        _completionLoadFailed = true;
      });
    }
  }

  Future<void> _toggleCompletion(AzkarItem item, int chapterId) async {
    final database = context.read<DatabaseBloc>().db;
    if (database == null ||
        _loadingCompletion ||
        _completionLoadFailed ||
        _pendingItemIds.contains(item.id)) {
      return;
    }
    setState(() => _pendingItemIds.add(item.id));
    try {
      final isCompleted = await AzkarTrackingRepository(
        database,
      ).toggleItem(chapterId: chapterId, itemId: item.id);
      if (!mounted) return;
      setState(() {
        if (isCompleted) {
          _completedItemIds.add(item.id);
        } else {
          _completedItemIds.remove(item.id);
        }
      });
      if (isCompleted) {
        final items = context.read<AzkarItemsCubit>().state.items;
        final allCompleted =
            items.isNotEmpty &&
            items.every((entry) => _completedItemIds.contains(entry.id));
        if (allCompleted) {
          unawaited(
            MotivationalCelebration.show(
              context,
              titleAr: 'أحسنت! أنهيت الأذكار',
              titleEn: 'Well done! Azkar completed',
              messageAr:
                  'بارك الله فيك، أتممت أذكار هذا القسم كاملة. جعلها الله في ميزان حسناتك!',
              messageEn:
                  'May Allah bless you! You completed all Azkar in this section.',
              points: 25,
              icon: Icons.auto_awesome_rounded,
            ),
          );
        } else {
          unawaited(
            MotivationalCelebration.show(
              context,
              titleAr: 'تم إتمام الذكر',
              titleEn: 'Dhikr completed',
              messageAr:
                  'ألا بذكر الله تطمئن القلوب — استمر على هذا الخير!',
              messageEn:
                  'In the remembrance of Allah do hearts find rest — keep going!',
              points: 5,
              icon: Icons.volunteer_activism_rounded,
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not save Azkar progress.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _pendingItemIds.remove(item.id));
    }
  }

  Future<void> _completeAll(List<AzkarItem> items, int chapterId) async {
    final database = context.read<DatabaseBloc>().db;
    if (database == null || _loadingCompletion || _completionLoadFailed) return;
    final remaining = items
        .where((item) => !_completedItemIds.contains(item.id))
        .toList(growable: false);
    if (remaining.isEmpty) return;

    final repo = AzkarTrackingRepository(database);
    for (final item in remaining) {
      await repo.toggleItem(chapterId: chapterId, itemId: item.id);
    }
    if (!mounted) return;
    setState(() {
      for (final item in remaining) {
        _completedItemIds.add(item.id);
      }
    });
    unawaited(
      MotivationalCelebration.show(
        context,
        titleAr: 'أحسنت! أنهيت الأذكار',
        titleEn: 'Well done! Azkar completed',
        messageAr:
            'بارك الله فيك، أتممت أذكار هذا القسم كاملة وأُضيفت لعباداتك!',
        messageEn:
            'May Allah bless you! All Azkar completed and added to My Worship.',
        points: 25,
        icon: Icons.auto_awesome_rounded,
      ),
    );
  }

  void _incrementRepeat(AzkarItem item, int chapterId, int targetCount) {
    unawaited(HapticFeedback.lightImpact());
    final nextCount = (_repeatCounts[item.id] ?? 0) + 1;
    setState(() => _repeatCounts[item.id] = nextCount);
    if (nextCount >= targetCount && !_completedItemIds.contains(item.id)) {
      unawaited(HapticFeedback.mediumImpact());
      unawaited(_toggleCompletion(item, chapterId));
    }
  }

  void _resetRepeat(int itemId) {
    setState(() => _repeatCounts.remove(itemId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LanguageCubit, Locale>(
      listener: (context, locale) {
        final nextLanguage = azkarLanguageForLocale(locale);
        if (context.read<AzkarItemsCubit>().state.language != nextLanguage) {
          context.read<AzkarItemsCubit>().load(language: nextLanguage);
        }
      },
      child: BlocBuilder<AzkarItemsCubit, AzkarItemsState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(title: LocalizedText(state.chapterTitle)),
            body: SafeArea(
              child: Builder(
                builder: (context) {
                  if (state.status == AzkarLoadStatus.loading ||
                      state.status == AzkarLoadStatus.initial) {
                    return const LoadingWidget();
                  }
                  if (state.status == AzkarLoadStatus.error) {
                    return Center(
                      child: LocalizedText(
                        state.errorMessage ?? 'Something went wrong.',
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  if (state.items.isEmpty) {
                    return Center(
                      child: LocalizedText(
                        'No Azkars found.',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    );
                  }

                  final completedCount = state.items
                      .where((item) => _completedItemIds.contains(item.id))
                      .length;
                  final visibleItems = _hideCompleted
                      ? state.items
                            .where(
                              (item) => !_completedItemIds.contains(item.id),
                            )
                            .toList(growable: false)
                      : state.items;
                  return Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: LocalizedText(
                                    'Daily Azkar progress',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Text('$completedCount / ${state.items.length}'),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            AppProgressBar(
                              progress: completedCount / state.items.length,
                              semanticsLabel: context.tr(
                                'Daily Azkar progress',
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Row(
                              children: [
                                FilterChip(
                                  selected: _hideCompleted,
                                  label: const LocalizedText('Hide completed'),
                                  onSelected: (selected) {
                                    setState(() => _hideCompleted = selected);
                                  },
                                ),
                                const Spacer(),
                                if (completedCount < state.items.length)
                                  FilledButton.icon(
                                    onPressed:
                                        _loadingCompletion ||
                                            _completionLoadFailed
                                        ? null
                                        : () => _completeAll(
                                            state.items,
                                            state.chapterId,
                                          ),
                                    icon: const Icon(
                                      Icons.check_circle_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      context.isArabic
                                          ? 'إنجاز الأذكار'
                                          : 'Complete All',
                                    ),
                                  ),
                                if (_repeatCounts.isNotEmpty)
                                  TextButton.icon(
                                    onPressed: () {
                                      setState(() => _repeatCounts.clear());
                                    },
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                    ),
                                    label: const LocalizedText('Reset'),
                                  ),
                              ],
                            ),
                            if (_completionLoadFailed) ...[
                              SizedBox(height: 6.h),
                              LocalizedText(
                                'Azkar progress could not be loaded.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Expanded(
                        child: visibleItems.isEmpty
                            ? Center(
                                child: LocalizedText(
                                  'All Azkar in this chapter are completed!',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              )
                            : ListView.separated(
                                padding: kPagePadding,
                                itemCount: visibleItems.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 12.h),
                                itemBuilder: (context, index) {
                                  final item = visibleItems[index];
                                  final arabic = item.item;
                                  final translation = item.translation;
                                  final reference = item.reference;
                                  final isCompleted = _completedItemIds
                                      .contains(item.id);
                                  final targetCount = _targetCountFor(item);
                                  final currentCount =
                                      _repeatCounts[item.id] ?? 0;
                                  final remaining = math.max(
                                    0,
                                    targetCount - currentCount,
                                  );
                                  final itemProgress =
                                      (currentCount / targetCount)
                                          .clamp(0.0, 1.0)
                                          .toDouble();

                            return AppCard(
                              padding: EdgeInsets.all(16.w),
                              borderRadius: BorderRadius.circular(
                                AppRadius.card.r,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 34.w,
                                        height: 34.w,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.softSurface(context),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          '${index + 1}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge
                                              ?.copyWith(
                                                color: AppColors.primaryColor(
                                                  context,
                                                ),
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
                                          vertical: 4.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryColor(
                                            context,
                                          ).withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          context.isArabic
                                              ? (targetCount == 1
                                                    ? 'يُقرأ مرة واحدة'
                                                    : 'يُقرأ $targetCount مرات')
                                              : (targetCount == 1
                                                    ? 'Read 1 time'
                                                    : 'Read $targetCount times'),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: AppColors.primaryColor(
                                                  context,
                                                ),
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      const Spacer(),
                                      if (arabic.isNotEmpty)
                                        AzkarSpeechButton(
                                          id: 'azkar_${state.chapterId}_${item.id}',
                                          text: arabic,
                                          label: 'Listen to dhikr',
                                        ),
                                    ],
                                  ),
                                  if (arabic.isNotEmpty) ...[
                                    SizedBox(height: 10.h),
                                    Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14.w,
                                        vertical: 18.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.softSurface(context),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.medium.r,
                                        ),
                                        border: Border.all(
                                          color: AppColors.border(context),
                                        ),
                                      ),
                                      child: LocalizedText(
                                        arabic,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              fontFamily: 'Uthman',
                                              height: 1.8,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.text(context),
                                            ),
                                      ),
                                    ),
                                  ],
                                  if (!context.isArabic &&
                                      translation.isNotEmpty) ...[
                                    SizedBox(height: 12.h),
                                    LocalizedText(
                                      'Meaning',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: AppColors.secondaryText(
                                              context,
                                            ),
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    SizedBox(height: 4.h),
                                    LocalizedText(
                                      translation,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            height: 1.55,
                                            color: AppColors.text(context),
                                          ),
                                    ),
                                  ],
                                  if (reference.isNotEmpty) ...[
                                    SizedBox(height: 12.h),
                                    Container(
                                      height: 1,
                                      color: AppColors.border(context),
                                    ),
                                    SizedBox(height: 10.h),
                                    LocalizedText(
                                      reference,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.primaryColor(
                                              context,
                                            ),
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                  SizedBox(height: 8.h),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: isCompleted ? 1.0 : itemProgress,
                                      minHeight: 5.h,
                                      backgroundColor: AppColors.border(
                                        context,
                                      ),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primaryColor(context),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Row(
                                    children: [
                                      IconButton(
                                        tooltip: context.tr('Share dhikr'),
                                        onPressed: () => onShare(
                                          [arabic, translation, reference]
                                              .where((text) => text.isNotEmpty)
                                              .join('\n\n'),
                                        ),
                                        icon: Icon(
                                          Icons.share_rounded,
                                          color: AppColors.primaryColor(
                                            context,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: context.tr('Reset count'),
                                        onPressed: currentCount == 0
                                            ? null
                                            : () => _resetRepeat(item.id),
                                        icon: const Icon(Icons.refresh_rounded),
                                      ),
                                      const Spacer(),
                                      FilledButton.icon(
                                        onPressed: () => _incrementRepeat(
                                          item,
                                          state.chapterId,
                                          targetCount,
                                        ),
                                        icon: const Icon(
                                          Icons.touch_app_rounded,
                                        ),
                                        label: Text(
                                          context.isArabic
                                              ? '$currentCount / $targetCount (المتبقي $remaining)'
                                              : '$currentCount / $targetCount ($remaining left)',
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8.h),
                                  Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: FilledButton.tonalIcon(
                                      onPressed:
                                          _loadingCompletion ||
                                              _completionLoadFailed ||
                                              _pendingItemIds.contains(item.id)
                                          ? null
                                          : () => _toggleCompletion(
                                              item,
                                              state.chapterId,
                                            ),
                                      icon: AnimatedSuccessIndicator(
                                        completed: isCompleted,
                                      ),
                                      label: LocalizedText(
                                        isCompleted
                                            ? 'Completed today'
                                            : 'Mark as completed',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
