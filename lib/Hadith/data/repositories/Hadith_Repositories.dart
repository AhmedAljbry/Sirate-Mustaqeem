import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/Error/Exception.dart';
import 'package:islamic/Hadith/data/data_sources/Hadith_Datasource.dart';
import 'package:islamic/Hadith/data/models/BookModel.dart';
import 'package:islamic/Hadith/data/models/ChapterModel.dart';
import 'package:islamic/Hadith/data/models/HadithPageModel.dart';
import 'package:islamic/Hadith/domain/entities/Books.dart';
import 'package:islamic/Hadith/domain/entities/Chapter.dart';
import 'package:islamic/Hadith/domain/entities/HadithPage.dart';
import 'package:islamic/Hadith/domain/repositories/Base_Hadith_Repositories.dart';

class HadithRepositories extends BaseHadithRepositories {
  final BaseHadithDatasource baseHadithDatasource;

  HadithRepositories({required this.baseHadithDatasource});

  @override
  Future<Either<Failure, List<Book>>> getBooks() async {
    try {
      final List<BookModel> data = await baseHadithDatasource.getBooks();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Chapter>>> getChapter({required String namebooks}) async {
    try {
      final List<ChapterModel> data = await baseHadithDatasource.getChapter(namebooks: namebooks);
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<HadithPage>>> getHadithPage() async {
    try {
      final List<HadithPageModel> data = await baseHadithDatasource.getHadithPage();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }
}
