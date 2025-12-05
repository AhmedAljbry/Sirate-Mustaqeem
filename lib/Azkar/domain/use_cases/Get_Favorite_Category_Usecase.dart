

import 'package:dartz/dartz.dart';
import 'package:islamic/Azkar/domain/entities/AzkarCategory.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Category.dart';
import 'package:islamic/Azkar/domain/repositories/Base_Azker_Repositories.dart';

import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

class GetAzkarCategoryCategoryUsecase extends BaseUseCase<List<FavoriteCategory>, NoParameters> {
  final BaseAzkerRepositories baseAzkerRepositories;

  GetAzkarCategoryCategoryUsecase({required this.baseAzkerRepositories});

  @override
  Future<Either<Failure, List<FavoriteCategory>>> call(NoParameters parameters) async {
    return await baseAzkerRepositories.getFavoriteCategory();
  }
}
