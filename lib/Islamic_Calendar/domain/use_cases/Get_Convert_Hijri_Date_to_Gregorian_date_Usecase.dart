import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/HijriDate.dart';
import 'package:islamic/Islamic_Calendar/domain/repositories/Base_Islamic_Calendar_Repositories.dart';
import 'package:islamic/Islamic_Calendar/domain/use_cases/Get_Convert_Gregorian_Date_to_Hijri_Date_UseCase.dart';


class GetConvertHijriDateToGregorianDateUsecase extends BaseUseCase<List<HijriDate>,YD>
{
  final BaseIslamicCalendarRepositories baseIslamicCalendarRepositories;

  GetConvertHijriDateToGregorianDateUsecase({required this.baseIslamicCalendarRepositories});

  @override
  Future<Either<Failure, List<HijriDate>>> call(YD parameters)async {
    return await baseIslamicCalendarRepositories.getConvertHijridatetoGregoriandate(date:parameters.date );
  }


}

