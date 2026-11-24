import 'package:sqflite/sqflite.dart';

enum FastingType {
  ramadan('ramadan', 'Ramadan'),
  makeup('makeup', 'Make-up'),
  voluntary('voluntary', 'Voluntary'),
  vowed('vowed', 'Vowed'),
  other('other', 'Other');

  const FastingType(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static FastingType? fromStorage(String? value) {
    for (final type in FastingType.values) {
      if (type.storageKey == value) return type;
    }
    return null;
  }
}

class FastingRecord {
  const FastingRecord({
    required this.date,
    required this.type,
    required this.recordedAt,
    this.note = '',
  });

  final DateTime date;
  final FastingType type;
  final DateTime recordedAt;
  final String note;

  factory FastingRecord.fromMap(Map<String, Object?> row) {
    final type = FastingType.fromStorage(row['fasting_type']?.toString());
    if (type == null) {
      throw const FormatException('Invalid fasting record type.');
    }
    return FastingRecord(
      date: DateTime.parse(row['local_date'].toString()),
      type: type,
      note: row['note']?.toString() ?? '',
      recordedAt: DateTime.parse(row['recorded_at'].toString()),
    );
  }
}

class FastingRepository {
  const FastingRepository(this._database);

  final Database _database;

  Future<List<FastingRecord>> getRecordsBetween(
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _database.query(
      'fasting_records',
      where: 'local_date >= ? AND local_date <= ?',
      whereArgs: [_localDateKey(start), _localDateKey(end)],
      orderBy: 'local_date ASC',
    );
    return rows.map(FastingRecord.fromMap).toList(growable: false);
  }

  Future<FastingRecord?> getRecord(DateTime date) async {
    final rows = await _database.query(
      'fasting_records',
      where: 'local_date = ?',
      whereArgs: [_localDateKey(date)],
      limit: 1,
    );
    return rows.isEmpty ? null : FastingRecord.fromMap(rows.first);
  }

  /// Stores only an explicitly recorded fast. Unrecorded dates remain unknown.
  Future<void> saveRecord({
    required DateTime date,
    required FastingType type,
    String note = '',
  }) async {
    final normalizedNote = note.trim();
    if (normalizedNote.length > 500) {
      throw ArgumentError.value(
        note,
        'note',
        'Must be 500 characters or less.',
      );
    }
    await _database.insert('fasting_records', {
      'local_date': _localDateKey(date),
      'fasting_type': type.storageKey,
      'note': normalizedNote,
      'recorded_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteRecord(DateTime date) async {
    await _database.delete(
      'fasting_records',
      where: 'local_date = ?',
      whereArgs: [_localDateKey(date)],
    );
  }
}

String _localDateKey(DateTime date) {
  final local = DateTime(date.year, date.month, date.day);
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}
