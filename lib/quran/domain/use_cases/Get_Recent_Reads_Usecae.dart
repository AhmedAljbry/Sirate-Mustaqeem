import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Recent_Reads.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class GetRecentReadsUsecase extends BaseUseCase<List<RecentReads>,NoParameters>
{
  final BaseQuranRepositories baseQuranRepositories;

  GetRecentReadsUsecase({required this.baseQuranRepositories});

  @override
  Future<Either<Failure, List<RecentReads>>> call(NoParameters parameters)async {
    return await baseQuranRepositories.getRecentReads();
  }

}