import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/Hadith/domain/entities/Books.dart';
import 'package:islamic/Hadith/domain/entities/Chapter.dart';
import 'package:islamic/Hadith/domain/entities/HadithPage.dart';
import 'package:islamic/Hadith/domain/repositories/Base_Hadith_Repositories.dart';

class GetHadithPageUsecase extends BaseUseCase<List<HadithPage>,NoParameters>
{
  final BaseHadithRepositories baseHadithRepositories;

  GetHadithPageUsecase({required this.baseHadithRepositories});

  @override
  Future<Either<Failure, List<HadithPage>>> call(NoParameters parameters)async {
    return await baseHadithRepositories.getHadithPage();
  }


}