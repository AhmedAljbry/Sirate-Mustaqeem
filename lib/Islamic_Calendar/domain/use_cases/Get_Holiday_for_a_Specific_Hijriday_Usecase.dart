import 'package:dartz/dartz.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/HijriDate.dart';
import 'package:islamic/Islamic_Calendar/domain/repositories/Base_Islamic_Calendar_Repositories.dart';

class GetHolidayForASpecificHijridayUsecase extends BaseUseCase<List<HijriDate>,NoParameters>
{
  final BaseIslamicCalendarRepositories baseIslamicCalendarRepositories;

  GetHolidayForASpecificHijridayUsecase({required this.baseIslamicCalendarRepositories});

  @override
  Future<Either<Failure, List<HijriDate>>> call(NoParameters parameters)async {
    return await baseIslamicCalendarRepositories.getHolidayforaspecificHijriday();
  }


}