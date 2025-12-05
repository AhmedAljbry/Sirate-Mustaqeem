import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/HijriDate.dart';
import 'package:islamic/Islamic_Calendar/domain/repositories/Base_Islamic_Calendar_Repositories.dart';
import 'package:islamic/Islamic_Calendar/domain/use_cases/Get_Hijri_Calendar_Usecase.dart';


class GetGregorianCalendarUsecase extends BaseUseCase<List<HijriDate>,DateParameters>
{
  final BaseIslamicCalendarRepositories baseIslamicCalendarRepositories;

  GetGregorianCalendarUsecase({required this.baseIslamicCalendarRepositories});

  @override
  Future<Either<Failure, List<HijriDate>>> call(DateParameters parameters)async {
    return await baseIslamicCalendarRepositories.getgregorianCalendar(method: parameters.method, year: parameters.year);
  }


}
