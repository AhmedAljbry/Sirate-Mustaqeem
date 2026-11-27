
import 'package:get_it/get_it.dart';
import 'package:islamic/Asmaallah/data/data_sources/Asma_Allah_Local_DataSources.dart';
import 'package:islamic/Asmaallah/data/repositories/Asma_Allah_Repositories.dart';
import 'package:islamic/Asmaallah/domain/repositories/Base_Asmallah_Repositories.dart';
import 'package:islamic/Asmaallah/domain/use_cases/Get_Asma_Allah_UseCase.dart';
import 'package:islamic/Asmaallah/domain/use_cases/Get_Tasbih_UseCase.dart';
import 'package:islamic/Asmaallah/domain/use_cases/Increment_Tasbih_Counter_Usecase.dart';
import 'package:islamic/Asmaallah/presentation/manager/asma_allah_bloc.dart';
import 'package:islamic/AzkarParyer/data/data_sources/Azker_Paryer_Local_Data_Sources.dart';
import 'package:islamic/AzkarParyer/data/repositories/Azkar_Prayer_Repositories.dart';
import 'package:islamic/AzkarParyer/domain/repositories/Base_Azkar_Prayer_Repositories.dart';
import 'package:islamic/AzkarParyer/domain/use_cases/Get_Azkar_Paryer_Category_UseCas.dart';
import 'package:islamic/AzkarParyer/domain/use_cases/Get_Azkar_Paryer_item_UseCas.dart';
import 'package:islamic/AzkarParyer/domain/use_cases/Search_Azkar_Paryer_Category_UseCas.dart';
import 'package:islamic/Core/DatabaseHelper/DatabaseHelper.dart';
import 'package:islamic/quran/data/local/data_sources/Quran_remote_data_source.dart';
import 'package:islamic/quran/data/repositories/Quran_Repository.dart';
import 'package:islamic/quran/domain/repositories/BaseQuranRepositories.dart';
import 'package:islamic/quran/domain/use_cases/Get_Ayah_Usecase.dart';
import 'package:islamic/quran/domain/use_cases/Get_Radios_Usecase.dart';
import 'package:islamic/quran/domain/use_cases/Get_Read_Usecase.dart';
import 'package:islamic/quran/domain/use_cases/Get_Recent_Reads_Usecae.dart';
import 'package:islamic/quran/domain/use_cases/Get_Soar_Usecase.dart';
import 'package:islamic/quran/domain/use_cases/Get_Surah_Usecase.dart';
import 'package:islamic/quran/domain/use_cases/Get_TV_Usecase.dart';
import 'package:islamic/quran/domain/use_cases/Get_Tadabor_Usecase.dart';
import 'package:islamic/quran/domain/use_cases/Get_TafsirItem_Usecase.dart';
import 'package:islamic/quran/domain/use_cases/Riwaya_Usecase.dart';

import '../../Asmaallah/domain/use_cases/get_quran_dua_usecase.dart';

final sl =GetIt.instance;

class ServicesLocator {
  Future<void> init() async {
    // أولاً: تهيئة قاعدة البيانات
    await _registerDatabaseHelper();

    // ثانياً: تسجيل الخدمات المرتبطة بها بعد التأكد أن الـ DB جاهزة
    await _registerQuranService();
    await _registerAzkarPrayerService();
    await _registerAsmaallahService();
  }

  Future<void> _registerDatabaseHelper() async {
    sl.registerLazySingletonAsync<UniversalDatabaseHelper>(() async {
      final dbHelper = UniversalDatabaseHelper(dbName: 'azkar-db');
      await dbHelper.init(dbName: 'azkar-db');
      print("✅ Database [azkar-db] opened at: ${dbHelper.database}");
      print("✅ تم تهيئة UniversalDatabaseHelper وفتح قاعدة البيانات بنجاح");
      return dbHelper;
    });
    await sl.isReady<UniversalDatabaseHelper>();
  }

