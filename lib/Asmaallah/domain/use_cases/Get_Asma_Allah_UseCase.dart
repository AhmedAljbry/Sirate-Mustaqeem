
import 'package:dartz/dartz.dart';

import 'package:islamic/Asmaallah/domain/repositories/Base_Asmallah_Repositories.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

import '../entities/Asmaallah.dart';

class GetAsmaAllahUsecase extends BaseUseCase<List<AsmaAllah>, NoParameters> {
  final BaseAsmallahRepositories baseAsmallahRepositories;

  GetAsmaAllahUsecase({required this.baseAsmallahRepositories});

  @override
  Future<Either<Failure, List<AsmaAllah>>> call(NoParameters parameters) async {
    return await baseAsmallahRepositories.getAsmaAllah();
  }
}
