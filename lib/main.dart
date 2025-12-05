import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:islamic/Asmaallah/domain/use_cases/Get_Asma_Allah_UseCase.dart';
import 'package:islamic/Asmaallah/domain/use_cases/Get_Quran_Dua_UseCase.dart';
import 'package:islamic/Asmaallah/domain/use_cases/Increment_Tasbih_Counter_Usecase.dart';
import 'package:islamic/Asmaallah/presentation/manager/asma_allah_bloc.dart';
import 'package:islamic/Asmaallah/presentation/pages/Asma_Allah_Screen.dart';
import 'package:islamic/Core/servies/services_locator.dart';
import 'package:islamic/Core/utils/TestScreen.dart';
import 'package:islamic/Core/utils/enum.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final services = ServicesLocator();
  await services.init();

  // ⭐ هذه هي الإضافة المهمة
  await sl.allReady(); // انتظر حتى يتم تسجيل كل الـ LazySingletons Async
  // ⭐ هذه هي الإضافة المهمة
  await sl.allReady(); // انتظر حتى يتم تسجيل كل الـ LazySingletons Async

  print('✅ GetAsmaAllahUsecase مسجل؟ ${sl.isRegistered<GetAsmaAllahUsecase>()}');
  print('✅ AsmaAllahBloc مسجل؟ ${sl.isRegistered<AsmaAllahBloc>()}');


  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Islamic App',
      theme: ThemeData(primarySwatch: Colors.teal),
      home:AsmaAllahScreen()
    );
  }
}
