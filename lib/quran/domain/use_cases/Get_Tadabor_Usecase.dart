import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/entities/Tadabor/Tadabor.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class GetTadaborUsecase extends BaseUseCase<List<Tadabor>,TadaborParameters>
{
  final BaseQuranRepositories baseQuranRepositories;

  GetTadaborUsecase({required this.baseQuranRepositories});

  @override
  Future<Either<Failure, List<Tadabor>>> call(TadaborParameters parameters)async {
    return await baseQuranRepositories.getTadabor(suraId:parameters.suraId );
  }
}
class TadaborParameters  extends Equatable
{
  final int suraId;


  TadaborParameters({required this.suraId});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        this.suraId
      ];}