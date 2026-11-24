import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sirat_e_mustaqeem/src/features/backup_restore/data/user_backup_service.dart';
import 'package:sirat_e_mustaqeem/src/features/zakat/data/zakat_calculator.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  late Directory testDirectory;
  late HydratedStorage backingStorage;

  setUp(() async {
    testDirectory = await Directory.systemTemp.createTemp(
      'sirat-backup-restore-test-',
    );
    backingStorage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory(testDirectory.path),
    );
    HydratedBloc.storage = backingStorage;
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    HydratedBloc.storage = backingStorage;
    await backingStorage.close();
    await testDirectory.delete(recursive: true);
  });

  test('restores validated personal data and hydrated settings', () async {
    final database = _MemoryDatabase();
    final imported = UserBackupService(database).inspectArchive(
      _archiveForPayload(_payloadWithPrayerRecord(22), version: 3),
    );
    final service = UserBackupService(
      database,
      safetyBackupDirectory: Directory('${testDirectory.path}/safety'),
    );

    await service.restore(imported, mode: BackupRestoreMode.replace);

    expect(database.tables['salah_prayer_records'], [
      {
        'id': 22,
        'local_date': '2026-11-24',
        'prayer_key': 'fajr',
        'status': 'on_time',
        'prayer_time': '05:10',
        'recorded_at': '2026-11-24T05:12:00.000Z',
      },
    ]);
    expect(HydratedBloc.storage.read('LanguageCubit'), {'locale': 'ar'});
  });

  test('restores fasting records from version 4 backups', () async {
    final database = _MemoryDatabase(
      seed: {
        'fasting_records': [
          {
            'local_date': '2026-11-20',
            'fasting_type': 'makeup',
            'note': 'Old record',
            'recorded_at': '2026-11-20T08:00:00.000Z',
          },
        ],
      },
    );
    final payload = _payloadWithPrayerRecord(22);
    (payload['database']! as Map<String, Object?>)['fastingRecords'] = [
      {
        'local_date': '2026-11-24',
        'fasting_type': 'voluntary',
        'note': 'New record',
        'recorded_at': '2026-11-24T08:00:00.000Z',
      },
    ];
    final imported = UserBackupService(
      database,
    ).inspectArchive(_archiveForPayload(payload, version: 4));
    final service = UserBackupService(
      database,
      safetyBackupDirectory: Directory('${testDirectory.path}/safety'),
    );

    await service.restore(imported, mode: BackupRestoreMode.replace);

    expect(database.tables['fasting_records'], [
      {
        'local_date': '2026-11-24',
        'fasting_type': 'voluntary',
        'note': 'New record',
        'recorded_at': '2026-11-24T08:00:00.000Z',
      },
    ]);
  });

  test('keeps fasting data when restoring an older backup', () async {
    const fastingRecord = {
      'local_date': '2026-11-20',
      'fasting_type': 'makeup',
      'note': 'Keep this record',
      'recorded_at': '2026-11-20T08:00:00.000Z',
    };
    final database = _MemoryDatabase(
      seed: {
        'fasting_records': [fastingRecord],
      },
    );
    final imported = UserBackupService(database).inspectArchive(
      _archiveForPayload(_payloadWithPrayerRecord(22), version: 3),
    );
    final service = UserBackupService(
      database,
      safetyBackupDirectory: Directory('${testDirectory.path}/safety'),
    );

    await service.restore(imported, mode: BackupRestoreMode.replace);

    expect(database.tables['fasting_records'], [fastingRecord]);
  });

  test('restores Zakat calculations from version 7 backups', () async {
    final record = _zakatRecord();
    final database = _MemoryDatabase();
    final payload = _payloadWithPrayerRecord(22);
    final personal = payload['database']! as Map<String, Object?>;
    personal
      ..['tasbihSessions'] = <Object?>[]
      ..['fastingRecords'] = <Object?>[]
      ..['zakatCalculations'] = [record];
    payload['preferences'] = <String, Object?>{
      'hadithFavorites': <String>[],
      'salawatReminderEnabled': false,
      'salawatReminderIntervalHours': 3,
    };
    final imported = UserBackupService(
      database,
    ).inspectArchive(_archiveForPayload(payload, version: 7));
    final service = UserBackupService(
      database,
      safetyBackupDirectory: Directory('${testDirectory.path}/safety'),
    );

    await service.restore(imported, mode: BackupRestoreMode.replace);

    expect(database.tables['zakat_calculations'], [record]);
  });

  test('preserves Zakat history when replacing from an older backup', () async {
    final record = _zakatRecord();
    final database = _MemoryDatabase(
      seed: {
        'zakat_calculations': [record],
      },
    );
    final imported = UserBackupService(database).inspectArchive(
      _archiveForPayload(_payloadWithPrayerRecord(22), version: 3),
    );
    final service = UserBackupService(
      database,
      safetyBackupDirectory: Directory('${testDirectory.path}/safety'),
    );

    await service.restore(imported, mode: BackupRestoreMode.replace);

    expect(database.tables['zakat_calculations'], [record]);
  });

  test(
    'keeps saved Tasbih progress when restoring a version 1 backup',
    () async {
      const tasbih = {
        'id': 7,
        'name': 'Subhan Allah',
        'counter': 33,
        'favorite': 1,
      };
      const progress = {
        'tasbih_id': 7,
        'current_count': 12,
        'updated_at': '2026-11-24T08:00:00.000Z',
      };
      final database = _MemoryDatabase(
        seed: {
          'tasbih': [tasbih],
          'tasbih_progress': [progress],
        },
      );
      final legacyPayload = _payloadWithPrayerRecord(22);
      final legacyDatabase = legacyPayload['database']! as Map<String, Object?>;
      legacyDatabase.remove('tasbihProgress');
      legacyDatabase.remove('azkarCompletionRecords');
      final imported = UserBackupService(
        database,
      ).inspectArchive(_archiveForPayload(legacyPayload, version: 1));
      final service = UserBackupService(
        database,
        safetyBackupDirectory: Directory('${testDirectory.path}/safety'),
      );

      await service.restore(imported, mode: BackupRestoreMode.replace);

      expect(database.tables['tasbih'], [tasbih]);
      expect(database.tables['tasbih_progress'], [progress]);
    },
  );

  test(
    'keeps Tasbih session history when replacing from a version 3 backup',
    () async {
      const session = {
        'session_id': '7_1',
        'tasbih_id': 7,
        'tasbih_name': 'Subhan Allah',
        'target_count': 33,
        'count': 12,
        'local_date': '2026-11-20',
        'started_at': '2026-11-20T08:00:00.000',
        'ended_at': '2026-11-20T08:01:00.000',
        'status': 'partial',
      };
      final database = _MemoryDatabase(
        seed: {
          'tasbih_sessions': [session],
        },
      );
      final imported = UserBackupService(database).inspectArchive(
        _archiveForPayload(_payloadWithPrayerRecord(22), version: 3),
      );
      final service = UserBackupService(
        database,
        safetyBackupDirectory: Directory('${testDirectory.path}/safety'),
      );

      await service.restore(imported, mode: BackupRestoreMode.replace);

      expect(database.tables['tasbih_sessions'], [session]);
    },
  );

  test(
    'restores version 6 Tasbih sessions and remaps their Tasbih id',
    () async {
      final database = _MemoryDatabase();
      final payload = _payloadWithPrayerRecord(22);
      final personal = payload['database']! as Map<String, Object?>;
      personal['tasbihItems'] = [
        {'id': 7, 'name': 'Subhan Allah', 'counter': 33, 'favorite': 0},
      ];
      personal['tasbihProgress'] = <Object?>[];
      personal['fastingRecords'] = <Object?>[];
      personal['tasbihSessions'] = [
        {
          'session_id': '7_1',
          'tasbih_id': 7,
          'tasbih_name': 'Subhan Allah',
          'target_count': 33,
          'count': 12,
          'local_date': '2026-11-20',
          'started_at': '2026-11-20T08:00:00.000',
          'ended_at': '2026-11-20T08:01:00.000',
          'status': 'partial',
        },
      ];
      payload['preferences'] = <String, Object?>{
        'hadithFavorites': <String>[],
        'salawatReminderEnabled': false,
        'salawatReminderIntervalHours': 3,
      };
      final imported = UserBackupService(
        database,
      ).inspectArchive(_archiveForPayload(payload, version: 6));
      final service = UserBackupService(
        database,
        safetyBackupDirectory: Directory('${testDirectory.path}/safety'),
      );

      await service.restore(imported, mode: BackupRestoreMode.replace);

      expect(database.tables['tasbih_sessions'], hasLength(1));
      expect(database.tables['tasbih_sessions']!.single['tasbih_id'], 7);
      expect(database.tables['tasbih_sessions']!.single['status'], 'partial');
    },
  );

  test(
    'rolls database back when applying a later storage write fails',
    () async {
      final database = _MemoryDatabase(
        seed: {
          'salah_prayer_records': [
            {
              'id': 1,
              'local_date': '2026-11-23',
              'prayer_key': 'isha',
              'status': 'late',
              'prayer_time': '19:05',
              'recorded_at': '2026-11-23T19:30:00.000Z',
            },
          ],
          'dua': [
            {'id': 7, 'favorite': 1},
          ],
        },
      );
      final originalRows = _copyRows(database.tables['salah_prayer_records']!);
      final originalDuas = _copyRows(database.tables['dua']!);
      await backingStorage.write('LanguageCubit', {'locale': 'en'});
      final imported = UserBackupService(database).inspectArchive(
        _archiveForPayload(_payloadWithPrayerRecord(22), version: 3),
      );
      HydratedBloc.storage = _FailOnceStorage(backingStorage);
      final service = UserBackupService(
        database,
        safetyBackupDirectory: Directory('${testDirectory.path}/safety'),
      );

      await expectLater(
        service.restore(imported, mode: BackupRestoreMode.replace),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('rolled back'),
          ),
        ),
      );

      expect(database.tables['salah_prayer_records'], originalRows);
      expect(database.tables['dua'], originalDuas);
      expect(HydratedBloc.storage.read('LanguageCubit'), {'locale': 'en'});
    },
  );
}

