import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/Hadith/domain/entities/Books.dart';
import 'package:islamic/Hadith/domain/repositories/Base_Hadith_Repositories.dart';

class GetBooksUsecase extends BaseUseCase<List<Book>,NoParameters>
{
  final BaseHadithRepositories baseHadithRepositories;

  GetBooksUsecase({required this.baseHadithRepositories});

  @override
  Future<Either<Failure, List<Book>>> call(NoParameters parameters)async {
    return await baseHadithRepositories.getBooks();
  }


}