
import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Hadith/domain/entities/Books.dart';
import 'package:islamic/Hadith/domain/entities/Chapter.dart';
import 'package:islamic/Hadith/domain/entities/Hadith.dart';
import 'package:islamic/Hadith/domain/entities/HadithPage.dart';

abstract class BaseHadithRepositories
{
  Future<Either<Failure,List<Book>>> getBooks();

  Future<Either<Failure,List<Chapter>>> getChapter({
    required String namebooks,
  });

  Future<Either<Failure,List<HadithPage>>> getHadithPage();



}