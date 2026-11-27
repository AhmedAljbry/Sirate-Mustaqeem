

import 'package:dartz/dartz.dart';
import 'package:islamic/Azkar/domain/entities/AzkarCategory.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Category.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Prayer.dart';
import 'package:islamic/Azkar/domain/repositories/Base_Azker_Repositories.dart';
import 'package:islamic/Azkar/domain/use_cases/Set_Favorite_Category_Usecase.dart';

import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

class SetFavoritePrayerUsecase extends BaseUseCase<FavoritePrayer, FavoriteItem> {
  final BaseAzkerRepositories baseAzkerRepositories;

  SetFavoritePrayerUsecase({required this.baseAzkerRepositories});

  @override
  Future<Either<Failure, FavoritePrayer>> call(FavoriteItem parameters) async {
    return await baseAzkerRepositories.setFavoritePrayer(idCategory:parameters.idCategory, idItem: parameters.idItem);
  }
}



