import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Exception.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/quran/data/local/data_sources/Quran_remote_data_source.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Read.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Recent_Reads.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Soar.dart';
import 'package:islamic/quran/domain/entities/Live/TV.dart';
import 'package:islamic/quran/domain/entities/Live/radios.dart';
import 'package:islamic/quran/domain/entities/Riwaya.dart';
import 'package:islamic/quran/domain/entities/Tadabor/Tadabor.dart';
import 'package:islamic/quran/domain/entities/Tafsir/tafsir.dart';
import 'package:islamic/quran/domain/entities/suwar/Suwar.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class QuranRepository extends BaseQuranRepositories {
  final BaseQuranRemoteDataSource baseQuranRemoteDataSource;

  QuranRepository({required this.baseQuranRemoteDataSource});

  @override
  Future<Either<Failure, List<Ayah>>> getAyah({
    required int surahId,
    required int readerId,
  }) async {
    try {
      final result = await baseQuranRemoteDataSource.getAyah(
        surahId: surahId,
        readerId: readerId,
      );
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<Radios>>> getRadios() async {
    try {
      final result = await baseQuranRemoteDataSource.getRadios();
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Read>>> getRead() async {
    try {
      final result = await baseQuranRemoteDataSource.getRead();
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<RecentReads>>> getRecentReads() async {
    try {
      final result = await baseQuranRemoteDataSource.getRecentReads();
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Riwaya>>> getRiwaya() async {
    try {
      final result = await baseQuranRemoteDataSource.getRiwaya();
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Soar>>> getSoar({required int readerId}) async {
    try {
      final result = await baseQuranRemoteDataSource.getSoar(readerId: readerId);
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Suwar>>> getSurah() async {
    try {
      final result = await baseQuranRemoteDataSource.getSurah();
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Tadabor>>> getTadabor({required int suraId}) async {
    try {
      final result = await baseQuranRemoteDataSource.getTadabor(suraId: suraId);
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TafsirItem>>> getTafsirItem({
    required int suraId,
    required int tafsirId,
  }) async {
    try {
      final result = await baseQuranRemoteDataSource.getTafsirItem(
        suraId: suraId,
        tafsirId: tafsirId,
      );
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Tv>>> getTv() async {
    try {
      final result = await baseQuranRemoteDataSource.getTv();
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
