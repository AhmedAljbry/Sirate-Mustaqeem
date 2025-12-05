import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/Error/Exception.dart';
import 'package:islamic/Prayer/data/data_sources/Prayer_Time_Datasource.dart';
import 'package:islamic/Prayer/domain/entities/PrayerTimes.dart';
import 'package:islamic/Prayer/domain/entities/Qibla.dart';
import 'package:islamic/Prayer/domain/repositories/Base_Prayer_Time_Repositories.dart';
import 'package:islamic/Prayer/data/models/PrayerTimesModel.dart';
import 'package:islamic/Prayer/data/models/QiblaModel.dart';

class PrayerRepositories extends BasePrayerTimeRepositories {
  final BasePrayerTimeDatasource basePrayerTimeDatasource;

  PrayerRepositories({required this.basePrayerTimeDatasource});

  @override
  Future<Either<Failure, List<Prayertimes>>> getPrayer({
    required String year,
    required String city,
    required String country,
    required int method,
  }) async {
    try {
      final List<PrayertTimesModel> data =
      await basePrayerTimeDatasource.getPrayer(

        city: city,
        country: country,
        method: method,
        date:year,
      );

      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Qibla>>> getQibla({
    required double latitude,
    required double longitude,
    required double direction,
  }) async {
    try {
      final List<QiblaModel> data =
      await basePrayerTimeDatasource.getQibla(
        latitude: latitude,
        longitude: longitude,
      );

      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
    }
  }
}
