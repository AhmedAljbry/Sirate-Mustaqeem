import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../error/error_code.dart';
import '../error/exceptions.dart';
import '../error/failures.dart';
import '../util/constants.dart';
import '../util/model/dua.dart';
import '../util/model/quran.dart';
import '../util/model/tasbih.dart';
import '../../features/tasbih/data/tasbih_session_repository.dart';
import '../../features/zakat/data/zakat_repository.dart';
import 'database_table.dart';

class DatabaseService {
  static const String _bundledDbAssetPath = 'assets/latest.db';

  Future<void> ensureBundledDatabaseIsReady() async {
    final databasesPath = await getDatabasesPath();
    final targetPath = '$databasesPath/$DATABASE_FILE';

    final targetFile = File(targetPath);
    if (await targetFile.exists()) {
      // This database contains user-owned favorites and Tasbih state. Treat the
      // bundled database as a first-install seed; use explicit migrations for
      // future content or schema updates instead of comparing file sizes.
      return;
    }

    final assetData = await rootBundle.load(_bundledDbAssetPath);
    final assetBytes = assetData.buffer.asUint8List();
    await targetFile.writeAsBytes(assetBytes, flush: true);
  }

  Future<bool> checkIfDatabaseExist() async {
    final databasesPath = await getDatabasesPath();
    final pathName = '$databasesPath/$DATABASE_FILE';

    return await File(pathName).exists();
  }

  Future<Either<LocalFailure, Database>> initService(
    BuildContext context,
  ) async {
    try {
      await ensureBundledDatabaseIsReady();
      final databasesPath = await getDatabasesPath();
      final pathName = '$databasesPath/$DATABASE_FILE';

      final Database db = await openDatabase(pathName);
      await Future.wait([
        _ensureQuranFavoritesTable(db),
        _ensureSalahTrackingTables(db),
        _ensureTasbihProgressTable(db),
        TasbihSessionRepository.ensureSchema(db),
        _ensureAzkarTrackingTable(db),
        _ensureFastingTrackingTable(db),
        ZakatRepository.ensureSchema(db),
      ]);
      await TasbihSessionRepository.markInterruptedSessions(db);

      await DatabaseTable.cachedDataFromDb(db, context);

      return Right(db);
    } on LocalException catch (e) {
      return Left(
        LocalFailure(
          message: kReadDatabaseFailed['message'],
          error: kReadDatabaseFailed['errorCode'] as int,
          extraInfo: e.error,
        ),
      );
    } catch (e) {
      return Left(
        LocalFailure(
          message: kReadDatabaseFailed['message'],
          error: kReadDatabaseFailed['errorCode'] as int,
          extraInfo: e.toString(),
        ),
      );
    }
  }

