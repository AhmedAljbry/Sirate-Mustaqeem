import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/entities/Live/TV.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class GetTvUsecase extends BaseUseCase<List<Tv>,NoParameters>
{
  final BaseQuranRepositories baseQuranRepositories;

  GetTvUsecase({required this.baseQuranRepositories});

  @override
  Future<Either<Failure, List<Tv>>> call(NoParameters parameters)async {
    return await baseQuranRepositories.getTv();
  }

}