Map<String, Object?> _payloadWithPrayerRecord(int id) => {
  'database': {
    'prayerRecords': [
      {
        'id': id,
        'local_date': '2026-11-24',
        'prayer_key': 'fajr',
        'status': 'on_time',
        'prayer_time': '05:10',
        'recorded_at': '2026-11-24T05:12:00.000Z',
      },
    ],
    'prayerGoals': <Object?>[],
    'prayerSettings': <Object?>[],
    'quranBookmarks': <Object?>[],
    'tasbihItems': <Object?>[],
    'tasbihProgress': <Object?>[],
    'azkarCompletionRecords': <Object?>[],
    'favoriteDuaIds': <Object?>[],
  },
  'preferences': {'hadithFavorites': <String>[]},
  'hydrated': {
    'LanguageCubit': {'locale': 'ar'},
  },
};

Map<String, Object?> _zakatRecord() {
  final inputs = ZakatInputs(
    currencyCode: 'YER',
    nisabBasis: ZakatNisabBasis.gold85g21k,
    gold24PricePerGram: 100,
    silverPricePerGram: 2,
    cash: 10000,
    savings: 0,
    goldGrams: 0,
    goldKarat: 24,
    silverGrams: 0,
    businessInventory: 0,
    collectibleReceivables: 0,
    investmentZakatablePortion: 0,
    deductibleLiabilities: 0,
    hawlCompleted: true,
  );
  final result = ZakatCalculator.calculate(inputs);
  return {
    'id': 1,
    'created_at': '2026-11-24T08:00:00.000Z',
    'currency_code': inputs.currencyCode,
    'nisab_basis': inputs.nisabBasis.code,
    'hawl_completed': 1,
    'nisab_amount': result.nisabAmount,
    'asset_total': result.grossAssets,
    'deductible_liabilities': result.deductibleLiabilities,
    'zakatable_amount': result.netZakatableAssets,
    'zakat_due': result.zakatDue,
    'inputs_json': jsonEncode(inputs.toJson()),
  };
}

