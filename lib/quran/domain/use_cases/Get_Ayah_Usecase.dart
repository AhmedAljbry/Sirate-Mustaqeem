import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class GetAyahUsecase extends BaseUseCase<List<Ayah>,AyahParameters>
{
  final BaseQuranRepositories baseQuranRepositories;

  GetAyahUsecase({required this.baseQuranRepositories});

  @override
  Future<Either<Failure, List<Ayah>>> call(AyahParameters parameters)async {
   return await baseQuranRepositories.getAyah(surahId: 1, readerId: 1);
  }

  
}

class AyahParameters extends Equatable
{
 final int surahId;
 final int readerId;



  AyahParameters({required this.surahId, required this.readerId});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        this.readerId,
        this.surahId
      ];}
