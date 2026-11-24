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
  late Directory storageDirectory;
  late HydratedStorage storage;

  setUpAll(() async {
    storageDirectory = await Directory.systemTemp.createTemp(
      'sirat-backup-test-',
    );
    storage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory(storageDirectory.path),
    );
    HydratedBloc.storage = storage;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDownAll(() async {
    await storage.close();
    await storageDirectory.delete(recursive: true);
  });

  test('creates a local archive that passes its own integrity check', () async {
    final service = UserBackupService(_EmptyDatabase());

    final bytes = await service.createArchive();
    final preview = service.inspectArchive(bytes);

    expect(bytes, isNotEmpty);
    expect(preview.createdAt, isA<DateTime>());
    expect(preview.formatVersion, 7);
    expect(preview.prayerRecords, 0);
    expect(preview.quranBookmarks, 0);
    expect(preview.favoriteHadiths, 0);
    expect(preview.tasbihProgress, 0);
    expect(preview.tasbihSessions, 0);
    expect(preview.azkarRecords, 0);
    expect(preview.fastingRecords, 0);
    expect(preview.hasSalawatReminderSettings, isTrue);
    expect(preview.salawatReminderEnabled, isFalse);
  });

  test('previews validated Zakat history in version 7 backups', () {
    final service = UserBackupService(_EmptyDatabase());
    final payload = _version7Payload();
    (payload['database']! as Map<String, Object?>)['zakatCalculations'] = [
      _zakatRecord(),
    ];

    final preview = service.inspectArchive(
      _archiveForPayload(payload, version: 7),
    );

    expect(preview.zakatCalculations, 1);
  });

  test(
    'rejects Zakat history whose stored due amount does not match inputs',
    () {
      final service = UserBackupService(_EmptyDatabase());
      final payload = _version7Payload();
      (payload['database']! as Map<String, Object?>)['zakatCalculations'] = [
        {..._zakatRecord(), 'zakat_due': 1},
      ];

      expect(
        () => service.inspectArchive(_archiveForPayload(payload, version: 7)),
        throwsFormatException,
      );
    },
  );

  test('accepts a valid version 1 backup without Tasbih progress', () {
    final service = UserBackupService(_EmptyDatabase());
    final bytes = _archiveForPayload(_legacyPayload(), version: 1);

    expect(service.inspectArchive(bytes).tasbihProgress, 0);
  });

  test('accepts a valid version 2 backup without Azkar records', () {
    final service = UserBackupService(_EmptyDatabase());
    final payload = _legacyPayload();
    (payload['database']! as Map<String, Object?>)['tasbihProgress'] =
        <Object?>[];

    expect(
      service
          .inspectArchive(_archiveForPayload(payload, version: 2))
          .azkarRecords,
      0,
    );
  });

  test('continues to accept version 5 backups without Tasbih history', () {
    final service = UserBackupService(_EmptyDatabase());
    final payload = _legacyPayload();
    (payload['database']! as Map<String, Object?>)
      ..['tasbihProgress'] = <Object?>[]
      ..['azkarCompletionRecords'] = <Object?>[]
      ..['fastingRecords'] = <Object?>[];
    payload['preferences'] = <String, Object?>{
      'hadithFavorites': <String>[],
      'salawatReminderEnabled': true,
      'salawatReminderIntervalHours': 6,
    };

    final preview = service.inspectArchive(
      _archiveForPayload(payload, version: 5),
    );

    expect(preview.formatVersion, 5);
    expect(preview.tasbihSessions, 0);
    expect(preview.salawatReminderEnabled, isTrue);
  });

  test('previews validated Azkar completion records', () {
    final service = UserBackupService(_EmptyDatabase());
    final payload = _legacyPayload();
    final database = payload['database']! as Map<String, Object?>;
    database['tasbihProgress'] = <Object?>[];
    database['azkarCompletionRecords'] = [
      {
        'local_date': '2026-11-24',
        'chapter_id': 2,
        'item_id': 5,
        'completed_at': DateTime.utc(2026, 11, 24).toIso8601String(),
      },
    ];

    expect(
      service
          .inspectArchive(_archiveForPayload(payload, version: 3))
          .azkarRecords,
      1,
    );
  });

  test('previews validated fasting records in version 4 backups', () {
    final service = UserBackupService(_EmptyDatabase());
    final payload = _legacyPayload();
    final database = payload['database']! as Map<String, Object?>;
    database['tasbihProgress'] = <Object?>[];
    database['azkarCompletionRecords'] = <Object?>[];
    database['fastingRecords'] = [
      {
        'local_date': '2026-11-24',
        'fasting_type': 'voluntary',
        'note': 'Monday fast',
        'recorded_at': DateTime.utc(2026, 11, 24).toIso8601String(),
      },
    ];

    final preview = service.inspectArchive(
      _archiveForPayload(payload, version: 4),
    );

    expect(preview.formatVersion, 4);
    expect(preview.fastingRecords, 1);
  });

  test('previews validated Tasbih session history in version 6 backups', () {
    final service = UserBackupService(_EmptyDatabase());
    final payload = _legacyPayload();
    final database = payload['database']! as Map<String, Object?>;
    database['tasbihItems'] = [
      {'id': 8, 'name': 'الحمد لله', 'counter': 33, 'favorite': 0},
    ];
    database['tasbihProgress'] = <Object?>[];
    database['azkarCompletionRecords'] = <Object?>[];
    database['fastingRecords'] = <Object?>[];
    database['tasbihSessions'] = [
      {
        'session_id': '8_1795536000000000',
        'tasbih_id': 8,
        'tasbih_name': 'الحمد لله',
        'target_count': 33,
        'count': 33,
        'local_date': '2026-11-24',
        'started_at': '2026-11-24T08:00:00.000',
        'ended_at': '2026-11-24T08:05:00.000',
        'status': 'completed',
      },
    ];
    payload['preferences'] = <String, Object?>{
      'hadithFavorites': <String>[],
      'salawatReminderEnabled': false,
      'salawatReminderIntervalHours': 3,
    };

    final preview = service.inspectArchive(
      _archiveForPayload(payload, version: 6),
    );

    expect(preview.formatVersion, 6);
    expect(preview.tasbihSessions, 1);
  });

  test('rejects completed Tasbih sessions below their target', () {
    final service = UserBackupService(_EmptyDatabase());
    final payload = _legacyPayload();
    final database = payload['database']! as Map<String, Object?>;
    database['tasbihProgress'] = <Object?>[];
    database['azkarCompletionRecords'] = <Object?>[];
    database['fastingRecords'] = <Object?>[];
    database['tasbihSessions'] = [
      {
        'session_id': '8_1',
        'tasbih_id': 8,
        'tasbih_name': 'ذكر',
        'target_count': 33,
        'count': 32,
        'local_date': '2026-11-24',
        'started_at': '2026-11-24T08:00:00.000',
        'ended_at': '2026-11-24T08:05:00.000',
        'status': 'completed',
      },
    ];
    payload['preferences'] = <String, Object?>{
      'hadithFavorites': <String>[],
      'salawatReminderEnabled': false,
      'salawatReminderIntervalHours': 3,
    };

    expect(
      () => service.inspectArchive(_archiveForPayload(payload, version: 6)),
      throwsFormatException,
    );
  });

  test('rejects duplicate fasting dates in version 4 backups', () {
    final service = UserBackupService(_EmptyDatabase());
    final payload = _legacyPayload();
    final database = payload['database']! as Map<String, Object?>;
    database['tasbihProgress'] = <Object?>[];
    database['azkarCompletionRecords'] = <Object?>[];
    final record = {
      'local_date': '2026-11-24',
      'fasting_type': 'voluntary',
      'note': '',
      'recorded_at': DateTime.utc(2026, 11, 24).toIso8601String(),
    };
    database['fastingRecords'] = [record, Map<String, Object?>.from(record)];

    expect(
      () => service.inspectArchive(_archiveForPayload(payload, version: 4)),
      throwsFormatException,
    );
  });

  test('rejects Tasbih progress beyond its configured target', () {
    final service = UserBackupService(_EmptyDatabase());
    final payload = _legacyPayload();
    final database = payload['database']! as Map<String, Object?>;
    database['tasbihItems'] = [
      {'id': 8, 'name': 'Dhikr', 'counter': 10, 'favorite': 0},
    ];
    database['tasbihProgress'] = [
      {
        'tasbih_id': 8,
        'current_count': 11,
        'updated_at': DateTime.utc(2026, 11, 24).toIso8601String(),
      },
    ];
    final bytes = _archiveForPayload(payload, version: 2);

    expect(() => service.inspectArchive(bytes), throwsFormatException);
  });

  test('rejects a backup whose payload digest does not match', () {
    final service = UserBackupService(_EmptyDatabase());
    final bytes = _archiveWithModifiedPayload();

    expect(() => service.inspectArchive(bytes), throwsFormatException);
  });
}

