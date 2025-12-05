import 'package:dartz/dartz.dart';
import 'package:islamic/AzkarParyer/domain/entities/AzkarParyerItem.dart';
import 'package:islamic/AzkarParyer/domain/repositories/Base_Azkar_Prayer_Repositories.dart';

import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

class GetAzkarPrayerItemUseCase extends BaseUseCase<List<AzkarPrayerItem>, NoParameters> {
  final BaseAzkarPrayerRepositories baseAzkarPrayerRepositories;

  GetAzkarPrayerItemUseCase({required this.baseAzkarPrayerRepositories});

  @override
  Future<Either<Failure, List<AzkarPrayerItem>>> call(NoParameters parameters) async {
    return await baseAzkarPrayerRepositories.getAzkarPrayerItem();
  }
}
