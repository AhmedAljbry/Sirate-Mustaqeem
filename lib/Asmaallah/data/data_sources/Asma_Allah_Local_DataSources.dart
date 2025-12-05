import 'package:islamic/Asmaallah/data/models/AsmaAllahModel/AsmaAllahModel.dart';
import 'package:islamic/Asmaallah/data/models/QuranDuaModel.dart';
import 'package:islamic/Asmaallah/data/models/TasbihModel.dart';
import 'package:islamic/Core/DatabaseHelper/DatabaseHelper.dart';
import 'package:islamic/Core/Error/Exception.dart';
import 'package:islamic/Core/NetWork/ErrorMessageModel.dart';
import 'package:islamic/Core/utils/Api_Constance.dart';

abstract class BaseAsmaAllahLocalDataSource {
  Future<List<AsmaAllahModel>> getAsmaAllah();
  Future<List<QuranDuaModel>> getQuranDua();
  Future<List<TasbihModel>> getTasbih();
  Future<TasbihModel> incrementTasbihCounter({required int id});
}


class AsmaAllahLocalDataSource implements BaseAsmaAllahLocalDataSource {
  final UniversalDatabaseHelper _databaseHelper;

  AsmaAllahLocalDataSource(this._databaseHelper);

  @override
  Future<List<AsmaAllahModel>> getAsmaAllah() async {
    try {
      final data = await _databaseHelper.getAll(ApiConstance.tableAsmaAllah);
      print("=====================getAsmaAllah===================================");
      print("getAsmaAllah = $data");
      return data.map((json) => AsmaAllahModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching AsmaAllah: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<List<QuranDuaModel>> getQuranDua() async {
    try {
      final data = await _databaseHelper.getAll(ApiConstance.tableQuranDua);
      print("=============================getQuranDua================");
      print(data);
      return data.map((json) => QuranDuaModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching QuranDua: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<List<TasbihModel>> getTasbih() async {
    try {
      final data = await _databaseHelper.getAll(ApiConstance.tableTasbih);
      print("=============================getTasbih================");
      print(data);
      return data.map((json) => TasbihModel.fromJson(json)).toList();
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error fetching Tasbih: ${e.toString()}',
          success: false,
        ),
      );
    }
  }

  @override
  Future<TasbihModel> incrementTasbihCounter({required int id}) async {
    try {
      // استرجاع البيانات الحالية
      final result = await _databaseHelper.rawQuery(
        'SELECT * FROM ${ApiConstance.tableTasbih} WHERE id = ?',
        [id],
      );

      if (result.isEmpty) {
        throw Exception('Tasbih not found');
      }

      int currentCounter = result.first['counter'] as int? ?? 0;

      // زيادة العداد
      int updatedCounter = currentCounter + 1;
      await _databaseHelper.update(
        ApiConstance.tableTasbih,
        {'counter': updatedCounter},
        'id = ?',
        [id],
      );

      // استرجاع البيانات الجديدة بعد التحديث
      final updatedResult = await _databaseHelper.rawQuery(
        'SELECT * FROM ${ApiConstance.tableTasbih} WHERE id = ?',
        [id],
      );

      if (updatedResult.isEmpty) {
        throw Exception('Failed to retrieve updated Tasbih');
      }

      // تحويل البيانات إلى TasbihModel
      return TasbihModel.fromJson(updatedResult.first);
    } catch (e) {
      throw ServerException(
        errorMessageModel: ErrorMessageModel(
          statusCode: 500,
          statusMessage: 'Error incrementing Tasbih counter: ${e.toString()}',
          success: false,
        ),
      );
    }
  }
}