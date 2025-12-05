

import 'package:dartz/dartz.dart';

import 'package:islamic/Asmaallah/domain/entities/Tasbih.dart';
import 'package:islamic/Asmaallah/domain/repositories/Base_Asmallah_Repositories.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
class IncrementTasbihCounterUsecase extends BaseUseCase<Tasbih, IncrementTasbihParams > {
  final BaseAsmallahRepositories baseAsmallahRepositories;

  IncrementTasbihCounterUsecase({required this.baseAsmallahRepositories});

  @override
  Future<Either<Failure, Tasbih>> call(IncrementTasbihParams  parameters) async {
    return await baseAsmallahRepositories.incrementTasbihCounter(id: parameters.id);
  }
}
class IncrementTasbihParams
{
  final  int id;

  IncrementTasbihParams ({required this.id});

}