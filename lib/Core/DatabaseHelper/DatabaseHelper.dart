import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// 🗃️ Universal Database Helper
/// كلاس موحد لإدارة قواعد البيانات باستخدام Sqflite في Flutter.
class UniversalDatabaseHelper {
  static final UniversalDatabaseHelper _instance = UniversalDatabaseHelper._internal();

  factory UniversalDatabaseHelper({required String dbName}) => _instance;
  UniversalDatabaseHelper._internal();

  Database? _database;
  String? _dbName;

  /// ⚙️ تهيئة قاعدة البيانات
  Future<void> init({
    required String dbName,
    bool fromAsset = false,
    String assetPath = 'Assets/Database',
  }) async {
    _dbName = dbName;

    final dbPath = await getDatabasesPath();
    final fullPath = join(dbPath, dbName);

    final exists = await databaseExists(fullPath);
    if (!exists && fromAsset) {
      await _copyDatabaseFromAssets(fullPath, assetPath);
    }

    _database = await openDatabase(fullPath);
    print('✅ Database [$dbName] opened at: $fullPath');
  }

  /// 📦 نسخ قاعدة بيانات من ملفات الأصول
  Future<void> _copyDatabaseFromAssets(String fullPath, String assetPath) async {
    try {
      final ByteData data = await rootBundle.load('$assetPath/$_dbName');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await File(fullPath).writeAsBytes(bytes, flush: true);
      print('📦 Database copied from assets to: $fullPath');
    } catch (e) {
      throw Exception('❌ Failed to copy database from assets: $e');
    }
  }

  /// 💾 الحصول على نسخة قاعدة البيانات المفتوحة
  Future<Database> get database async {
    if (_database == null) {
      throw Exception('❌ Database not initialized. Call init() before usage.');
    }
    return _database!;
  }

  /// ➕ إدخال بيانات في الجدول
  Future<int> insert(String table, Map<String, dynamic> data) async {
    try {
      final db = await database;
      return await db.insert(table, data);
    } catch (e) {
      throw Exception('❌ Failed to insert into [$table]: $e');
    }
  }

  /// 🔍 جلب كل السجلات من جدول محدد
  Future<List<Map<String, dynamic>>> getAll(String table) async {
    try {
      final db = await database;
      return await db.query(table);
    } catch (e) {
      throw Exception('❌ Failed to fetch records from [$table]: $e');
    }
  }

  /// 🧠 تنفيذ استعلام SQL خام
  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List<Object?>? arguments]) async {
    try {
      final db = await database;
      return await db.rawQuery(sql, arguments);
    } catch (e) {
      throw Exception('❌ Raw query failed: $e');
    }
  }

  /// ♻️ تحديث بيانات في الجدول
  Future<int> update(
      String table,
      Map<String, dynamic> data,
      String where,
      List<dynamic> whereArgs,
      ) async {
    try {
      final db = await database;
      return await db.update(
        table,
        data,
        where: where,
        whereArgs: whereArgs,
      );
    } catch (e) {
      throw Exception('❌ Failed to update [$table]: $e');
    }
  }

  /// 🗑️ حذف بيانات من الجدول
  Future<int> delete(
      String table,
      String where,
      List<dynamic> whereArgs,
      ) async {
    try {
      final db = await database;
      return await db.delete(
        table,
        where: where,
        whereArgs: whereArgs,
      );
    } catch (e) {
      throw Exception('❌ Failed to delete from [$table]: $e');
    }
  }

  /// 📴 إغلاق الاتصال بقاعدة البيانات
  Future<void> close() async {
    try {
      final db = await database;
      await db.close();
      _database = null;
      print('📴 Database connection closed.');
    } catch (e) {
      throw Exception('❌ Failed to close database: $e');
    }
  }
}
