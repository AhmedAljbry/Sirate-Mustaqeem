

import 'package:dartz/dartz.dart';
import 'package:islamic/Azkar/domain/entities/AzkarCategory.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Category.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Prayer.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Tasbhi.dart';
import 'package:islamic/Azkar/domain/repositories/Base_Azker_Repositories.dart';

import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

class GetFavoriteTasbhiUsecase extends BaseUseCase<List<FavoriteTasbhi>, NoParameters> {
  final BaseAzkerRepositories baseAzkerRepositories;

  GetFavoriteTasbhiUsecase({required this.baseAzkerRepositories});

  @override
  Future<Either<Failure, List<FavoriteTasbhi>>> call(NoParameters parameters) async {
    return await baseAzkerRepositories.getFavoriteAzker();
  }
}
