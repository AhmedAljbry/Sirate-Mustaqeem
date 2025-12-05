import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Read.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class GetReadUsecase extends BaseUseCase<List<Read>,NoParameters>
{
  final BaseQuranRepositories baseQuranRepositories;

  GetReadUsecase({required this.baseQuranRepositories});

  @override
  Future<Either<Failure, List<Read>>> call(NoParameters parameters)async {
    return await baseQuranRepositories.getRead();
  }

}