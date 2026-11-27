import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Exception.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Islamic_Calendar/data/data_sources/Islamic_Calendar_DataSource.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/HijriDate.dart';
import 'package:islamic/Islamic_Calendar/domain/repositories/Base_Islamic_Calendar_Repositories.dart';

class IslamicCalendarRepositories extends BaseIslamicCalendarRepositories {
  final BaseIslamicCalendarDatasource baseIslamicCalendarDatasource;

  IslamicCalendarRepositories({required this.baseIslamicCalendarDatasource});

  @override
  Future<Either<Failure, List<HijriDate>>> getConvertGregoriandatetoHijridate({
    required String date,
  }) async {
    try {
      final result = await baseIslamicCalendarDatasource.getConvertGregoriandatetoHijridate(date: date);
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<HijriDate>>> getConvertHijridatetoGregoriandate({
    required String date,
  }) async {
    try {
      final result = await baseIslamicCalendarDatasource.getConvertHijridatetoGregoriandate(date: date);
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<HijriDate>>> getCurrentIslamicyear() async {
    try {
      final result = await baseIslamicCalendarDatasource.getCurrentIslamicyear();
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<HijriDate>>> getHijriholidaysbyyear({
    required String year,
  }) async {
    try {
      final result = await baseIslamicCalendarDatasource.getHijriholidaysbyyear(year: year);
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<HijriDate>>> getHolidayforaspecificHijriday() async {
    try {
      final result = await baseIslamicCalendarDatasource.getHolidayforaspecificHijriday();
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<HijriDate>>> getListofspecialdays() async {
    try {
      final result = await baseIslamicCalendarDatasource.getListofspecialdays();
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<HijriDate>>> getNextHijriholiday() async {
    try {
      final result = await baseIslamicCalendarDatasource.getNextHijriholiday();
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<HijriDate>>> getgregorianCalendar({
    required String year,
    required String method,
  }) async {
    try {
      final result = await baseIslamicCalendarDatasource.getgregorianCalendar(
        year: year,
        method: method,
      );
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<HijriDate>>> gethijriCalendar({
    required String year,
    required String method,
  }) async {
    try {
      final result = await baseIslamicCalendarDatasource.gethijriCalendar(
        year: year,
        method: method,
      );
      return Right(result);
    } on ServerException catch (failure) {
      return Left(ServerFailure(message: failure.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }
}
