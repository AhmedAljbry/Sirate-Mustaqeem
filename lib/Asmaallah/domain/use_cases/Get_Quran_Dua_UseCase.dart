

import 'package:dartz/dartz.dart';

import 'package:islamic/Asmaallah/domain/entities/QuranDua.dart';
import 'package:islamic/Asmaallah/domain/repositories/Base_Asmallah_Repositories.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

class GetQuranDuaUsecase extends BaseUseCase<List<QuranDua>, NoParameters> {
  final BaseAsmallahRepositories baseAsmallahRepositories;

  GetQuranDuaUsecase({required this.baseAsmallahRepositories});

  @override
  Future<Either<Failure, List<QuranDua>>> call(NoParameters parameters) async {
    return await baseAsmallahRepositories.getQuranDua();
  }
}
