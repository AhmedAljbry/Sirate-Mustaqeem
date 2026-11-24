import 'salah_tracking_repository.dart';

/// A privacy-preserving summary of explicitly recorded prayers for one day.
/// Missing records remain unknown; they are never inferred to be missed.
class SalahDaySummary {
  SalahDaySummary._({
    required this.recordedCount,
    required this.completedCount,
    required this.onTimeCount,
    required this.lateCount,
    required this.missedCount,
    required this.notApplicableCount,
  });

  factory SalahDaySummary.fromRecords(Iterable<PrayerRecord> records) {
    final byPrayer = {for (final record in records) record.prayer: record};
    final values = byPrayer.values;
    final onTime = values
        .where((record) => record.status == PrayerStatus.onTime)
        .length;
    final late = values
        .where((record) => record.status == PrayerStatus.late)
        .length;

    return SalahDaySummary._(
      recordedCount: byPrayer.length,
      completedCount: onTime + late,
      onTimeCount: onTime,
      lateCount: late,
      missedCount: values
          .where((record) => record.status == PrayerStatus.missed)
          .length,
      notApplicableCount: values
          .where((record) => record.status == PrayerStatus.notApplicable)
          .length,
    );
  }

  final int recordedCount;
  final int completedCount;
  final int onTimeCount;
  final int lateCount;
  final int missedCount;
  final int notApplicableCount;

  int get applicableCount => (SalahPrayer.values.length - notApplicableCount)
      .clamp(0, SalahPrayer.values.length);

  int get notRecordedCount => (SalahPrayer.values.length - recordedCount).clamp(
    0,
    SalahPrayer.values.length,
  );

  int get recordedApplicableCount => recordedCount - notApplicableCount;

  bool get hasApplicablePrayers => applicableCount > 0;

  bool get isNoApplicableDay =>
      recordedCount == SalahPrayer.values.length && applicableCount == 0;

  bool get hasMissedPrayer => missedCount > 0;

  /// Complete means every applicable prayer has an explicit performed status.
  /// An all-exempted day is neutral rather than a completed worship day.
  bool get isComplete =>
      hasApplicablePrayers &&
      notRecordedCount == 0 &&
      missedCount == 0 &&
      completedCount == applicableCount;

  bool get isPartiallyRecorded =>
      recordedCount > 0 &&
      !isComplete &&
      !isNoApplicableDay &&
      !hasMissedPrayer;

  double? get completionRate =>
      applicableCount == 0 ? null : completedCount / applicableCount;
}

class SalahStreaks {
  const SalahStreaks({required this.current, required this.longest});

  final int current;
  final int longest;

  factory SalahStreaks.calculate({
    required Iterable<PrayerRecord> records,
    required DateTime today,
  }) {
    final byDate = <String, List<PrayerRecord>>{};
    for (final record in records) {
      byDate.putIfAbsent(localDateKey(record.date), () => []).add(record);
    }
    final summaries = {
      for (final entry in byDate.entries)
        entry.key: SalahDaySummary.fromRecords(entry.value),
    };

    final current = _currentStreak(summaries, today);
    final longest = _longestStreak(summaries);
    return SalahStreaks(current: current, longest: longest);
  }

  static int _currentStreak(
    Map<String, SalahDaySummary> summaries,
    DateTime today,
  ) {
    var cursor = DateTime(today.year, today.month, today.day);
    final todaySummary = summaries[localDateKey(cursor)];
    if (todaySummary == null || !todaySummary.isComplete) {
      // Today may still be in progress. Do not mark it as a failure or count it.
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (true) {
      final summary = summaries[localDateKey(cursor)];
      if (summary?.isComplete ?? false) {
        streak++;
      } else if (summary?.isNoApplicableDay ?? false) {
        // A user-recorded day with no applicable prayers is neutral: it neither
        // increases nor breaks a streak of fully recorded applicable days.
      } else {
        break;
      }
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static int _longestStreak(Map<String, SalahDaySummary> summaries) {
    if (summaries.isEmpty) return 0;
    final dates = summaries.keys.map(DateTime.parse).toList()..sort();
    var cursor = dates.first;
    final last = dates.last;
    var current = 0;
    var best = 0;

    while (!cursor.isAfter(last)) {
      final summary = summaries[localDateKey(cursor)];
      if (summary?.isComplete ?? false) {
        current++;
        if (current > best) best = current;
      } else if (summary?.isNoApplicableDay ?? false) {
        // Skip explicitly exempted days without counting or breaking the streak.
      } else {
        // Missing or incomplete history ends a *verified* streak but is not a
        // missed-prayer record.
        current = 0;
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return best;
  }
}

bool isPrayerDayGoalComplete(
  Iterable<PrayerRecord> records, {
  SalahPrayer? prayer,
}) {
  if (prayer != null) {
    return records.any(
      (record) =>
          record.prayer == prayer &&
          (record.status == PrayerStatus.onTime ||
              record.status == PrayerStatus.late),
    );
  }
  return SalahDaySummary.fromRecords(records).isComplete;
}
