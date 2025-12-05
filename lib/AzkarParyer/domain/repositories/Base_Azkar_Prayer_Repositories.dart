import 'package:dartz/dartz.dart';
import 'package:islamic/AzkarParyer/domain/entities/AzkarParyerCategory.dart';
import 'package:islamic/AzkarParyer/domain/entities/AzkarParyerItem.dart';

import 'package:islamic/Core/Error/Failure.dart';

abstract class BaseAzkarPrayerRepositories {
  Future<Either<Failure, List<AzkarPrayerCategory>>> getAzkarPrayerCategory();
  Future<Either<Failure, List<AzkarPrayerCategory>>> searchAzkarPrayerCategory({required String search});
  Future<Either<Failure, List<AzkarPrayerItem>>> getAzkarPrayerItem();
  Future<Either<Failure, List<AzkarPrayerItem>>> searchAzkarPrayerItem({required String search});
}
