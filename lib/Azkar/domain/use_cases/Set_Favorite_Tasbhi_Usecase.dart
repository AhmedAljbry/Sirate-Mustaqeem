

import 'package:dartz/dartz.dart';
import 'package:islamic/Azkar/domain/entities/AzkarCategory.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Category.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Prayer.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Tasbhi.dart';
import 'package:islamic/Azkar/domain/repositories/Base_Azker_Repositories.dart';
import 'package:islamic/Azkar/domain/use_cases/Set_Favorite_Category_Usecase.dart';

import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

class SetFavoriteTasbhiUsecase extends BaseUseCase<FavoriteTasbhi, FavoriteItem> {
  final BaseAzkerRepositories baseAzkerRepositories;

  SetFavoriteTasbhiUsecase({required this.baseAzkerRepositories});

  @override
  Future<Either<Failure, FavoriteTasbhi>> call(FavoriteItem parameters) async {
    return await baseAzkerRepositories.setFavoriteAzkar(idCategory:parameters.idCategory, idItem: parameters.idItem);
  }
}



