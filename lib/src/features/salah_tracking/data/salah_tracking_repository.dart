import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../core/util/model/timing.dart';

enum SalahPrayer {
  fajr('fajr', 'Fajr'),
  dhuhr('dhuhr', 'Dhuhr'),
  asr('asr', 'Asr'),
  maghrib('maghrib', 'Maghrib'),
  isha('isha', 'Isha');

  const SalahPrayer(this.key, this.label);

  final String key;
  final String label;

  String timeFrom(Timings? timings) {
    if (timings == null) return '--:--';
    final raw = switch (this) {
      SalahPrayer.fajr => timings.fajr,
      SalahPrayer.dhuhr => timings.dhuhr,
      SalahPrayer.asr => timings.asr,
      SalahPrayer.maghrib => timings.maghrib,
      SalahPrayer.isha => timings.isha,
    };
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(raw.trim());
    if (match == null) return raw;
    return '${match.group(1)!.padLeft(2, '0')}:${match.group(2)}';
  }

  static SalahPrayer? fromKey(String? key) {
    for (final prayer in SalahPrayer.values) {
      if (prayer.key == key) return prayer;
    }
    return null;
  }
}

enum PrayerStatus {
  onTime('on_time'),
  late('late'),
  missed('missed'),
  notApplicable('not_applicable');

  const PrayerStatus(this.storageKey);

  final String storageKey;

  static PrayerStatus? fromStorage(String? value) {
    for (final status in PrayerStatus.values) {
      if (status.storageKey == value) return status;
    }
    return null;
  }
}

class PrayerRecord {
  const PrayerRecord({
    required this.date,
    required this.prayer,
    required this.status,
    required this.recordedAt,
    this.prayerTime,
  });

  final DateTime date;
  final SalahPrayer prayer;
  final PrayerStatus status;
  final DateTime recordedAt;
  final String? prayerTime;

  factory PrayerRecord.fromMap(Map<String, Object?> row) {
    final prayer = SalahPrayer.fromKey(row['prayer_key']?.toString());
    final status = PrayerStatus.fromStorage(row['status']?.toString());
    if (prayer == null || status == null) {
      throw const FormatException('Invalid salah prayer record.');
    }
    return PrayerRecord(
      date: DateTime.parse(row['local_date'].toString()),
      prayer: prayer,
      status: status,
      recordedAt: DateTime.parse(row['recorded_at'].toString()),
      prayerTime: row['prayer_time']?.toString(),
    );
  }

  Map<String, Object?> toMap() => {
    'date': localDateKey(date),
    'prayer': prayer.key,
    'status': status.storageKey,
    'prayerTime': prayerTime,
    'recordedAt': recordedAt.toIso8601String(),
  };
}

class PrayerGoal {
  const PrayerGoal({
    required this.id,
    required this.title,
    required this.targetDays,
    required this.createdAt,
    this.prayer,
  });

  final int id;
  final String title;
  final int targetDays;
  final DateTime createdAt;
  final SalahPrayer? prayer;

  factory PrayerGoal.fromMap(Map<String, Object?> row) => PrayerGoal(
    id: row['id'] as int,
    title: row['title'].toString(),
    targetDays: int.tryParse(row['target_days'].toString()) ?? 5,
    createdAt: DateTime.parse(row['created_at'].toString()),
    prayer: SalahPrayer.fromKey(row['prayer_key']?.toString()),
  );
}

class SalahTrackingRepository {
  SalahTrackingRepository(this._database);

  final Database _database;

  Future<Map<SalahPrayer, PrayerRecord>> getRecordsForDay(DateTime date) async {
    final rows = await _database.query(
      'salah_prayer_records',
      where: 'local_date = ?',
      whereArgs: [localDateKey(date)],
    );
    final records = <SalahPrayer, PrayerRecord>{};
    for (final row in rows) {
      final record = PrayerRecord.fromMap(row);
      records[record.prayer] = record;
    }
    return records;
  }

  Future<List<PrayerRecord>> getRecordsBetween(
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _database.query(
      'salah_prayer_records',
      where: 'local_date >= ? AND local_date <= ?',
      whereArgs: [localDateKey(start), localDateKey(end)],
      orderBy: 'local_date ASC, prayer_key ASC',
    );
    return rows.map(PrayerRecord.fromMap).toList(growable: false);
  }

  Future<void> setPrayerStatus({
    required DateTime date,
    required SalahPrayer prayer,
    required PrayerStatus? status,
    required String prayerTime,
  }) async {
    final day = localDateKey(date);
    if (status == null) {
      await _database.delete(
        'salah_prayer_records',
        where: 'local_date = ? AND prayer_key = ?',
        whereArgs: [day, prayer.key],
      );
      return;
    }
    await _database.insert('salah_prayer_records', {
      'local_date': day,
      'prayer_key': prayer.key,
      'status': status.storageKey,
      'prayer_time': prayerTime,
      'recorded_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<PrayerGoal?> getActiveGoal() async {
    final rows = await _database.query(
      'salah_prayer_goals',
      where: 'active = 1',
      orderBy: 'id DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : PrayerGoal.fromMap(rows.first);
  }

  Future<void> saveWeeklyGoal({
    required int targetDays,
    SalahPrayer? prayer,
  }) async {
    final safeTarget = targetDays.clamp(1, 7).toInt();
    await _database.transaction((transaction) async {
      await transaction.update('salah_prayer_goals', {
        'active': 0,
      }, where: 'active = 1');
      await transaction.insert('salah_prayer_goals', {
        'title': prayer == null
            ? 'Complete prayer days'
            : 'Focus on ${prayer.key}',
        'prayer_key': prayer?.key,
        'target_days': safeTarget,
        'created_at': DateTime.now().toIso8601String(),
        'active': 1,
      });
    });
  }

  Future<String> getSetting(String key, {required String defaultValue}) async {
    final rows = await _database.query(
      'salah_tracking_settings',
      columns: ['setting_value'],
      where: 'setting_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? defaultValue : rows.first['setting_value'].toString();
  }

  Future<void> setSetting(String key, String value) async {
    await _database.insert('salah_tracking_settings', {
      'setting_key': key,
      'setting_value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String> exportJson() async {
    final records = await _database.query(
      'salah_prayer_records',
      orderBy: 'local_date ASC, prayer_key ASC',
    );
    final goals = await _database.query(
      'salah_prayer_goals',
      orderBy: 'id ASC',
    );
    final settings = await _database.query('salah_tracking_settings');
    return const JsonEncoder.withIndent('  ').convert({
      'format': 'sirat-salah-tracking-v1',
      'exportedAt': DateTime.now().toIso8601String(),
      'records': records,
      'goals': goals,
      'settings': settings,
    });
  }

  Future<void> deleteAllTrackingData() async {
    await _database.transaction((transaction) async {
      await transaction.delete('salah_prayer_records');
      await transaction.delete('salah_prayer_goals');
      await transaction.delete('salah_tracking_settings');
    });
  }
}

String localDateKey(DateTime date) {
  final local = DateTime(date.year, date.month, date.day);
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}