  Future<void> _ensureQuranFavoritesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS quran_favourites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ayat_id INTEGER NOT NULL UNIQUE,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _ensureTasbihProgressTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS tasbih_progress (
        tasbih_id INTEGER PRIMARY KEY,
        current_count INTEGER NOT NULL CHECK (current_count >= 0),
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _ensureAzkarTrackingTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS azkar_completion_records (
        local_date TEXT NOT NULL,
        chapter_id INTEGER NOT NULL,
        item_id INTEGER NOT NULL,
        completed_at TEXT NOT NULL,
        PRIMARY KEY (local_date, chapter_id, item_id)
      )
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_azkar_completion_date
      ON azkar_completion_records(local_date)
    ''');
  }

  Future<void> _ensureFastingTrackingTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS fasting_records (
        local_date TEXT PRIMARY KEY,
        fasting_type TEXT NOT NULL CHECK (
          fasting_type IN ('ramadan', 'makeup', 'voluntary', 'vowed', 'other')
        ),
        note TEXT NOT NULL DEFAULT '',
        recorded_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _ensureSalahTrackingTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS salah_prayer_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        local_date TEXT NOT NULL,
        prayer_key TEXT NOT NULL,
        status TEXT NOT NULL CHECK (
          status IN ('on_time', 'late', 'missed', 'not_applicable')
        ),
        prayer_time TEXT,
        recorded_at TEXT NOT NULL,
        UNIQUE(local_date, prayer_key)
      )
    ''');
    await _upgradeSalahPrayerRecordStatusConstraint(db);
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_salah_records_date
      ON salah_prayer_records(local_date)
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS salah_prayer_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        prayer_key TEXT,
        target_days INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        active INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS salah_tracking_settings (
        setting_key TEXT PRIMARY KEY,
        setting_value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeSalahPrayerRecordStatusConstraint(Database db) async {
    final schema = await db.rawQuery(
      "SELECT sql FROM sqlite_master "
      "WHERE type = 'table' AND name = 'salah_prayer_records'",
    );
    if (schema.isEmpty ||
        schema.first['sql'].toString().contains('not_applicable')) {
      return;
    }

    // Rebuild only this app-owned table, preserving every existing row and id.
    // The migration is transactional so an interrupted upgrade rolls back.
    await db.transaction((transaction) async {
      await transaction.execute('DROP INDEX IF EXISTS idx_salah_records_date');
      await transaction.execute('''
        CREATE TABLE salah_prayer_records_new (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          local_date TEXT NOT NULL,
          prayer_key TEXT NOT NULL,
          status TEXT NOT NULL CHECK (
            status IN ('on_time', 'late', 'missed', 'not_applicable')
          ),
          prayer_time TEXT,
          recorded_at TEXT NOT NULL,
          UNIQUE(local_date, prayer_key)
        )
      ''');
      await transaction.execute('''
        INSERT INTO salah_prayer_records_new
          (id, local_date, prayer_key, status, prayer_time, recorded_at)
        SELECT id, local_date, prayer_key, status, prayer_time, recorded_at
        FROM salah_prayer_records
      ''');
      await transaction.execute('DROP TABLE salah_prayer_records');
      await transaction.execute(
        'ALTER TABLE salah_prayer_records_new '
        'RENAME TO salah_prayer_records',
      );
      await transaction.execute('''
        CREATE INDEX idx_salah_records_date
        ON salah_prayer_records(local_date)
      ''');
    });
  }

  Future<List<Map<String, Object?>>> splitQuranQuery(Database db) async {
    final List<Map<String, Object?>> finalQurans = [];

    for (int i = 1; i <= 4; i++) {
      List<Map<String, Object?>> qurans = await db.rawQuery(
        'SELECT * FROM quran WHERE ayatId <= ${i * 2000} AND ayatId > ${(i - 1) * 2000}',
      );
      finalQurans.addAll(qurans);
    }

    return finalQurans;
  }

  Future<List<Map<String, Object?>>> toggleTasbihFavorite(
    Database db,
    Tasbih tasbih,
  ) async {
    List<Map> selectedTasbih = await db.rawQuery(
      'SELECT * FROM tasbih WHERE id = ?',
      [tasbih.id],
    );

    if (selectedTasbih[0]['favorite'] == 0) {
      await db.rawUpdate('UPDATE tasbih SET favorite = ? WHERE id = ?', [
        1,
        tasbih.id,
      ]);
    } else {
      await db.rawUpdate('UPDATE tasbih SET favorite = ? WHERE id = ?', [
        0,
        tasbih.id,
      ]);
    }

    List<Map<String, Object?>> tasbihs = await db.query('tasbih');

    return tasbihs;
  }

  Future<List<Map<String, Object?>>> createTasbih(
    Database db,
    Map<String, Object> details,
  ) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT id FROM tasbih ORDER BY id DESC LIMIT 1'),
    );

    if (details.containsKey('name') && details.containsKey('counter')) {
      await db.rawInsert(
        'INSERT INTO tasbih(id, name,counter, favorite) VALUES(?, ?, ?, ?)',
        [
          (count! + 1),
          details['name'].toString(),
          details['counter'] as int,
          0,
        ],
      );
    }

    List<Map<String, Object?>> tasbihs = await db.query('tasbih');

