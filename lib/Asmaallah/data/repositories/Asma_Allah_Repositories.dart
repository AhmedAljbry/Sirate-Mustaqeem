import 'package:dartz/dartz.dart';

import 'package:islamic/Asmaallah/data/data_sources/Asma_Allah_Local_DataSources.dart';
import 'package:islamic/Asmaallah/data/models/AsmaAllahModel/AsmaAllahModel.dart';
import 'package:islamic/Asmaallah/data/models/QuranDuaModel.dart';
import 'package:islamic/Asmaallah/data/models/TasbihModel.dart';
import 'package:islamic/Asmaallah/domain/entities/Asmaallah.dart';
import 'package:islamic/Asmaallah/domain/entities/QuranDua.dart';
import 'package:islamic/Asmaallah/domain/entities/Tasbih.dart';
import 'package:islamic/Asmaallah/domain/repositories/Base_Asmallah_Repositories.dart';
import 'package:islamic/Core/Error/Exception.dart';
import 'package:islamic/Core/Error/Failure.dart';


class AsmaAllahRepositories implements BaseAsmallahRepositories {
  final BaseAsmaAllahLocalDataSource baseAsmaAllahLocalDataSource;

  AsmaAllahRepositories({required this.baseAsmaAllahLocalDataSource});

  @override
  Future<Either<Failure, List<AsmaAllah>>> getAsmaAllah() async {
    try {
      final List<AsmaAllahModel> data = await baseAsmaAllahLocalDataSource.getAsmaAllah();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<QuranDua>>> getQuranDua() async {
    try {
      final List<QuranDuaModel> data = await baseAsmaAllahLocalDataSource.getQuranDua();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<Tasbih>>> getTasbih() async {
    try {
      final List<TasbihModel> data = await baseAsmaAllahLocalDataSource.getTasbih();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, Tasbih>> incrementTasbihCounter({required int id}) async {
    try {
      final TasbihModel updatedModel = await baseAsmaAllahLocalDataSource.incrementTasbihCounter(id: id);
      return Right(updatedModel.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }
}