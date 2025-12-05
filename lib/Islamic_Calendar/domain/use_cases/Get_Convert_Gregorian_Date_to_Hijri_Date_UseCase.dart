import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/Islamic_Calendar/domain/entities/HijriDate.dart';
import 'package:islamic/Islamic_Calendar/domain/repositories/Base_Islamic_Calendar_Repositories.dart';


class GetConvertGregorianDateToHijriDateUsecase extends BaseUseCase<List<HijriDate>,YD>
{
  final BaseIslamicCalendarRepositories baseIslamicCalendarRepositories;

  GetConvertGregorianDateToHijriDateUsecase({required this.baseIslamicCalendarRepositories});

  @override
  Future<Either<Failure, List<HijriDate>>> call(YD parameters)async {
    return await baseIslamicCalendarRepositories.getConvertGregoriandatetoHijridate(date:parameters.date );
  }


}
class YD extends Equatable

{
 final String date;

 YD({required this.date});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        date
      ];
}
