import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/Islamic_Calendar/domain/repositories/Base_Islamic_Calendar_Repositories.dart';
import 'package:islamic/Prayer/domain/entities/PrayerTimes.dart';
import 'package:islamic/Prayer/domain/repositories/Base_Prayer_Time_Repositories.dart';


class GetPrayerUsecase extends BaseUseCase<List<Prayertimes>,PrayerParameters>
{
  final BasePrayerTimeRepositories basePrayerTimeRepositories;

  GetPrayerUsecase({required this.basePrayerTimeRepositories});

  @override
  Future<Either<Failure, List<Prayertimes>>> call(PrayerParameters parameters)async {
    return await basePrayerTimeRepositories.getPrayer(
        year: parameters.year,
        city: parameters.city,
        country:parameters.
        country, method: parameters.method
    );
  }


}

class PrayerParameters extends Equatable
{
  final int method;
  final String year;
  final String city;
  final String country;

  PrayerParameters(this.city, this.country, {required this.method, required this.year});

  @override
  // TODO: implement props
  List<Object?> get props =>
      [
        this.method,
        this.year,
        this.city,
        this.country
      ];}
