import 'package:islamic/Core/Public_Dio_Api/Dio.dart';
import 'package:islamic/Core/utils/Api_Constance.dart';
import 'package:islamic/quran/data/models/Quran_Model/AyahModel/AyahModel.dart';
import 'package:islamic/quran/data/models/Quran_Model/AyahModel/ReadModel.dart';
import 'package:islamic/quran/data/models/Quran_Model/AyahModel/RecentReadsModel.dart';
import 'package:islamic/quran/data/models/Quran_Model/AyahModel/SoarModel.dart';
import 'package:islamic/quran/data/models/Quran_Model/LiveModle/RadiosModel.dart';
import 'package:islamic/quran/data/models/Quran_Model/LiveModle/TvModel.dart';
import 'package:islamic/quran/data/models/Quran_Model/RiwayaModel/RiwayaModel.dart';
import 'package:islamic/quran/data/models/Quran_Model/SurahModel/SurahModel.dart';
import 'package:islamic/quran/data/models/Quran_Model/TadaborModel/TadaborModel.dart';
import 'package:islamic/quran/data/models/Quran_Model/TafsirItemModel/TafsirItemModel.dart';

abstract class BaseQuranRemoteDataSource {
  Future<List<AyahModel>> getAyah({required int surahId, required int readerId});
  Future<List<ReadModel>> getRead();
  Future<List<RecentReadsModel>> getRecentReads();
  Future<List<SoarModel>> getSoar({required int readerId});
  Future<List<RadiosModel>> getRadios();
  Future<List<TvModel>> getTv();
  Future<List<SuwarModel>> getSurah();
  Future<List<TadaborModel>> getTadabor({required int suraId});
  Future<List<TafsirItemModel>> getTafsirItem({required int suraId, required int tafsirId});
  Future<List<RiwayaModel>> getRiwaya();
}

class QuranRemoteDataSource extends BaseQuranRemoteDataSource {
  final DioHelper _dioHelper;

  QuranRemoteDataSource()
      : _dioHelper = DioHelper(baseUrl: ApiConstance.baseUrlQuran);

  @override
  Future<List<AyahModel>> getAyah({
    required int surahId,
    required int readerId,
  }) async {
    final response = await _dioHelper.get(
      ApiConstance.ayatTiming,
      queryParameters: {
        'surah': surahId,
        'read': readerId,
      },
    );
    return List<AyahModel>.from(
      (response.data[ApiConstance.ayatTiming] as List).map((e) => AyahModel.fromJson(e)),
    );
  }

  @override
  Future<List<ReadModel>> getRead() async {
    final response = await _dioHelper.get(ApiConstance.ayatTimingReads);
    return List<ReadModel>.from(
      (response.data['reads'] as List).map((e) => ReadModel.fromJson(e)),
    );
  }

  @override
  Future<List<RecentReadsModel>> getRecentReads() async {
    final response = await _dioHelper.get(ApiConstance.reciters, queryParameters: {
      'language': 'ar',
    });
    return List<RecentReadsModel>.from(
      (response.data[ApiConstance.reciters] as List).map((e) => RecentReadsModel.fromJson(e)),
    );
  }

  @override
  Future<List<SoarModel>> getSoar({required int readerId}) async {
    final response = await _dioHelper.get(ApiConstance.soar, queryParameters: {
      'read': readerId,
    });
    return List<SoarModel>.from(
      (response.data[ApiConstance.soar] as List).map((e) => SoarModel.fromJson(e)),
    );
  }

  @override
  Future<List<RadiosModel>> getRadios() async {
    final response = await _dioHelper.get(ApiConstance.radios, queryParameters: {
      'language': 'ar',
    });
    return List<RadiosModel>.from(
      (response.data[ApiConstance.radios] as List).map((e) => RadiosModel.fromJson(e)),
    );
  }

  @override
  Future<List<TvModel>> getTv() async {
    final response = await _dioHelper.get(ApiConstance.liveTv, queryParameters: {
      'language': 'ar',
    });
    return List<TvModel>.from(
      (response.data[ApiConstance.liveTv] as List).map((e) => TvModel.fromJson(e)),
    );
  }

  @override
  Future<List<SuwarModel>> getSurah() async {
    final response = await _dioHelper.get(ApiConstance.suwar, queryParameters: {
      'language': 'ar',
    });
    return List<SuwarModel>.from(
      (response.data[ApiConstance.suwar] as List).map((e) => SuwarModel.fromJson(e)),
    );
  }

  @override
  Future<List<TadaborModel>> getTadabor({required int suraId}) async {
    final response = await _dioHelper.get(ApiConstance.tadabor, queryParameters: {
      'sura': suraId,
      'language': 'ar',
    });
    return List<TadaborModel>.from(
      (response.data[ApiConstance.tadabor] as List).map((e) => TadaborModel.fromJson(e)),
    );
  }

  @override
  Future<List<TafsirItemModel>> getTafsirItem({
    required int suraId,
    required int tafsirId,
  }) async {
    final response = await _dioHelper.get(ApiConstance.tafsir, queryParameters: {
      'tafsir': tafsirId,
      'sura': suraId,
      'language': 'ar',
    });
    return List<TafsirItemModel>.from(
      (response.data[ApiConstance.tafsir] as List).map((e) => TafsirItemModel.fromJson(e)),
    );
  }

  @override
  Future<List<RiwayaModel>> getRiwaya() async {
    final response = await _dioHelper.get(ApiConstance.riwayat, queryParameters: {
      'language': 'ar',
    });
    return List<RiwayaModel>.from(
      (response.data[ApiConstance.riwayat] as List).map((e) => RiwayaModel.fromJson(e)),
    );
  }
}