Uint8List _archiveForPayload(
  Map<String, Object?> payload, {
  required int version,
}) {
  final payloadBytes = utf8.encode(jsonEncode(payload));
  final manifest = <String, Object?>{
    'format': 'sirate-mustaqeem-user-backup',
    'version': version,
    'createdAt': DateTime.utc(2026, 11, 24).toIso8601String(),
    'payloadSha256': sha256.convert(payloadBytes).toString(),
  };
  final archive = Archive()
    ..addFile(
      ArchiveFile.bytes('manifest.json', utf8.encode(jsonEncode(manifest))),
    )
    ..addFile(ArchiveFile.bytes('payload.json', payloadBytes));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

List<Map<String, Object?>> _copyRows(List<Map<String, Object?>> rows) =>
    rows.map(Map<String, Object?>.from).toList();

class _MemoryDatabase implements Database {
  _MemoryDatabase({Map<String, List<Map<String, Object?>>> seed = const {}})
    : tables = {
        for (final table in _tables) table: _copyRows(seed[table] ?? const []),
      };

  static const _tables = {
    'salah_prayer_records',
    'salah_prayer_goals',
    'salah_tracking_settings',
    'quran_favourites',
    'tasbih',
    'tasbih_progress',
    'tasbih_sessions',
    'azkar_completion_records',
    'fasting_records',
    'zakat_calculations',
    'dua',
  };

  Map<String, List<Map<String, Object?>>> tables;

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async => _queryRows(
    tables,
    table,
    columns: columns,
    where: where,
    whereArgs: whereArgs,
  );

  @override
  Future<T> transaction<T>(
    Future<T> Function(Transaction txn) action, {
    bool? exclusive,
  }) async {
    final pending = {
      for (final entry in tables.entries) entry.key: _copyRows(entry.value),
    };
    final result = await action(_MemoryTransaction(pending));
    tables = pending;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemoryTransaction implements Transaction {
  _MemoryTransaction(this.tables);

  final Map<String, List<Map<String, Object?>>> tables;

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async => _queryRows(
    tables,
    table,
    columns: columns,
    where: where,
    whereArgs: whereArgs,
  );

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    final rows = tables.putIfAbsent(table, () => []);
    final row = Map<String, Object?>.from(values);
    if (table == 'tasbih_sessions' && row['session_id'] != null) {
      final duplicateIndex = rows.indexWhere(
        (existing) => existing['session_id'] == row['session_id'],
      );
      if (duplicateIndex >= 0) {
        if (conflictAlgorithm == ConflictAlgorithm.replace) {
          rows[duplicateIndex] = row;
        }
        return duplicateIndex;
      }
    }
    if (row.containsKey('id') && row['id'] == null) {
      row['id'] = _nextId(rows);
    }
    rows.add(row);
    return (row['id'] as int?) ?? (row['tasbih_id'] as int?) ?? rows.length;
  }

  @override
  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    final rows = tables.putIfAbsent(table, () => []);
    var count = 0;
    for (final row in rows) {
      if (_matches(row, where, whereArgs)) {
        row.addAll(values);
        count++;
      }
    }
    return count;
  }

  @override
  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final rows = tables.putIfAbsent(table, () => []);
    final before = rows.length;
    rows.removeWhere((row) => _matches(row, where, whereArgs));
    return before - rows.length;
  }

  @override
  Future<List<Map<String, Object?>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]) async {
    if (sql.contains('MAX(id)') && sql.contains('tasbih')) {
      final ids = (tables['tasbih'] ?? const <Map<String, Object?>>[])
          .map((row) => row['id'])
          .whereType<int>();
      final maxId = ids.isEmpty ? null : ids.reduce((a, b) => a > b ? a : b);
      return [
        <String, Object?>{'MAX(id)': maxId},
      ];
    }
    return [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

List<Map<String, Object?>> _queryRows(
  Map<String, List<Map<String, Object?>>> tables,
  String table, {
  List<String>? columns,
  String? where,
  List<Object?>? whereArgs,
}) {
  final rows = tables[table] ?? const <Map<String, Object?>>[];
  final filtered = rows.where((row) => _matches(row, where, whereArgs));
  return filtered
      .map(
        (row) => columns == null
            ? Map<String, Object?>.from(row)
            : <String, Object?>{
                for (final column in columns)
                  if (row.containsKey(column)) column: row[column],
              },
      )
      .toList();
}

bool _matches(
  Map<String, Object?> row,
  String? where,
  List<Object?>? whereArgs,
) {
  if (where == null) return true;
  var argIndex = 0;
  for (final condition in where.split(RegExp(r'\s+AND\s+'))) {
    final match = RegExp(
      r'^([a-zA-Z_]+)\s*(=|IS|>=|<=)\s*(\?|[-]?\d+)$',
      caseSensitive: false,
    ).firstMatch(condition.trim());
    if (match == null) return false;
    final field = match.group(1)!;
    final operator = match.group(2)!.toUpperCase();
    final rawValue = match.group(3)!;
    final expected = rawValue == '?'
        ? (whereArgs != null && argIndex < whereArgs.length
              ? whereArgs[argIndex++]
              : null)
        : int.tryParse(rawValue);
    final actual = row[field];
    final result = switch (operator) {
      '=' || 'IS' => actual == expected,
      '>=' =>
        actual is Comparable && expected is Comparable
            ? actual.compareTo(expected) >= 0
            : false,
      '<=' =>
        actual is Comparable && expected is Comparable
            ? actual.compareTo(expected) <= 0
            : false,
      _ => false,
    };
    if (!result) return false;
  }
  return true;
}

int _nextId(List<Map<String, Object?>> rows) {
  final ids = rows.map((row) => row['id']).whereType<int>();
  return ids.isEmpty ? 1 : ids.reduce((a, b) => a > b ? a : b) + 1;
}

class _FailOnceStorage implements Storage {
  _FailOnceStorage(this.delegate);

  final Storage delegate;
  bool _shouldFail = true;

  @override
  dynamic read(String key) => delegate.read(key);

  @override
  Future<void> write(String key, dynamic value) {
    if (_shouldFail) {
      _shouldFail = false;
      throw StateError('Simulated hydrated storage failure.');
    }
    return delegate.write(key, value);
  }

  @override
  Future<void> delete(String key) => delegate.delete(key);

  @override
  Future<void> clear() => delegate.clear();

  @override
  Future<void> close() async {}
}
