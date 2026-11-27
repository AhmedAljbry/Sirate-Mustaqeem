import 'package:islamic/Core/Public_Dio_Api/Dio.dart';
import 'package:islamic/Core/utils/Api_Constance.dart';
import 'package:islamic/Hadith/data/models/BookModel.dart';
import 'package:islamic/Hadith/data/models/ChapterModel.dart';
import 'package:islamic/Hadith/data/models/HadithPageModel.dart';
import 'package:islamic/Hadith/domain/entities/HadithPage.dart';

abstract class BaseHadithDatasource {
  Future<List<BookModel>> getBooks();
  Future<List<ChapterModel>> getChapter({required String namebooks});
  Future<List<HadithPageModel>> getHadithPage();
}

class HadithDatasource extends BaseHadithDatasource {
  final DioHelper _dioHelper;

  HadithDatasource() : _dioHelper = DioHelper(baseUrl: ApiConstance.baseUrlHadith);

  @override
  Future<List<BookModel>> getBooks() async {
    final response = await _dioHelper.get(
      ApiConstance.booksEndpoint,
      queryParameters: {'apiKey': ApiConstance.apiKey},
    );
    print("getBooks=${response.data}");
    return (response.data['data'] as List)
        .map((e) => BookModel.fromJson(e))
        .toList();
  }

  @override
  Future<List<ChapterModel>> getChapter({required String namebooks}) async {
    final response = await _dioHelper.get(
      ApiConstance.chapterEndpoint(namebooks),
      queryParameters: {'apiKey': ApiConstance.apiKey},
    );
    print("getChapter=${response.data}");
    return (response.data['data'] as List)
        .map((e) => ChapterModel.fromJson(e))
        .toList();
  }

  @override
  Future<List<HadithPageModel>> getHadithPage() async {
    final response = await _dioHelper.get(
      ApiConstance.hadithPageEndpoint,
      queryParameters: {'apiKey': ApiConstance.apiKey},
    );
    print("getHadithPage=${response.data}");
    return (response.data['data'] as List)
        .map((e) => HadithPageModel.fromJson(e))
        .toList();
  }
}
