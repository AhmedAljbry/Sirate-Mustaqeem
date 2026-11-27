import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Prayer/domain/entities/PrayerTimes.dart';
import 'package:islamic/Prayer/domain/entities/Qibla.dart';

abstract class BasePrayerTimeRepositories
{
  Future<Either<Failure,List<Prayertimes>>> getPrayer({
    required String year,
    required String city,
    required String country,
    required int method,
  });

  Future<Either<Failure,List<Qibla>>> getQibla({
    required double latitude,
    required double longitude,
    required double direction,
  });

}