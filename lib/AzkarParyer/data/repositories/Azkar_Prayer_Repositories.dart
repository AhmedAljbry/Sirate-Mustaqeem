import 'package:dartz/dartz.dart';
import 'package:islamic/AzkarParyer/data/data_sources/Azker_Paryer_Local_Data_Sources.dart';
import 'package:islamic/AzkarParyer/data/models/AzkarPrayerCategoryModel.dart';
import 'package:islamic/AzkarParyer/data/models/AzkarPrayerItemModel.dart';
import 'package:islamic/AzkarParyer/domain/entities/AzkarParyerCategory.dart';
import 'package:islamic/AzkarParyer/domain/entities/AzkarParyerItem.dart';
import 'package:islamic/AzkarParyer/domain/repositories/Base_Azkar_Prayer_Repositories.dart';
import 'package:islamic/Core/Error/Exception.dart';

import 'package:islamic/Core/Error/Failure.dart';

class AzkarPrayerRepositories extends BaseAzkarPrayerRepositories {
  final BaseAzkarPrayerLocalDataSources localDataSource;

  AzkarPrayerRepositories({required this.localDataSource});

  @override
  Future<Either<Failure, List<AzkarPrayerCategory>>> getAzkarPrayerCategory() async {
    try {
      final List<AzkarPrayerCategoryModel> data = await localDataSource.getAzkarPrayerCategory();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<AzkarPrayerItem>>> getAzkarPrayerItem() async {
    try {
      final List<AzkarPrayerItemModel> data = await localDataSource.getAzkarPrayerItem();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<AzkarPrayerCategory>>> searchAzkarPrayerCategory({required String search}) async {
    try {
      final List<AzkarPrayerCategoryModel> data = await localDataSource.searchAzkarPrayerCategory(search: search);
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<AzkarPrayerItem>>> searchAzkarPrayerItem({required String search}) async {
    try {
      final List<AzkarPrayerItemModel> data = await localDataSource.searchAzkarPrayerItem(search: search);
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

}
