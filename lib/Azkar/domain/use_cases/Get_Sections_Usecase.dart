

import 'package:dartz/dartz.dart';
import 'package:islamic/Azkar/domain/entities/AzkarCategory.dart';
import 'package:islamic/Azkar/domain/entities/Favorite_Category.dart';
import 'package:islamic/Azkar/domain/entities/Prayer.dart';
import 'package:islamic/Azkar/domain/repositories/Base_Azker_Repositories.dart';

import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

class GetSectionsUsecase extends BaseUseCase<List<Prayer>, NoParameters> {
  final BaseAzkerRepositories baseAzkerRepositories;

  GetSectionsUsecase({required this.baseAzkerRepositories});

  @override
  Future<Either<Failure, List<Prayer>>> call(NoParameters parameters) async {
    return await baseAzkerRepositories.getParyer();
  }
}
