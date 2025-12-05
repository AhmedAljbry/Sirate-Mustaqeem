import 'package:dartz/dartz.dart';
import 'package:islamic/Azkar/data/data_sources/Azker_Data_Sources.dart';
import 'package:islamic/Azkar/data/models/AzkarCategoryModel.dart';
import 'package:islamic/Azkar/data/models/AzkarModel.dart';
import 'package:islamic/Azkar/data/models/FavoriteCategoryModel.dart';
import 'package:islamic/Azkar/data/models/FavoriteParyerModel.dart';
import 'package:islamic/Azkar/data/models/FavoriteTasbhiModel.dart';
import 'package:islamic/Azkar/data/models/PrayerModel.dart';
import 'package:islamic/Azkar/data/models/SectionsModel.dart';
import 'package:islamic/Azkar/domain/entities/AzkarCategory.dart';
import 'package:islamic/Azkar/domain/entities/AzkarItem.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Category.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Prayer.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Tasbhi.dart';
import 'package:islamic/Azkar/domain/entities/Prayer.dart';
import 'package:islamic/Azkar/domain/entities/Sections.dart';
import 'package:islamic/Azkar/domain/repositories/Base_Azker_Repositories.dart';
import 'package:islamic/Core/Error/Exception.dart';
import 'package:islamic/Core/Error/Failure.dart';

class AzkerRepositories extends BaseAzkerRepositories {
  final BaseAzkerDataSources baseAzkarLocalDataSource;

  AzkerRepositories({required this.baseAzkarLocalDataSource});

  @override
  Future<Either<Failure, List<Azkar>>> getAzkar() async {
    try {
      final List<AzkarModel> data = await baseAzkarLocalDataSource.getAzkar();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<AzkarCategory>>> getAzkarcategory() async {
    try {
      final List<AzkarCategoryModel> data = await baseAzkarLocalDataSource.getAzkarCategory();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<FavoriteTasbhi>>> getFavoriteAzker() async {
    try {
      final List<FavoriteTasbhiModel> data = await baseAzkarLocalDataSource.getFavoriteAzkar();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<FavoriteCategory>>> getFavoriteCategory() async {
    try {
      final List<FavoriteCategoryModel> data = await baseAzkarLocalDataSource.getFavoriteCategory();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<FavoritePrayer>>> getFavoritePrayer() async {
    try {
      final List<FavoritePrayerModel> data = await baseAzkarLocalDataSource.getFavoritePrayer();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<Prayer>>> getParyer() async {
    try {
      final List<PrayerModel> data = await baseAzkarLocalDataSource.getPrayer();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, List<Sections>>> getSections() async {
    try {
      final List<SectionsModel> data = await baseAzkarLocalDataSource.getSections();
      return Right(data.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, FavoriteTasbhi>> setFavoriteAzkar({required int idCategory, required int idItem}) async {
    try {
      final FavoriteTasbhiModel data = await baseAzkarLocalDataSource.setFavoriteAzkar(idCategory: idCategory, idItem: idItem);
      return Right(data.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, FavoriteCategory>> setFavoriteCategory({required int idCategory, required int idItem}) async {
    try {
      final FavoriteCategoryModel data = await baseAzkarLocalDataSource.setFavoriteCategory(idCategory: idCategory, idItem: idItem);
      return Right(data.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }

  @override
  Future<Either<Failure, FavoritePrayer>> setFavoritePrayer({required int idCategory, required int idItem}) async {
    try {
      final FavoritePrayerModel data = await baseAzkarLocalDataSource.setFavoritePrayer(idCategory: idCategory, idItem: idItem);
      return Right(data.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.errorMessageModel.statusMessage));
    } catch (e) {
      return Left(ServerFailure(message: "Unexpected error: ${e.toString()}"));
    }
  }
}
