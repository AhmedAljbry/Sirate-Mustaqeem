import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../bloc/tab/tab_bloc.dart';
import '../cubit/quran_cubit.dart';
import '../cubit/quran_reading_cubit.dart';
import '../cubit/quran_section_cubit.dart';
import 'quran_audio_index_screen.dart';
import 'quran_wird_screen.dart';
import '../widget/quran_scaffold.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({this.fromNav = false});

  final bool fromNav;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  late final PageController controller;

  @override
  void initState() {
    controller = PageController(initialPage: 0);
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => TabBloc(controller)),
        BlocProvider(create: (context) => QuranCubit(widget.fromNav)),
        BlocProvider(create: (context) => QuranReadingCubit()),
      ],
      child: BlocBuilder<QuranSectionCubit, int>(
        builder: (context, selectedSection) => Scaffold(
          body: IndexedStack(
            index: selectedSection,
            sizing: StackFit.expand,
            children: const [
              QuranScaffold(),
              QuranWirdScreen(embedded: true),
              QuranAudioIndexScreen(),
            ],
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              border: Border(
                top: BorderSide(color: AppColors.border(context), width: 1),
              ),
            ),
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: selectedSection,
              onTap: (index) => context.read<QuranSectionCubit>().select(index),
              backgroundColor: AppColors.surface(context),
              selectedItemColor: AppColors.primaryColor(context),
              unselectedItemColor: AppColors.secondaryText(context),
              elevation: 0,
              selectedFontSize: 12.sp,
              unselectedFontSize: 12.sp,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.list_rounded),
                  label: context.tr('Index'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.menu_book_rounded),
                  label: context.tr('Khatmah'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.headphones_rounded),
                  label: context.tr('Quran audio'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
