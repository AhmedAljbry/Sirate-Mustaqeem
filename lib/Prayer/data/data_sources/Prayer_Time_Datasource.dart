import 'package:islamic/Core/Public_Dio_Api/Dio.dart';
import 'package:islamic/Core/utils/Api_Constance.dart';
import 'package:islamic/Prayer/data/models/PrayerTimesModel.dart';
import 'package:islamic/Prayer/data/models/QiblaModel.dart';

abstract class BasePrayerTimeDatasource {
  Future<List<PrayertTimesModel>> getPrayer({required String date,required String city, required String country, required int method});
  Future<List<QiblaModel>> getQibla({required double latitude, required double longitude});
}

class PrayerTimeDatasource extends BasePrayerTimeDatasource {
  final DioHelper _dioHelper;

  PrayerTimeDatasource() : _dioHelper = DioHelper(baseUrl: ApiConstance.baseUrlAladhan);

  List<PrayertTimesModel> _parsePrayerList(List<dynamic> data) {
    return data.map((e) => PrayertTimesModel.fromJson(e)).toList();
  }

  @override
  Future<List<PrayertTimesModel>> getPrayer({
    required String city,
    required String country,
    required int method,
    required String date,

  }) async {
    final response = await _dioHelper.get(ApiConstance.prayerTimeByDate(date), queryParameters: {
      'city': city,
      'country': country,
      'method': method,
    });
    print("getPrayer=${response.data}");
    return [PrayertTimesModel.fromJson(response.data['data'])];
  }

  @override
  Future<List<QiblaModel>> getQibla({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _dioHelper.get(ApiConstance.qiblaDirection(latitude, longitude));
    print("getQibla=${response.data}");
    return [QiblaModel.fromJson(response.data['data'])];
  }
}
