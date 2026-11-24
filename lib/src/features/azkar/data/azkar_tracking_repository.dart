import 'package:sqflite/sqflite.dart';

class AzkarTrackingRepository {
  const AzkarTrackingRepository(this._database);

  final Database _database;

  Future<Set<int>> getCompletedItemIds({
    required int chapterId,
    DateTime? date,
  }) async {
    final rows = await _database.query(
      'azkar_completion_records',
      columns: ['item_id'],
      where: 'local_date = ? AND chapter_id = ?',
      whereArgs: [_localDateKey(date ?? DateTime.now()), chapterId],
    );
    return rows.map((row) => row['item_id'] as int).toSet();
  }

  Future<int> getCompletedCount({DateTime? date}) async {
    final rows = await _database.query(
      'azkar_completion_records',
      columns: ['item_id'],
      where: 'local_date = ?',
      whereArgs: [_localDateKey(date ?? DateTime.now())],
    );
    return rows.length;
  }

  Future<bool> toggleItem({
    required int chapterId,
    required int itemId,
    DateTime? date,
  }) async {
    final dateKey = _localDateKey(date ?? DateTime.now());
    final existing = await _database.query(
      'azkar_completion_records',
      columns: ['item_id'],
      where: 'local_date = ? AND chapter_id = ? AND item_id = ?',
      whereArgs: [dateKey, chapterId, itemId],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      await _database.delete(
        'azkar_completion_records',
        where: 'local_date = ? AND chapter_id = ? AND item_id = ?',
        whereArgs: [dateKey, chapterId, itemId],
      );
      return false;
    }

    await _database.insert('azkar_completion_records', {
      'local_date': dateKey,
      'chapter_id': chapterId,
      'item_id': itemId,
      'completed_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    return true;
  }
}

String _localDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
