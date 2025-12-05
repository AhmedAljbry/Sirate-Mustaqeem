import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/HijriDate.dart';
import 'package:islamic/Islamic_Calendar/domain/repositories/Base_Islamic_Calendar_Repositories.dart';
import 'package:islamic/quran/domain/entities/Ayahs/Ayah.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';

class Gethijricalendar extends BaseUseCase<List<HijriDate>,DateParameters>
{
  final BaseIslamicCalendarRepositories baseIslamicCalendarRepositories;

  Gethijricalendar({required this.baseIslamicCalendarRepositories});

  @override
  Future<Either<Failure, List<HijriDate>>> call(DateParameters parameters)async {
    return await baseIslamicCalendarRepositories.gethijriCalendar(method: parameters.method, year: parameters.year);
  }


}

class DateParameters extends Equatable
{
  final String method;
  final String year;



  DateParameters({required this.method, required this.year});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        this.method,
        this.year
      ];}
