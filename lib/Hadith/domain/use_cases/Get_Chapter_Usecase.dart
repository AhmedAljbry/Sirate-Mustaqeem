import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/Hadith/domain/entities/Books.dart';
import 'package:islamic/Hadith/domain/entities/Chapter.dart';
import 'package:islamic/Hadith/domain/repositories/Base_Hadith_Repositories.dart';

class GetChapterUsecase extends BaseUseCase<List<Chapter>,ChapterParameters>
{
  final BaseHadithRepositories baseHadithRepositories;

  GetChapterUsecase({required this.baseHadithRepositories});

  @override
  Future<Either<Failure, List<Chapter>>> call(ChapterParameters parameters)async {
    return await baseHadithRepositories.getChapter(namebooks: parameters.namebooks);
  }


}
class ChapterParameters
{
 final String namebooks;


  ChapterParameters({required this.namebooks});}