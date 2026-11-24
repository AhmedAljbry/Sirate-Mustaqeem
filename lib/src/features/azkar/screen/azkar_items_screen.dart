import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:muslim_data_flutter/muslim_data_flutter.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/util/constants.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../utils/loading_widget.dart';
import '../data/azkar_tracking_repository.dart';
import '../cubit/azkar_items_cubit.dart';
import '../cubit/azkar_categories_cubit.dart';

class AzkarItemsScreen extends StatelessWidget {
  const AzkarItemsScreen({
    super.key,
    required this.chapterId,
    required this.chapterTitle,
    required this.language,
  });

  final int chapterId;
  final String chapterTitle;
  final Language language;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AzkarItemsCubit(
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
  bool _loadingCompletion = true;
  bool _completionLoadFailed = false;
  bool _didLoadCompletion = false;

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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AzkarItemsCubit, AzkarItemsState>(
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
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Text('$completedCount / ${state.items.length}'),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          LinearProgressIndicator(
                            value: state.items.isEmpty
                                ? 0
                                : completedCount / state.items.length,
                          ),
                          if (_completionLoadFailed) ...[
                            SizedBox(height: 6.h),
                            LocalizedText(
                              'Azkar progress could not be loaded.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: kPagePadding,
                        itemCount: state.items.length,
                        separatorBuilder: (_, __) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final item = state.items[index];
                          final arabic = item.item;
                          final translation = item.translation;
                          final reference = item.reference;
                          final isCompleted = _completedItemIds.contains(
                            item.id,
                          );

                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 14.h,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.surface,
                                width: 1.1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (arabic.isNotEmpty)
                                  LocalizedText(
                                    arabic,
                                    textAlign: TextAlign.end,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontFamily: 'Uthman',
                                          height: 1.6,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                if (arabic.isNotEmpty && translation.isNotEmpty)
                                  SizedBox(height: 10.h),
                                if (translation.isNotEmpty)
                                  LocalizedText(
                                    translation,
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(height: 1.4),
                                  ),
                                if (reference.isNotEmpty) ...[
                                  SizedBox(height: 10.h),
                                  LocalizedText(
                                    reference,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.color
                                              ?.withValues(alpha: 0.75),
                                        ),
                                  ),
                                ],
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: TextButton.icon(
                                    onPressed:
                                        _loadingCompletion ||
                                            _completionLoadFailed ||
                                            _pendingItemIds.contains(item.id)
                                        ? null
                                        : () => _toggleCompletion(
                                            item,
                                            state.chapterId,
                                          ),
                                    icon: Icon(
                                      isCompleted
                                          ? Icons.check_circle_rounded
                                          : Icons
                                                .radio_button_unchecked_rounded,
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
    );
  }
}