    return tasbihs;
  }

  Future<List<Map<String, Object?>>> editTasbih(
    Database db,
    Tasbih tasbih,
    Map<String, Object> details,
  ) async {
    if (details.containsKey('name') && details.containsKey('counter')) {
      await db.rawUpdate(
        'UPDATE tasbih SET name = ?, counter = ? WHERE id = ?',
        [details['name'].toString(), details['counter'] as int, tasbih.id],
      );
    } else if (details.containsKey('name')) {
      await db.rawUpdate('UPDATE tasbih SET name = ? WHERE id = ?', [
        details['name'].toString(),
        tasbih.id,
      ]);
    } else if (details.containsKey('counter')) {
      await db.rawUpdate('UPDATE tasbih SET counter = ? WHERE id = ?', [
        details['counter'] as int,
        tasbih.id,
      ]);
    }

    final newCounter = details['counter'];
    if (newCounter is int && newCounter >= 0) {
      await _ensureTasbihProgressTable(db);
      await db.rawUpdate(
        'UPDATE tasbih_progress '
        'SET current_count = MIN(current_count, ?), updated_at = ? '
        'WHERE tasbih_id = ?',
        [newCounter, DateTime.now().toIso8601String(), tasbih.id],
      );
    }

    List<Map<String, Object?>> tasbihs = await db.query('tasbih');

    return tasbihs;
  }

  Future<List<Map<String, Object?>>> deleteTasbih(
    Database db,
    Tasbih tasbih,
  ) async {
    await db.transaction((transaction) async {
      await transaction.delete(
        'tasbih_progress',
        where: 'tasbih_id = ?',
        whereArgs: [tasbih.id],
      );
      await transaction.rawDelete('DELETE FROM tasbih WHERE id = ?', [
        tasbih.id,
      ]);
    });

    List<Map<String, Object?>> tasbihs = await db.query('tasbih');

    return tasbihs;
  }

  Future<int> getTasbihProgress(Database db, int tasbihId) async {
    await _ensureTasbihProgressTable(db);
    final rows = await db.query(
      'tasbih_progress',
      columns: ['current_count'],
      where: 'tasbih_id = ?',
      whereArgs: [tasbihId],
      limit: 1,
    );
    if (rows.isEmpty) return 0;
    final count = rows.first['current_count'];
    return count is int ? count : int.tryParse('$count') ?? 0;
  }

  Future<void> saveTasbihProgress(
    Database db, {
    required int tasbihId,
    required int currentCount,
  }) async {
    await _ensureTasbihProgressTable(db);
    await db.insert('tasbih_progress', {
      'tasbih_id': tasbihId,
      'current_count': currentCount < 0 ? 0 : currentCount,
      'updated_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, Object?>>> toggleDuaFavorite(
    Database db,
    Dua dua,
  ) async {
    List<Map> selectedDua = await db.rawQuery(
      'SELECT * FROM dua WHERE id = ?',
      [dua.id],
    );

    if (selectedDua[0]['favorite'] == 0) {
      await db.rawUpdate('UPDATE dua SET favorite = ? WHERE id = ?', [
        1,
        dua.id,
      ]);
    } else {
      await db.rawUpdate('UPDATE dua SET favorite = ? WHERE id = ?', [
        0,
        dua.id,
      ]);
    }

    List<Map<String, Object?>> duas = await db.query('dua');

    return duas;
  }

  Future<List<int>> toggleQuranFavorite(Database db, Quran quran) async {
    await _ensureQuranFavoritesTable(db);

    final existing = await db.query(
      'quran_favourites',
      columns: ['id'],
      where: 'ayat_id = ?',
      whereArgs: [quran.ayatId],
      limit: 1,
    );

    if (existing.isEmpty) {
      await db.insert('quran_favourites', {
        'ayat_id': quran.ayatId,
        'created_at': DateTime.now().toIso8601String(),
      });
    } else {
      await db.delete(
        'quran_favourites',
        where: 'ayat_id = ?',
        whereArgs: [quran.ayatId],
      );
    }

    return await getFavoriteAyatIdsByLatest(db);
  }

  Future<List<int>> getFavoriteAyatIdsByLatest(Database db) async {
    await _ensureQuranFavoritesTable(db);

    final rows = await db.query(
      'quran_favourites',
      columns: ['ayat_id'],
      orderBy: 'datetime(created_at) DESC, id DESC',
    );

    return rows
        .map((row) => int.tryParse(row['ayat_id'].toString()))
        .whereType<int>()
        .toList();
  }
}
