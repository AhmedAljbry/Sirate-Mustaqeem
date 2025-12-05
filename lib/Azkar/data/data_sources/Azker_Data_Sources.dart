import 'package:islamic/Azkar/data/models/AzkarCategoryModel.dart';
import 'package:islamic/Azkar/data/models/AzkarModel.dart';
import 'package:islamic/Azkar/data/models/FavoriteCategoryModel.dart';
import 'package:islamic/Azkar/data/models/FavoriteParyerModel.dart';
import 'package:islamic/Azkar/data/models/FavoriteTasbhiModel.dart';
import 'package:islamic/Azkar/data/models/PrayerModel.dart';
import 'package:islamic/Azkar/data/models/SectionsModel.dart';
import 'package:islamic/Core/DatabaseHelper/DatabaseHelper.dart';
import 'package:islamic/Core/Error/Exception.dart';
import 'package:islamic/Core/NetWork/ErrorMessageModel.dart';
import 'package:islamic/Core/utils/Api_Constance.dart'; // ✅ استيراد ApiConstance

abstract class BaseAzkerDataSources {
  Future<List<AzkarCategoryModel>> getAzkarCategory();
  Future<FavoriteCategoryModel> setFavoriteCategory({
    required int idCategory,
    required int idItem,
  });
  Future<List<FavoriteCategoryModel>> getFavoriteCategory();
  Future<List<AzkarModel>> getAzkar();
  Future<FavoriteTasbhiModel> setFavoriteAzkar({
    required int idCategory,
    required int idItem,
  });
  Future<List<FavoriteTasbhiModel>> getFavoriteAzkar();
  Future<List<PrayerModel>> getPrayer();
  Future<FavoritePrayerModel> setFavoritePrayer({
    required int idCategory,
    required int idItem,
  });
  Future<List<FavoritePrayerModel>> getFavoritePrayer();
  Future<List<SectionsModel>> getSections();
}

class AzkerDataSources extends BaseAzkerDataSources {
  final UniversalDatabaseHelper _databaseHelper;

  AzkerDataSources(this._databaseHelper);

  Future<void> _initDatabase() async {
    await _databaseHelper.init(
      dbName: ApiConstance.localDbName, // ✅ استخدام الثابت
      fromAsset: true,
    ).catchError((e) {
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
  Future<List<AzkarCategoryModel>> getAzkarCategory() async {
    try {
      await _initDatabase();
      final data = await _databaseHelper.getAll(ApiConstance.tableAzkarCategory); // ✅
      return data.map((json) => AzkarCategoryModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching AzkarCategory: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<FavoriteCategoryModel> setFavoriteCategory({
    required int idCategory,
    required int idItem,
  }) async {
    try {
      await _initDatabase();
      await _databaseHelper.insert(ApiConstance.tableFavoriteCategory, {
        'idCategory': idCategory,
        'idItem': idItem,
      });
      return FavoriteCategoryModel(id: idCategory, itemId: idItem);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error setting FavoriteCategory: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<List<FavoriteCategoryModel>> getFavoriteCategory() async {
    try {
      await _initDatabase();
      final data = await _databaseHelper.getAll(ApiConstance.tableFavoriteCategory); // ✅
      return data.map((json) => FavoriteCategoryModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching FavoriteCategory: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<List<AzkarModel>> getAzkar() async {
    try {
      await _initDatabase();
      final data = await _databaseHelper.getAll(ApiConstance.tableAzkar); // ✅
      return data.map((json) => AzkarModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching Azkar: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<FavoriteTasbhiModel> setFavoriteAzkar({
    required int idCategory,
    required int idItem,
  }) async {
    try {
      await _initDatabase();
      await _databaseHelper.insert(ApiConstance.tableFavoriteAzkar, {
        'idCategory': idCategory,
        'idItem': idItem,
      });
      return FavoriteTasbhiModel(id: idCategory, itemId: idItem);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error setting FavoriteAzkar: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<List<FavoriteTasbhiModel>> getFavoriteAzkar() async {
    try {
      await _initDatabase();
      final data = await _databaseHelper.getAll(ApiConstance.tableFavoriteAzkar); // ✅
      return data.map((json) => FavoriteTasbhiModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching FavoriteAzkar: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<List<PrayerModel>> getPrayer() async {
    try {
      await _initDatabase();
      final data = await _databaseHelper.getAll(ApiConstance.tablePrayer); // ✅
      return data.map((json) => PrayerModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching Prayer: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<FavoritePrayerModel> setFavoritePrayer({
    required int idCategory,
    required int idItem,
  }) async {
    try {
      await _initDatabase();
      await _databaseHelper.insert(ApiConstance.tableFavoritePrayer, {
        'idCategory': idCategory,
        'idItem': idItem,
      });
      return FavoritePrayerModel(id: idCategory, itemId: idItem);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error setting FavoritePrayer: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<List<FavoritePrayerModel>> getFavoritePrayer() async {
    try {
      await _initDatabase();
      final data = await _databaseHelper.getAll(ApiConstance.tableFavoritePrayer); // ✅
      return data.map((json) => FavoritePrayerModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching FavoritePrayer: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<List<SectionsModel>> getSections() async {
    try {
      await _initDatabase();
      final data = await _databaseHelper.getAll(ApiConstance.tableAzkarSections); // ✅
      return data.map((json) => SectionsModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching Sections: ${e.toString()}',
          success: false,
        ),
      );
    }
  }
}
