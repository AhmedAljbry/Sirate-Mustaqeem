import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/HijriDate.dart';
import 'package:islamic/Prayer/domain/entities/PrayerTimes.dart';

abstract class BaseIslamicCalendarRepositories
{
  Future<Either<Failure,List<HijriDate>>> gethijriCalendar({
    required String year,
    required String method,
  });

  Future<Either<Failure,List<HijriDate>>> getgregorianCalendar({
    required String year,
    required String method,
  });

  Future<Either<Failure,List<HijriDate>>> getConvertGregoriandatetoHijridate({
    required String date,
  });


  Future<Either<Failure,List<HijriDate>>> getConvertHijridatetoGregoriandate({
    required String date,
  });
  Future<Either<Failure,List<HijriDate>>> getNextHijriholiday();
  Future<Either<Failure,List<HijriDate>>> getCurrentIslamicyear();
  Future<Either<Failure,List<HijriDate>>> getHolidayforaspecificHijriday();
  Future<Either<Failure,List<HijriDate>>> getListofspecialdays();

  Future<Either<Failure,List<HijriDate>>> getHijriholidaysbyyear({
    required String year,
  });

}