import 'package:islamic/AzkarParyer/data/models/AzkarPrayerCategoryModel.dart';
import 'package:islamic/AzkarParyer/data/models/AzkarPrayerItemModel.dart';
import 'package:islamic/Core/DatabaseHelper/DatabaseHelper.dart';
import 'package:islamic/Core/Error/Exception.dart';
import 'package:islamic/Core/NetWork/ErrorMessageModel.dart';
import 'package:islamic/Core/utils/Api_Constance.dart';
// إضافة الاستيراد

abstract class BaseAzkarPrayerLocalDataSources {
  Future<List<AzkarPrayerCategoryModel>> getAzkarPrayerCategory();
  Future<List<AzkarPrayerCategoryModel>> searchAzkarPrayerCategory({required String search});
  Future<List<AzkarPrayerItemModel>> getAzkarPrayerItem();
  Future<List<AzkarPrayerItemModel>> searchAzkarPrayerItem({required String search});
}

class AzkarPrayerLocalDataSources extends BaseAzkarPrayerLocalDataSources {
  final UniversalDatabaseHelper _dbHelper;

  AzkarPrayerLocalDataSources(this._dbHelper);

  Future<void> _initDatabase() async {
    await _dbHelper.init(dbName: ApiConstance.localDbazkar, fromAsset: true).then((value) {
      print('Database opened successfully.');
    }).catchError((e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error initializing database: ${e.toString()}',
          success: false,
        ),
      );
    });
  }

  @override
  Future<List<AzkarPrayerCategoryModel>> getAzkarPrayerCategory() async {
    try {
      await _initDatabase();
      final data = await _dbHelper.getAll(ApiConstance.azkarCategoryTable);
      print('Fetched category: ${data.first}');
      return data.map((json) => AzkarPrayerCategoryModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching AzkarPrayerCategory: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<List<AzkarPrayerCategoryModel>> searchAzkarPrayerCategory({required String search}) async {
    try {
      await _initDatabase();
      final data = await _dbHelper.rawQuery(
        'SELECT * FROM ${ApiConstance.azkarCategoryTable} WHERE name LIKE ?',
        ['%$search%'],
      );
      return data.map((json) => AzkarPrayerCategoryModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error searching AzkarPrayerCategory: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<List<AzkarPrayerItemModel>> getAzkarPrayerItem() async {
    try {
      await _initDatabase();
      final data = await _dbHelper.getAll(ApiConstance.azkarItemTable);
      return data.map((json) => AzkarPrayerItemModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching AzkarPrayerItem: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<List<AzkarPrayerItemModel>> searchAzkarPrayerItem({required String search}) async {
    try {
      await _initDatabase();
      final data = await _dbHelper.rawQuery(
        'SELECT * FROM ${ApiConstance.azkarItemTable} WHERE content LIKE ?',
        ['%$search%'],
      );
      return data.map((json) => AzkarPrayerItemModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error searching AzkarPrayerItem: ${e.toString()}',
          success: false,
        ),
      );
    }
  }
}
