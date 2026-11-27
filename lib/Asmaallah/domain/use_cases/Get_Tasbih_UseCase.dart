

import 'package:dartz/dartz.dart';

import 'package:islamic/Asmaallah/domain/entities/Tasbih.dart';
import 'package:islamic/Asmaallah/domain/repositories/Base_Asmallah_Repositories.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';


class GetTasbihUsecase extends BaseUseCase<List<Tasbih>, NoParameters> {
  final BaseAsmallahRepositories baseAsmallahRepositories;

  GetTasbihUsecase({required this.baseAsmallahRepositories});

  @override
  Future<Either<Failure, List<Tasbih>>> call(NoParameters parameters) async {
    return await baseAsmallahRepositories.getTasbih();
  }
}
