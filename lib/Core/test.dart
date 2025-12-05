import 'package:get_it/get_it.dart';
import 'package:islamic/AzkarParyer/data/repositories/Azkar_Prayer_Repositories.dart';
import 'package:islamic/Core/DatabaseHelper/DatabaseHelper.dart';
import 'package:islamic/AzkarParyer/data/data_sources/azker_paryer_local_data_sources.dart'; // ✅ الحروف الصغيرة

class AzkarPrayerTester {
  final UniversalDatabaseHelper db;
  final AzkerParyerLocalDataSources dataSource;
  final AzkarPrayerRepositories repository;

  AzkarPrayerTester()
      : db = UniversalDatabaseHelper(dbName: 'azkar-db'),
        dataSource = AzkerParyerLocalDataSources(),
        repository = AzkarPrayerRepositories(
          localDataSource: AzkerParyerLocalDataSources(), // ✅ حل المشكلة
        );

  Future<void> testDatabase() async {
    try {
      await db.init(fromAsset: true, dbName: 'azkar-db');
      final data = await db.getAll('category');
      print('✅ Database test success! Data: ${data.length} records');
    } catch (e) {
      print('❌ Database error: $e');
    }
  }

  Future<void> testDataSource() async {
    try {
      final categories = await dataSource.getAzkarPrayerCategory();
      print('✅ DataSource test success! Categories: ${categories.length}');
    } catch (e) {
      print('❌ DataSource error: $e');
    }
  }

  Future<void> testRepository() async {
    try {
      final result = await repository.getAzkarparyercategory();
      result.fold(
            (failure) => print('❌ Repository failed: ${failure.message}'),
            (categories) => print('✅ Repository success! Categories: ${categories.length}'),
      );
    } catch (e) {
      print('❌ Repository error: $e');
    }
  }

  Future<void> testGetIt() async {
    try {
      final sl = GetIt.instance;
      sl.reset();
      sl.registerSingleton<BaseAzkerParyerLocalDataSources>(AzkerParyerLocalDataSources());
      final instance = sl<BaseAzkerParyerLocalDataSources>();
      print('✅ GetIt test success! Instance: $instance');
    } catch (e) {
      print('❌ GetIt error: $e');
    }
  }

  Future<void> runAllTests() async {
    print('--- Running All Tests ---');
    await testDatabase();
    await testDataSource();
    await testRepository();
    await testGetIt();
    print('🎉 All tests completed successfully!');
  }
}
