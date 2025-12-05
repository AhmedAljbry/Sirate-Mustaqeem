import 'package:dartz/dartz.dart';

import 'package:islamic/Asmaallah/domain/entities/QuranDua.dart';
import 'package:islamic/Asmaallah/domain/entities/Tasbih.dart';
import 'package:islamic/Azkar/domain/entities/AzkarCategory.dart';
import 'package:islamic/Azkar/domain/entities/AzkarItem.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Category.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Prayer.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Tasbhi.dart';
import 'package:islamic/Azkar/domain/entities/Prayer.dart';
import 'package:islamic/Azkar/domain/entities/Sections.dart';
import 'package:islamic/Core/Error/Failure.dart';

abstract class BaseAzkerRepositories
{

  Future<Either<Failure,List<AzkarCategory>>> getAzkarcategory();
  Future<Either<Failure,FavoriteCategory>>  setFavoriteCategory(
      {
        required int idCategory,
        required int idItem,
      });
  Future<Either<Failure,List<FavoriteCategory>>> getFavoriteCategory();

  Future<Either<Failure,List<Azkar>>> getAzkar();
  Future<Either<Failure,FavoriteTasbhi>>  setFavoriteAzkar(
      {
        required int idCategory,
        required int idItem,
      });
  Future<Either<Failure,List<FavoriteTasbhi>>> getFavoriteAzker();
  Future<Either<Failure,List<Prayer>>> getParyer();
  Future<Either<Failure,FavoritePrayer>>  setFavoritePrayer(
      {
        required int idCategory,
        required int idItem,
      });
  Future<Either<Failure,List<FavoritePrayer>>> getFavoritePrayer();
  Future<Either<Failure,List<Sections>>> getSections();
}