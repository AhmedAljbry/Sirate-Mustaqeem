import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class QuranWirdState extends Equatable {
  const QuranWirdState({
    this.isActive = false,
    this.pagesPerDay = 20,
    this.startPage = 1,
    this.targetDays = 30,
    this.startedAt,
    this.nextPage = 1,
    this.completedDays = 0,
    this.lastCompletedDate,
    this.lastCompletedStartPage,
    this.lastCompletedEndPage,
    this.todayWirdsCount = 0,
  });

  static const int totalPages = 604;

  final bool isActive;
  final int pagesPerDay;
  final int startPage;
  final int targetDays;
  final DateTime? startedAt;
  final int nextPage;
  final int completedDays;
  final String? lastCompletedDate;
  final int? lastCompletedStartPage;
  final int? lastCompletedEndPage;
  final int todayWirdsCount;

  bool get isComplete => isActive && nextPage > totalPages;
  bool get isTodayComplete =>
      lastCompletedDate == _localDateKey(DateTime.now()) &&
      lastCompletedStartPage != null &&
      lastCompletedEndPage != null;
  int get wirdsCompletedToday =>
      lastCompletedDate == _localDateKey(DateTime.now())
      ? todayWirdsCount
      : 0;
  int get remainingPages => math.max(0, totalPages - nextPage + 1).toInt();
  int get daysRemaining {
    if (isComplete) return 0;
    final scheduledDays = targetDays - completedDays;
    if (scheduledDays > 0) return scheduledDays;
    return (remainingPages / pagesPerDay).ceil();
  }

  int get totalPlanPages => math.max(1, totalPages - startPage + 1).toInt();

  int get actualPagesRead =>
      (nextPage - startPage).clamp(0, totalPlanPages).toInt();

  int get elapsedDays {
    final start = startedAt;
    if (start == null) return 0;
    final today = DateTime.now();
    return math.max(
      0,
      DateTime(today.year, today.month, today.day)
          .difference(DateTime(start.year, start.month, start.day))
          .inDays,
    );
  }

  int get estimatedDaysToFinish {
    if (isComplete) return 0;
    return (remainingPages / math.max(1, pagesPerDay)).ceil();
  }

  DateTime get estimatedCompletionDate =>
      DateTime.now().add(Duration(days: estimatedDaysToFinish));

  int get expectedPagesBeforeToday =>
      math.min(totalPlanPages, elapsedDays * pagesPerDay).toInt();

  int get expectedPagesIncludingToday =>
      math.min(totalPlanPages, (elapsedDays + 1) * pagesPerDay).toInt();

  int get pagesBehind {
    if (!isActive || isComplete) return 0;
    return math.max(0, expectedPagesBeforeToday - actualPagesRead).toInt();
  }

  int get daysBehind {
    if (pagesBehind <= 0) return 0;
    return (pagesBehind / math.max(1, pagesPerDay)).ceil();
  }

  int get pagesAhead {
    if (!isActive) return 0;
    if (isComplete) {
      return math.max(0, (targetDays - (elapsedDays + 1)) * pagesPerDay).toInt();
    }
    return math.max(0, actualPagesRead - expectedPagesIncludingToday).toInt();
  }

  int get daysAhead {
    if (pagesAhead <= 0) return 0;
    return (pagesAhead / math.max(1, pagesPerDay)).ceil();
  }

  int get requiredPagesPerDayToCatchUp {
    if (isComplete) return 0;
    final remainingTargetDays = math.max(1, targetDays - elapsedDays);
    return (remainingPages / remainingTargetDays).ceil();
  }

  int get daysLate {
    if (daysBehind > 0) return daysBehind;
    final start = startedAt;
    if (start == null || isComplete) return 0;
    return math.max(0, elapsedDays - targetDays).toInt();
  }

  double get progress => ((nextPage - startPage) / (totalPages - startPage + 1))
      .clamp(0.0, 1.0)
      .toDouble();
  int get todayStartPage => isTodayComplete
      ? lastCompletedStartPage!
      : isComplete
      ? totalPages
      : nextPage;
  int get todayPageCount {
    if (isTodayComplete) {
      return lastCompletedEndPage! - lastCompletedStartPage! + 1;
    }
    if (isComplete) return 0;
    final pagesForToday = (remainingPages / math.max(1, daysRemaining)).ceil();
    return math.min(remainingPages, pagesForToday).toInt();
  }

  int get todayEndPage => isTodayComplete
      ? lastCompletedEndPage!
      : isComplete
      ? totalPages
      : todayStartPage + todayPageCount - 1;

  QuranWirdState copyWith({
    bool? isActive,
    int? pagesPerDay,
    int? startPage,
    int? targetDays,
    DateTime? startedAt,
    int? nextPage,
    int? completedDays,
    String? lastCompletedDate,
    int? lastCompletedStartPage,
    int? lastCompletedEndPage,
    int? todayWirdsCount,
    bool clearLastCompletedRange = false,
  }) {
    return QuranWirdState(
      isActive: isActive ?? this.isActive,
      pagesPerDay: pagesPerDay ?? this.pagesPerDay,
      startPage: startPage ?? this.startPage,
      targetDays: targetDays ?? this.targetDays,
      startedAt: startedAt ?? this.startedAt,
      nextPage: nextPage ?? this.nextPage,
      completedDays: completedDays ?? this.completedDays,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      lastCompletedStartPage: clearLastCompletedRange
          ? null
          : (lastCompletedStartPage ?? this.lastCompletedStartPage),
      lastCompletedEndPage: clearLastCompletedRange
          ? null
          : (lastCompletedEndPage ?? this.lastCompletedEndPage),
      todayWirdsCount: todayWirdsCount ?? this.todayWirdsCount,
    );
  }

  @override
  List<Object?> get props => [
    isActive,
    pagesPerDay,
    startPage,
    targetDays,
    startedAt,
    nextPage,
    completedDays,
    lastCompletedDate,
    lastCompletedStartPage,
    lastCompletedEndPage,
    todayWirdsCount,
  ];
}

