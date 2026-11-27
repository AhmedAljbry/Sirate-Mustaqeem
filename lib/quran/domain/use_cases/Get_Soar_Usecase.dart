import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Soar.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class GetSoarUsecase extends BaseUseCase<List<Soar>,SoarParameters>
{
  final BaseQuranRepositories baseQuranRepositories;

  GetSoarUsecase({required this.baseQuranRepositories});

  @override
  Future<Either<Failure, List<Soar>>> call(SoarParameters parameters)async {
    return await baseQuranRepositories.getSoar(readerId: parameters.readerId);
  }

}
class SoarParameters  extends Equatable
{
 final int readerId;


  SoarParameters({required this.readerId});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        this.readerId
      ];}