Uint8List _archiveWithModifiedPayload() {
  final originalPayload = utf8.encode(jsonEncode(_legacyPayload()));
  final manifest = <String, Object?>{
    'format': 'sirate-mustaqeem-user-backup',
    'version': 1,
    'createdAt': DateTime.utc(2026, 11, 24).toIso8601String(),
    'payloadSha256': sha256.convert(originalPayload).toString(),
  };
  final alteredPayload = List<int>.of(originalPayload)..[0] = 0x20;
  final archive = Archive()
    ..addFile(
      ArchiveFile.bytes('manifest.json', utf8.encode(jsonEncode(manifest))),
    )
    ..addFile(ArchiveFile.bytes('payload.json', alteredPayload));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

Map<String, Object?> _legacyPayload() => <String, Object?>{
  'database': {
    'prayerRecords': <Object?>[],
    'prayerGoals': <Object?>[],
    'prayerSettings': <Object?>[],
    'quranBookmarks': <Object?>[],
    'tasbihItems': <Object?>[],
    'favoriteDuaIds': <Object?>[],
  },
  'preferences': {'hadithFavorites': <String>[]},
  'hydrated': <String, Object?>{},
};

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

Map<String, Object?> _version7Payload() {
  final payload = _legacyPayload();
  (payload['database']! as Map<String, Object?>)
    ..['tasbihProgress'] = <Object?>[]
    ..['tasbihSessions'] = <Object?>[]
    ..['azkarCompletionRecords'] = <Object?>[]
    ..['fastingRecords'] = <Object?>[]
    ..['zakatCalculations'] = <Object?>[];
  payload['preferences'] = <String, Object?>{
    'hadithFavorites': <String>[],
    'salawatReminderEnabled': false,
    'salawatReminderIntervalHours': 3,
  };
  return payload;
}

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

class _EmptyDatabase implements Database {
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
  }) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