  Future<void> _registerAzkarPrayerService() async {
    // التأكد من أن UniversalDatabaseHelper جاهز قبل التسجيل
    await sl.isReady<UniversalDatabaseHelper>();

    // تسجيل BaseAzkerParyerLocalDataSources
    sl.registerLazySingleton<BaseAzkarPrayerLocalDataSources>(
          () => AzkarPrayerLocalDataSources(sl<UniversalDatabaseHelper>()),
    );

    // تسجيل AzkarPrayerRepositories
    sl.registerLazySingleton<BaseAzkarPrayerRepositories>(
          () => AzkarPrayerRepositories(localDataSource: sl()),
    );

    // تسجيل الـ UseCases الخاصة بـ AzkarPrayer
    sl.registerLazySingleton(() => GetAzkarPrayerCategoryUseCase(baseAzkarPrayerRepositories: sl()));
    sl.registerLazySingleton(() => SearchAzkarPrayerCategoryUseCase(baseAzkarPrayerRepositories: sl()));
    sl.registerLazySingleton(() => GetAzkarPrayerItemUseCase(baseAzkarPrayerRepositories: sl()));
  }

  Future<void> _registerQuranService() async {
    // التأكد من أن UniversalDatabaseHelper جاهز قبل التسجيل
    await sl.isReady<UniversalDatabaseHelper>();

    // Data Source
    sl.registerLazySingleton<BaseQuranRemoteDataSource>(() => QuranRemoteDataSource());

    // Repository
    sl.registerLazySingleton<BaseQuranRepositories>(() => QuranRepository(baseQuranRemoteDataSource: sl()));

    // Use Cases
    sl.registerLazySingleton(() => GetAyahUsecase(baseQuranRepositories: sl()));
    sl.registerLazySingleton(() => RiwayaUsecase(baseQuranRepositories: sl()));
    sl.registerLazySingleton(() => GetRadiosUsecase(baseQuranRepositories: sl()));
    sl.registerLazySingleton(() => GetTvUsecase(baseQuranRepositories: sl()));
    sl.registerLazySingleton(() => GetReadUsecase(baseQuranRepositories: sl()));
    sl.registerLazySingleton(() => GetRecentReadsUsecase(baseQuranRepositories: sl()));
    sl.registerLazySingleton(() => GetSoarUsecase(baseQuranRepositories: sl()));
    sl.registerLazySingleton(() => GetSurahUsecase(baseQuranRepositories: sl()));
    sl.registerLazySingleton(() => GetTadaborUsecase(baseQuranRepositories: sl()));
    sl.registerLazySingleton(() => GetTafsirItemUsecase(baseQuranRepositories: sl()));
  }

  Future<void> _registerAsmaallahService() async {
    // التأكد من أن UniversalDatabaseHelper جاهز قبل التسجيل
    await sl.isReady<UniversalDatabaseHelper>();

    // تسجيل Data Source
    sl.registerLazySingleton<BaseAsmaAllahLocalDataSource>(
          () => AsmaAllahLocalDataSource(sl<UniversalDatabaseHelper>()),
    );

    // تسجيل Repository
    sl.registerLazySingleton<BaseAsmallahRepositories>(
          () => AsmaAllahRepositories(baseAsmaAllahLocalDataSource: sl()),
    );

    // تسجيل كل UseCases
    sl.registerLazySingleton(() => GetAsmaAllahUsecase(baseAsmallahRepositories: sl()));
    print('✅ GetAsmaAllahUsecase تم تسجيله الآن');
    sl.registerLazySingleton(() => GetQuranDuaUsecase(baseAsmallahRepositories: sl()));
    sl.registerLazySingleton(() => GetTasbihUsecase(baseAsmallahRepositories: sl()));
    sl.registerLazySingleton(() => IncrementTasbihCounterUsecase(baseAsmallahRepositories: sl()));

    // ✅ تسجيل AsmaAllahBloc بعد الـ UseCases
    print('قبل تسجيل AsmaAllahBloc');
    sl.registerFactory(() => AsmaAllahBloc(
      sl(), // GetAsmaAllahUsecase
      sl(), // GetQuranDuaUsecase
      sl(), // GetTasbihUsecase
      sl(), // IncrementTasbihCounterUsecase
    ));
    print('بعد تسجيل AsmaAllahBloc');

    // ✅ فحص يدوي للتأكد من التسجيل
    print('✅ GetAsmaAllahUsecase مسجل؟ ${sl.isRegistered<GetAsmaAllahUsecase>()}');
    print('✅ AsmaAllahBloc مسجل؟ ${sl.isRegistered<AsmaAllahBloc>()}');
  }
}