class QuranWirdCubit extends HydratedCubit<QuranWirdState> {
  QuranWirdCubit() : super(const QuranWirdState());

  void start({
    required int pagesPerDay,
    int startPage = 1,
    int targetDays = 30,
  }) {
    if (pagesPerDay < 1 ||
        pagesPerDay > QuranWirdState.totalPages ||
        startPage < 1 ||
        startPage > QuranWirdState.totalPages ||
        targetDays < 1 ||
        targetDays > 10000) {
      return;
    }
    emit(
      QuranWirdState(
        isActive: true,
        pagesPerDay: pagesPerDay,
        startPage: startPage,
        targetDays: targetDays,
        startedAt: DateTime.now(),
        nextPage: startPage,
      ),
    );
  }

  void updatePagesPerDay(int pagesPerDay) {
    if (pagesPerDay < 1 || pagesPerDay > QuranWirdState.totalPages) return;
    emit(
      state.copyWith(
        pagesPerDay: pagesPerDay,
        targetDays:
            state.completedDays + (state.remainingPages / pagesPerDay).ceil(),
      ),
    );
  }

  void completeCurrentWird() {
    if (!state.isActive || state.isComplete || state.isTodayComplete) return;
    final startPage = state.todayStartPage;
    final endPage = state.todayEndPage;
    final today = _localDateKey(DateTime.now());
    final nextTodayCount = state.lastCompletedDate == today
        ? state.todayWirdsCount + 1
        : 1;
    emit(
      state.copyWith(
        nextPage: endPage + 1,
        completedDays: state.completedDays + 1,
        lastCompletedDate: today,
        lastCompletedStartPage: startPage,
        lastCompletedEndPage: endPage,
        todayWirdsCount: nextTodayCount,
      ),
    );
  }

  /// Allows reading and completing additional portions (أوراد) on the same day.
  void startNextWirdToday() {
    if (!state.isActive || state.isComplete) return;
    emit(state.copyWith(clearLastCompletedRange: true));
  }

  void logExtraPages(int pages) {
    if (!state.isActive || state.isComplete || pages < 1) return;
    final next = math.min(
      QuranWirdState.totalPages + 1,
      state.nextPage + pages,
    );
    emit(state.copyWith(nextPage: next));
  }

  void reset() => emit(const QuranWirdState());

  void restoreFromBackup(Map<String, dynamic>? json) {
    emit(
      json == null
          ? const QuranWirdState()
          : fromJson(json) ?? const QuranWirdState(),
    );
  }

  @override
  QuranWirdState? fromJson(Map<String, dynamic> json) {
    final pagesPerDay = json['pagesPerDay'] as int? ?? 20;
    final startPage = json['startPage'] as int? ?? 1;
    final startedAt = DateTime.tryParse(json['startedAt']?.toString() ?? '');
    final nextPage = json['nextPage'] as int? ?? 1;
    final completedDays = json['completedDays'] as int? ?? 0;
    final rawLastCompletedStart = json['lastCompletedStartPage'] as int?;
    final rawLastCompletedEnd = json['lastCompletedEndPage'] as int?;
    final validCompletedRange =
        rawLastCompletedStart != null &&
        rawLastCompletedEnd != null &&
        rawLastCompletedStart >= startPage &&
        rawLastCompletedEnd >= rawLastCompletedStart &&
        rawLastCompletedEnd <= QuranWirdState.totalPages;
    final targetDays =
        json['targetDays'] as int? ??
        math.max(
          1,
          completedDays +
              (math.max(0, QuranWirdState.totalPages - nextPage + 1) /
                      math.max(1, pagesPerDay))
                  .ceil(),
        );
    if (pagesPerDay < 1 ||
        pagesPerDay > QuranWirdState.totalPages ||
        startPage < 1 ||
        startPage > QuranWirdState.totalPages ||
        targetDays < 1 ||
        targetDays > 10000 ||
        nextPage < startPage ||
        nextPage > QuranWirdState.totalPages + 1 ||
        completedDays < 0) {
      return const QuranWirdState();
    }

    return QuranWirdState(
      isActive: json['isActive'] as bool? ?? false,
      pagesPerDay: pagesPerDay,
      startPage: startPage,
      targetDays: targetDays,
      startedAt: startedAt,
      nextPage: nextPage,
      completedDays: completedDays,
      lastCompletedDate: validCompletedRange
          ? json['lastCompletedDate']?.toString()
          : null,
      lastCompletedStartPage: validCompletedRange
          ? rawLastCompletedStart
          : null,
      lastCompletedEndPage: validCompletedRange ? rawLastCompletedEnd : null,
      todayWirdsCount: json['todayWirdsCount'] as int? ?? 0,
    );
  }

  @override
  Map<String, dynamic>? toJson(QuranWirdState state) => {
    'isActive': state.isActive,
    'pagesPerDay': state.pagesPerDay,
    'startPage': state.startPage,
    'targetDays': state.targetDays,
    'startedAt': state.startedAt?.toIso8601String(),
    'nextPage': state.nextPage,
    'completedDays': state.completedDays,
    'todayWirdsCount': state.todayWirdsCount,
    if (state.lastCompletedDate != null)
      'lastCompletedDate': state.lastCompletedDate,
    if (state.lastCompletedStartPage != null)
      'lastCompletedStartPage': state.lastCompletedStartPage,
    if (state.lastCompletedEndPage != null)
      'lastCompletedEndPage': state.lastCompletedEndPage,
  };
}

String _localDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
