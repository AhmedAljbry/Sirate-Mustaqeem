import 'package:islamic/Core/Public_Dio_Api/Dio.dart';
import 'package:islamic/Core/utils/Api_Constance.dart';
import 'package:islamic/Islamic_Calendar/data/models/HijriDateModel.dart';

abstract class BaseIslamicCalendarDatasource {
  Future<List<HijriDateModel>> gethijriCalendar({required String year, required String method});
  Future<List<HijriDateModel>> getgregorianCalendar({required String year, required String method});
  Future<List<HijriDateModel>> getConvertGregoriandatetoHijridate({required String date});
  Future<List<HijriDateModel>> getConvertHijridatetoGregoriandate({required String date});
  Future<List<HijriDateModel>> getHijriholidaysbyyear({required String year});
  Future<List<HijriDateModel>> getNextHijriholiday();
  Future<List<HijriDateModel>> getCurrentIslamicyear();
  Future<List<HijriDateModel>> getHolidayforaspecificHijriday();
  Future<List<HijriDateModel>> getListofspecialdays();
}

class IslamicCalendarDatasource extends BaseIslamicCalendarDatasource {
  final DioHelper _dioHelper;

  IslamicCalendarDatasource() : _dioHelper = DioHelper(baseUrl: ApiConstance.baseUrlAladhan);

  List<HijriDateModel> _parseList(List<dynamic> data) {
    return data.map((e) => HijriDateModel.fromJson(e)).toList();
  }

  @override
  Future<List<HijriDateModel>> gethijriCalendar({required String year, required String method}) async {
    final response = await _dioHelper.get(ApiConstance.gToHCalendar, queryParameters: {
      'year': year,
      'method': method,
    });
    print("gethijriCalendar=${response.data}");
    return _parseList(response.data['data']);
  }

  @override
  Future<List<HijriDateModel>> getgregorianCalendar({required String year, required String method}) async {
    final response = await _dioHelper.get(ApiConstance.gregorianCalendar, queryParameters: {
      'year': year,
      'method': method,
    });
    print("getgregorianCalendar=${response.data}");
    return _parseList(response.data['data']);
  }

  @override
  Future<List<HijriDateModel>> getConvertGregoriandatetoHijridate({required String date}) async {
    final response = await _dioHelper.get(ApiConstance.gToH, queryParameters: {'date': date});
    print("getConvertGregoriandatetoHijridate=${response.data}");
    return [HijriDateModel.fromJson(response.data['data'])];
  }

  @override
  Future<List<HijriDateModel>> getConvertHijridatetoGregoriandate({required String date}) async {
    final response = await _dioHelper.get(ApiConstance.hToG, queryParameters: {'date': date});
    print("getConvertHijridatetoGregoriandate=${response.data}");
    return [HijriDateModel.fromJson(response.data['data'])];
  }

  @override
  Future<List<HijriDateModel>> getHijriholidaysbyyear({required String year}) async {
    final response = await _dioHelper.get(ApiConstance.holidays, queryParameters: {'year': year});
    print("getHijriholidaysbyyear=${response.data}");
    return _parseList(response.data['data']);
  }

  @override
  Future<List<HijriDateModel>> getNextHijriholiday() async {
    final response = await _dioHelper.get(ApiConstance.nextHoliday);
    print("getNextHijriholiday=${response.data}");
    return [HijriDateModel.fromJson(response.data['data'])];
  }

  @override
  Future<List<HijriDateModel>> getCurrentIslamicyear() async {
    final response = await _dioHelper.get(ApiConstance.currentIslamicYear);
    print("getCurrentIslamicyear=${response.data}");
    return [HijriDateModel.fromJson(response.data['data'])];
  }

  @override
  Future<List<HijriDateModel>> getHolidayforaspecificHijriday() async {
    final response = await _dioHelper.get(ApiConstance.holidayByHijriDay);
    print("getHolidayforaspecificHijriday=${response.data}");
    return _parseList(response.data['data']);
  }

  @override
  Future<List<HijriDateModel>> getListofspecialdays() async {
    final response = await _dioHelper.get(ApiConstance.specialDays);
    print("getListofspecialdays=${response.data}");
    return _parseList(response.data['data']);
  }
}
