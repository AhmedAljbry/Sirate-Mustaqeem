import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/entities/Live/TV.dart';
import 'package:islamic/quran/domain/entities/Riwaya.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class RiwayaUsecase extends BaseUseCase<List<Riwaya>,NoParameters>
{
  final BaseQuranRepositories baseQuranRepositories;

  RiwayaUsecase({required this.baseQuranRepositories});

  @override
  Future<Either<Failure, List<Riwaya>>> call(NoParameters parameters)async {
    return await baseQuranRepositories.getRiwaya();
  }

}