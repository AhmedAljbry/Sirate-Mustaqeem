import 'package:sqflite/sqflite.dart';

import '../../../core/util/model/tasbih.dart';

class TasbihSessionSummary {
  const TasbihSessionSummary({
    required this.sessions,
    required this.repetitions,
    required this.completedSessions,
  });

  final int sessions;
  final int repetitions;
  final int completedSessions;
}

class TasbihHistoryData {
  const TasbihHistoryData({
    required this.today,
    required this.thisMonth,
    required this.recentSessions,
  });

  final TasbihSessionSummary today;
  final TasbihSessionSummary thisMonth;
  final List<Map<String, Object?>> recentSessions;
}

class TasbihSessionRepository {
  const TasbihSessionRepository(this._database);

  final Database _database;

  static Future<void> ensureSchema(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS tasbih_sessions (
        session_id TEXT PRIMARY KEY,
        tasbih_id INTEGER NOT NULL,
        tasbih_name TEXT NOT NULL,
        target_count INTEGER NOT NULL CHECK (target_count > 0),
        count INTEGER NOT NULL CHECK (count >= 0),
        local_date TEXT NOT NULL,
        started_at TEXT NOT NULL,
        ended_at TEXT,
        status TEXT NOT NULL CHECK (
          status IN ('in_progress', 'partial', 'completed', 'reset', 'interrupted')
        )
      )
    ''');
    await database.execute('''
      CREATE INDEX IF NOT EXISTS idx_tasbih_sessions_date
      ON tasbih_sessions(local_date, started_at)
    ''');
  }

  static Future<void> markInterruptedSessions(Database database) async {
    await ensureSchema(database);
    await database.update(
      'tasbih_sessions',
      {'status': 'interrupted', 'ended_at': DateTime.now().toIso8601String()},
      where: 'status = ?',
      whereArgs: ['in_progress'],
    );
  }

  Future<String> startSession(Tasbih tasbih, {required int targetCount}) async {
    if (targetCount < 1 || targetCount > tasbih.counter) {
      throw ArgumentError.value(targetCount, 'targetCount');
    }
    await ensureSchema(_database);
    final startedAt = DateTime.now();
    final sessionId = '${tasbih.id}_${startedAt.microsecondsSinceEpoch}';
    await _database.transaction((transaction) async {
      await transaction.update(
        'tasbih_sessions',
        {'status': 'interrupted', 'ended_at': startedAt.toIso8601String()},
        where: 'tasbih_id = ? AND status = ?',
        whereArgs: [tasbih.id, 'in_progress'],
      );
      await transaction.insert('tasbih_sessions', {
        'session_id': sessionId,
        'tasbih_id': tasbih.id,
        'tasbih_name': tasbih.name,
        'target_count': targetCount,
        'count': 0,
        'local_date': _localDateKey(startedAt),
        'started_at': startedAt.toIso8601String(),
        'status': 'in_progress',
      });
    });
    return sessionId;
  }

  Future<void> recordCount({
    required int tasbihId,
    required String sessionId,
    required int sessionCount,
    required int currentCount,
    required int targetCount,
  }) async {
    await ensureSchema(_database);
    final updatedAt = DateTime.now().toIso8601String();
    final isComplete = sessionCount >= targetCount;
    await _database.transaction((transaction) async {
      await transaction.insert('tasbih_progress', {
        'tasbih_id': tasbihId,
        'current_count': currentCount.clamp(0, targetCount).toInt(),
        'updated_at': updatedAt,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await transaction.update(
        'tasbih_sessions',
        {
          'count': sessionCount,
          'status': isComplete ? 'completed' : 'in_progress',
          'ended_at': isComplete ? updatedAt : null,
        },
        where: 'session_id = ? AND status = ?',
        whereArgs: [sessionId, 'in_progress'],
      );
    });
  }

  Future<void> endSession({
    required String sessionId,
    required String status,
  }) async {
    if (!{'partial', 'reset'}.contains(status)) {
      throw ArgumentError.value(status, 'status');
    }
    await ensureSchema(_database);
    await _database.update(
      'tasbih_sessions',
      {'status': status, 'ended_at': DateTime.now().toIso8601String()},
      where: 'session_id = ? AND status = ?',
      whereArgs: [sessionId, 'in_progress'],
    );
  }

  Future<void> resetCounter({
    required int tasbihId,
    required String? sessionId,
  }) async {
    await ensureSchema(_database);
    final now = DateTime.now().toIso8601String();
    await _database.transaction((transaction) async {
      if (sessionId != null) {
        await transaction.update(
          'tasbih_sessions',
          {'status': 'reset', 'ended_at': now},
          where: 'session_id = ? AND status = ?',
          whereArgs: [sessionId, 'in_progress'],
        );
      }
      await transaction.insert('tasbih_progress', {
        'tasbih_id': tasbihId,
        'current_count': 0,
        'updated_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Future<TasbihHistoryData> loadHistory({int limit = 100}) async {
    await ensureSchema(_database);
    final now = DateTime.now();
    final todayKey = _localDateKey(now);
    final monthStart = _localDateKey(DateTime(now.year, now.month));
    final todayRows = await _database.query(
      'tasbih_sessions',
      where: 'local_date = ?',
      whereArgs: [todayKey],
    );
    final monthRows = await _database.query(
      'tasbih_sessions',
      where: 'local_date >= ? AND local_date <= ?',
      whereArgs: [monthStart, todayKey],
    );
    final recentSessions = await _database.query(
      'tasbih_sessions',
      where: 'count > 0',
      orderBy: 'started_at DESC',
      limit: limit,
    );
    return TasbihHistoryData(
      today: _summary(todayRows),
      thisMonth: _summary(monthRows),
      recentSessions: recentSessions,
    );
  }

  static TasbihSessionSummary _summary(List<Map<String, Object?>> rows) =>
      TasbihSessionSummary(
        sessions: rows.where((row) => _toInt(row['count']) > 0).length,
        repetitions: rows.fold<int>(
          0,
          (sum, row) => sum + _toInt(row['count']),
        ),
        completedSessions: rows
            .where(
              (row) => _toInt(row['count']) > 0 && row['status'] == 'completed',
            )
            .length,
      );

  static int _toInt(Object? value) =>
      value is int ? value : int.tryParse('$value') ?? 0;

  static String _localDateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
