import 'package:dartz/dartz.dart';
import 'package:islamic/Asmaallah/domain/entities/Asmaallah.dart';
import 'package:islamic/Asmaallah/domain/entities/QuranDua.dart';
import 'package:islamic/Asmaallah/domain/entities/Tasbih.dart';
import 'package:islamic/Core/Error/Failure.dart';

abstract class BaseAsmallahRepositories
{

  Future<Either<Failure,List<AsmaAllah>>> getAsmaAllah();
  Future<Either<Failure,List<QuranDua>>>  getQuranDua();
  Future<Either<Failure,List<Tasbih>>> getTasbih();
  Future<Either<Failure,Tasbih>> incrementTasbihCounter({required int id});

}