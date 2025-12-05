import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/entities/suwar/Suwar.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class GetSurahUsecase extends BaseUseCase<List<Suwar>,NoParameters>
{
  final BaseQuranRepositories baseQuranRepositories;

  GetSurahUsecase({required this.baseQuranRepositories});

  @override
  Future<Either<Failure, List<Suwar>>> call(NoParameters parameters)async {
    return await baseQuranRepositories.getSurah();
  }

}