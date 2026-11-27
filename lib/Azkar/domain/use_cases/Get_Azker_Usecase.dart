

import 'package:dartz/dartz.dart';
import 'package:islamic/Azkar/domain/entities/AzkarItem.dart';
import 'package:islamic/Azkar/domain/repositories/Base_Azker_Repositories.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

class GetAzkarUsecase extends BaseUseCase<List<Azkar>, NoParameters> {
  final BaseAzkerRepositories baseAzkerRepositories;

  GetAzkarUsecase({required this.baseAzkerRepositories});

  @override
  Future<Either<Failure, List<Azkar>>> call(NoParameters parameters) async {
    return await baseAzkerRepositories.getAzkar();
  }
}
