import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/util/bloc/juz/juz_bloc.dart';
import '../../../core/util/bloc/surah/surah_bloc.dart';
import '../../bottom_tab/bloc/tab/tab_bloc.dart' as app_tabs;
import '../bloc/tab/tab_bloc.dart' as qtb;
import '../cubit/quran_cubit.dart';
import '../cubit/quran_reading_cubit.dart';
import '../screen/quran_page_reader_screen.dart';
import 'juz_card.dart';
import 'quran_tab.dart';
import 'surah_card.dart';

class QuranScaffold extends StatelessWidget {
  const QuranScaffold();

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final headerColor = isDark ? AppColors.darkSurface : AppColors.emerald;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              try {
                context.read<app_tabs.TabBloc>().add(const app_tabs.SetTab(0));
              } catch (_) {}
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        backgroundColor: headerColor,
        foregroundColor: Colors.white,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: headerColor,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        title: LocalizedText(
          'Index',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const QuranTab(),
            BlocBuilder<qtb.TabBloc, qtb.TabState>(
              builder: (context, tabState) => Expanded(
                child: PageView.builder(
                  controller: tabState.controller,
                  itemCount: 2,
                  onPageChanged: (index) {
                    context.read<qtb.TabBloc>().add(qtb.ToggleTab(index == 0));
                  },
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return BlocBuilder<SurahBloc, SurahState>(
                        builder: (context, state) => ListView.builder(
                          itemCount: state.surahs.surahs.length,
                          itemBuilder: (context, index) => SurahCard(
                            state.surahs,
                            index,
                            onOpenPageRange: (startPage, endPage) =>
                                _openMushaf(context, startPage, endPage),
                          ),
                        ),
                      );
                    }

                    return BlocBuilder<JuzBloc, JuzState>(
                      builder: (context, state) => ListView.builder(
                        itemCount: state.juzs.juzs.length,
                        itemBuilder: (context, index) => JuzCard(
                          state.juzs,
                          index,
                          onOpenPageRange: (startPage, endPage) =>
                              _openMushaf(context, startPage, endPage),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openMushaf(BuildContext context, int startPage, int endPage) {
    final readingCubit = context.read<QuranReadingCubit>();
    final quranCubit = context.read<QuranCubit>();
    final savedPage = readingCubit.state.bookmarkedPage;
    final lastPage = readingCubit.state.lastPage;
    final initialPage =
        savedPage != null && savedPage >= startPage && savedPage <= endPage
        ? savedPage
        : lastPage != null && lastPage >= startPage && lastPage <= endPage
        ? lastPage
        : startPage;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider<QuranCubit>.value(value: quranCubit),
            BlocProvider<QuranReadingCubit>.value(value: readingCubit),
          ],
          child: QuranPageReaderScreen(
            startPage: startPage,
            endPage: endPage,
            initialPage: initialPage,
            isWird: false,
            onPageChanged: (page) => readingCubit.savePageReading(page: page),
          ),
        ),
      ),
    );
  }
}
