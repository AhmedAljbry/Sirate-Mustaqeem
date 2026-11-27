import 'package:dartz/dartz.dart';
import 'package:islamic/AzkarParyer/domain/repositories/Base_Azkar_Prayer_Repositories.dart';
import 'package:islamic/Core/Error/Failure.dart';
import 'package:islamic/Core/use_case/base_usecase.dart';
import 'package:islamic/AzkarParyer/domain/entities/AzkarParyerItem.dart';
class SearchAzkarParyerItemUseCase extends BaseUseCase<List<AzkarPrayerItem>, Search> {
  final BaseAzkarPrayerRepositories baseAzkarPrayerRepositories;

  SearchAzkarParyerItemUseCase({required this.baseAzkarPrayerRepositories});

  @override
  Future<Either<Failure, List<AzkarPrayerItem>>> call(Search search) async {
    return await baseAzkarPrayerRepositories.searchAzkarPrayerItem(search: search.search);
  }
}

class Search {
  final String search;

  Search({required this.search});
}
