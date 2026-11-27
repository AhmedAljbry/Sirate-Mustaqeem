final db = UniversalDatabaseHelper(dbName: 'azkar-db');
final dataSource = AzkerParyerLocalDataSources();
final repository = AzkarPrayerRepositories(localDataSource: dataSource);

// تجربة قاعدة البيانات
await db.init(fromAsset: true, dbName: 'azkar-db');
final categoriesFromDB = await db.getAll('category');
print('📌 عدد الكاتيجوري من الداتابيز: ${categoriesFromDB.length}');

// تجربة dataSource
final categoriesFromDataSource = await dataSource.getAzkarPrayerCategory();
print('📌 عدد الكاتيجوري من dataSource: ${categoriesFromDataSource.length}');

// تجربة repository
final result = await repository.getAzkarparyercategory();
result.fold(
(failure) => print('❌ خطأ في repository: ${failure.message}'),
(categories) => print('✅ repository نجح! عدد الكاتيجوري: ${categories.length}'),
);
