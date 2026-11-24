import 'package:flutter_test/flutter_test.dart';
import 'package:sirat_e_mustaqeem/src/features/salah_tracking/data/salah_statistics.dart';
import 'package:sirat_e_mustaqeem/src/features/salah_tracking/data/salah_tracking_repository.dart';

PrayerRecord _record(DateTime date, SalahPrayer prayer, PrayerStatus status) =>
    PrayerRecord(date: date, prayer: prayer, status: status, recordedAt: date);

List<PrayerRecord> _completeDay(DateTime date) =>
    SalahPrayer.values.map((prayer) {
      return _record(date, prayer, PrayerStatus.onTime);
    }).toList();

List<PrayerRecord> _notApplicableDay(DateTime date) =>
    SalahPrayer.values.map((prayer) {
      return _record(date, prayer, PrayerStatus.notApplicable);
    }).toList();

void main() {
  group('SalahDaySummary', () {
    test('keeps unrecorded prayers unknown rather than missed', () {
      final summary = SalahDaySummary.fromRecords(const []);

      expect(summary.recordedCount, 0);
      expect(summary.notRecordedCount, SalahPrayer.values.length);
      expect(summary.missedCount, 0);
      expect(summary.applicableCount, SalahPrayer.values.length);
      expect(summary.completionRate, 0);
      expect(summary.isComplete, isFalse);
    });

    test('excludes explicitly not-applicable prayers from daily progress', () {
      final date = DateTime(2026, 11, 20);
      final records = [
        ...SalahPrayer.values
            .take(4)
            .map((prayer) => _record(date, prayer, PrayerStatus.onTime)),
        _record(date, SalahPrayer.isha, PrayerStatus.notApplicable),
      ];
      final summary = SalahDaySummary.fromRecords(records);

      expect(summary.completedCount, 4);
      expect(summary.applicableCount, 4);
      expect(summary.completionRate, 1);
      expect(summary.isComplete, isTrue);
      expect(summary.isNoApplicableDay, isFalse);
    });

    test(
      'treats an all-not-applicable day as neutral, not complete or missed',
      () {
        final summary = SalahDaySummary.fromRecords(
          _notApplicableDay(DateTime(2026, 11, 20)),
        );

        expect(summary.isNoApplicableDay, isTrue);
        expect(summary.isComplete, isFalse);
        expect(summary.isPartiallyRecorded, isFalse);
        expect(summary.hasMissedPrayer, isFalse);
        expect(summary.completionRate, isNull);
      },
    );

    test('distinguishes a recorded missed prayer from incomplete records', () {
      final date = DateTime(2026, 11, 20);
      final partial = SalahDaySummary.fromRecords([
        _record(date, SalahPrayer.fajr, PrayerStatus.onTime),
      ]);
      final missed = SalahDaySummary.fromRecords([
        _record(date, SalahPrayer.fajr, PrayerStatus.missed),
      ]);

      expect(partial.isPartiallyRecorded, isTrue);
      expect(partial.hasMissedPrayer, isFalse);
      expect(missed.isPartiallyRecorded, isFalse);
      expect(missed.hasMissedPrayer, isTrue);
      expect(missed.missedCount, 1);
    });
  });

  group('Salah streaks and personal goals', () {
    test(
      'skips a fully exempted day without counting or breaking a streak',
      () {
        final firstDay = DateTime(2026, 11, 20);
        final thirdDay = DateTime(2026, 11, 22);
        final streaks = SalahStreaks.calculate(
          records: [
            ..._completeDay(firstDay),
            ..._notApplicableDay(firstDay.add(const Duration(days: 1))),
            ..._completeDay(thirdDay),
          ],
          today: thirdDay,
        );

        expect(streaks.current, 2);
        expect(streaks.longest, 2);
      },
    );

    test('does not bridge days without verified records', () {
      final firstDay = DateTime(2026, 11, 20);
      final thirdDay = DateTime(2026, 11, 22);
      final streaks = SalahStreaks.calculate(
        records: [..._completeDay(firstDay), ..._completeDay(thirdDay)],
        today: thirdDay,
      );

      expect(streaks.current, 1);
      expect(streaks.longest, 1);
    });

    test(
      'does not count an unfinished current day against the existing streak',
      () {
        final yesterday = DateTime(2026, 11, 21);
        final today = DateTime(2026, 11, 22);
        final streaks = SalahStreaks.calculate(
          records: [
            ..._completeDay(yesterday),
            _record(today, SalahPrayer.fajr, PrayerStatus.onTime),
          ],
          today: today,
        );

        expect(streaks.current, 1);
        expect(streaks.longest, 1);
      },
    );

    test('counts a complete applicable day for an overall goal', () {
      final date = DateTime(2026, 11, 20);
      final records = [
        ...SalahPrayer.values
            .take(4)
            .map((prayer) => _record(date, prayer, PrayerStatus.late)),
        _record(date, SalahPrayer.isha, PrayerStatus.notApplicable),
      ];

      expect(isPrayerDayGoalComplete(records), isTrue);
      expect(
        isPrayerDayGoalComplete(records, prayer: SalahPrayer.isha),
        isFalse,
      );
    });
  });
}
