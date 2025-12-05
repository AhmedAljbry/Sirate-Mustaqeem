

import 'package:dartz/dartz.dart';
import 'package:islamic/Azkar/domain/entities/AzkarCategory.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Category.dart';
import 'package:islamic/Azkar/domain/repositories/Base_Azker_Repositories.dart';

import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

class SetFavoritecategoryUsecase extends BaseUseCase<FavoriteCategory, FavoriteItem> {
  final BaseAzkerRepositories baseAzkerRepositories;

  SetFavoritecategoryUsecase({required this.baseAzkerRepositories});

  @override
  Future<Either<Failure, FavoriteCategory>> call(FavoriteItem parameters) async {
    return await baseAzkerRepositories.setFavoriteCategory(idCategory:parameters.idCategory, idItem: parameters.idItem);
  }
}

class FavoriteItem
{
  final int idCategory;
  final int idItem;

  FavoriteItem({required this.idCategory, required this.idItem});
}

