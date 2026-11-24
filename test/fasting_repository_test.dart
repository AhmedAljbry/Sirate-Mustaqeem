import 'package:flutter_test/flutter_test.dart';
import 'package:sirat_e_mustaqeem/src/features/fasting/data/fasting_repository.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  test(
    'stores explicit local-date fasts and updates them without duplicates',
    () async {
      final database = _FastingDatabase();
      final repository = FastingRepository(database);
      final date = DateTime(2026, 11, 24, 21);

      await repository.saveRecord(
        date: date,
        type: FastingType.voluntary,
        note: '  Monday  ',
      );
      await repository.saveRecord(
        date: DateTime(2026, 11, 24, 6),
        type: FastingType.makeup,
      );

      final record = await repository.getRecord(date);
      expect(record?.date, DateTime(2026, 11, 24));
      expect(record?.type, FastingType.makeup);
      expect(record?.note, isEmpty);
      expect(
        await repository.getRecordsBetween(
          DateTime(2026, 11, 24),
          DateTime(2026, 11, 24),
        ),
        hasLength(1),
      );

      await repository.deleteRecord(date);
      expect(await repository.getRecord(date), isNull);
    },
  );

  test('rejects notes longer than the backup-supported limit', () async {
    final repository = FastingRepository(_FastingDatabase());

    await expectLater(
      repository.saveRecord(
        date: DateTime(2026, 11, 24),
        type: FastingType.other,
        note: 'x' * 501,
      ),
      throwsArgumentError,
    );
  });
}

class _FastingDatabase extends Fake implements Database {
  final List<Map<String, Object?>> _records = [];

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
  }) async {
    if (table != 'fasting_records') return [];
    final rows = _records.where((row) {
      if (where == 'local_date = ?') return row['local_date'] == whereArgs![0];
      if (where == 'local_date >= ? AND local_date <= ?') {
        final date = row['local_date']! as String;
        return date.compareTo(whereArgs![0]! as String) >= 0 &&
            date.compareTo(whereArgs[1]! as String) <= 0;
      }
      return true;
    }).toList();
    final selected = rows.map((row) {
      if (columns == null) return Map<String, Object?>.from(row);
      return <String, Object?>{
        for (final column in columns) column: row[column],
      };
    }).toList();
    return limit == null ? selected : selected.take(limit).toList();
  }

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    if (table == 'fasting_records') {
      _records.removeWhere((row) => row['local_date'] == values['local_date']);
      _records.add(Map<String, Object?>.from(values));
    }
    return 1;
  }

  @override
  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    if (table != 'fasting_records') return 0;
    final before = _records.length;
    _records.removeWhere((row) => row['local_date'] == whereArgs![0]);
    return before - _records.length;
  }
}
