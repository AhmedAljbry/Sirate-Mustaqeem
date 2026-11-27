import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/entities/Live/radios.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class GetRadiosUsecase extends BaseUseCase<List<Radios>,NoParameters>
{
  final BaseQuranRepositories baseQuranRepositories;

  GetRadiosUsecase({required this.baseQuranRepositories});

  @override
  Future<Either<Failure, List<Radios>>> call(NoParameters parameters)async {
    return await baseQuranRepositories.getRadios();
  }

}