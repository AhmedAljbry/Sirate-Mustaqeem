import 'package:dartz/dartz.dart';
import 'package:islamic/AzkarParyer/domain/entities/AzkarParyerCategory.dart';
import 'package:islamic/AzkarParyer/domain/repositories/Base_Azkar_Prayer_Repositories.dart';

import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';

class SearchAzkarPrayerCategoryUseCase extends BaseUseCase<List<AzkarPrayerCategory>, Search> {
  final BaseAzkarPrayerRepositories baseAzkarPrayerRepositories;

  SearchAzkarPrayerCategoryUseCase({required this.baseAzkarPrayerRepositories});

  @override
  Future<Either<Failure, List<AzkarPrayerCategory>>> call(Search search) async {
    return await baseAzkarPrayerRepositories.searchAzkarPrayerCategory(search: search.search);
  }
}

class Search {
  final String search;

  Search({required this.search});
}
