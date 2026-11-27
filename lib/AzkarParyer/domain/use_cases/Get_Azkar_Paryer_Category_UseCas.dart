import 'package:dartz/dartz.dart';
import 'package:islamic/AzkarParyer/domain/entities/AzkarParyerCategory.dart';
import 'package:islamic/AzkarParyer/domain/repositories/Base_Azkar_Prayer_Repositories.dart';

import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

class GetAzkarPrayerCategoryUseCase extends BaseUseCase<List<AzkarPrayerCategory>, NoParameters> {
  final BaseAzkarPrayerRepositories baseAzkarPrayerRepositories;

  GetAzkarPrayerCategoryUseCase({required this.baseAzkarPrayerRepositories});

  @override
  Future<Either<Failure, List<AzkarPrayerCategory>>> call(NoParameters parameters) async {
    return await baseAzkarPrayerRepositories.getAzkarPrayerCategory();
  }
}
