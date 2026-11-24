import 'package:flutter_test/flutter_test.dart';
import 'package:sirat_e_mustaqeem/src/features/azkar/data/azkar_tracking_repository.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  test(
    'records and removes an explicit completion for the selected day',
    () async {
      final database = _AzkarDatabase();
      final repository = AzkarTrackingRepository(database);
      final date = DateTime(2026, 11, 24, 8);

      expect(
        await repository.toggleItem(chapterId: 3, itemId: 8, date: date),
        isTrue,
      );
      expect(await repository.getCompletedItemIds(chapterId: 3, date: date), {
        8,
      });
      expect(await repository.getCompletedCount(date: date), 1);
      expect(
        await repository.getCompletedCount(date: DateTime(2026, 11, 25)),
        0,
      );

      expect(
        await repository.toggleItem(chapterId: 3, itemId: 8, date: date),
        isFalse,
      );
      expect(
        await repository.getCompletedItemIds(chapterId: 3, date: date),
        isEmpty,
      );
      expect(await repository.getCompletedCount(date: date), 0);
    },
  );
}

class _AzkarDatabase extends Fake implements Database {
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
    if (table != 'azkar_completion_records') return [];
    final matching = _records.where((row) {
      if (where == 'local_date = ?') return row['local_date'] == whereArgs![0];
      if (where == 'local_date = ? AND chapter_id = ?') {
        return row['local_date'] == whereArgs![0] &&
            row['chapter_id'] == whereArgs[1];
      }
      if (where == 'local_date = ? AND chapter_id = ? AND item_id = ?') {
        return row['local_date'] == whereArgs![0] &&
            row['chapter_id'] == whereArgs[1] &&
            row['item_id'] == whereArgs[2];
      }
      return true;
    }).toList();
    final selected = matching.map((row) {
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
    if (table == 'azkar_completion_records') {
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
    if (table != 'azkar_completion_records') return 0;
    final before = _records.length;
    _records.removeWhere(
      (row) =>
          row['local_date'] == whereArgs![0] &&
          row['chapter_id'] == whereArgs[1] &&
          row['item_id'] == whereArgs[2],
    );
    return before - _records.length;
  }
}
