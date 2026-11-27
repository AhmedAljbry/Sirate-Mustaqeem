import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:muslim_data_flutter/muslim_data_flutter.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/language_cubit.dart';
import '../../../core/util/constants.dart';
import '../../utils/loading_widget.dart';
import '../cubit/azkar_chapters_cubit.dart';
import '../cubit/azkar_categories_cubit.dart';
import '../widget/azkar_language.dart';
import 'azkar_items_screen.dart';

class AzkarChaptersScreen extends StatelessWidget {
  const AzkarChaptersScreen({
    super.key,
    required this.categoryId,
    required this.categoryTitle,
    required this.language,
  });

  final int categoryId;
  final String categoryTitle;
  final Language language;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AzkarChaptersCubit(
        categoryId: categoryId,
        categoryTitle: categoryTitle,
        language: language,
      )..load(),
      child: const _AzkarChaptersView(),
    );
  }
}

class _AzkarChaptersView extends StatelessWidget {
  const _AzkarChaptersView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<LanguageCubit, Locale>(
      listener: (context, locale) {
        final nextLanguage = azkarLanguageForLocale(locale);
        if (context.read<AzkarChaptersCubit>().state.language != nextLanguage) {
          context.read<AzkarChaptersCubit>().load(language: nextLanguage);
        }
      },
      child: BlocBuilder<AzkarChaptersCubit, AzkarChaptersState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(title: LocalizedText(state.categoryTitle)),
            body: SafeArea(
              child: Builder(
                builder: (context) {
                  if (state.status == AzkarLoadStatus.loading ||
                      state.status == AzkarLoadStatus.initial) {
                    return const LoadingWidget();
                  }
                  if (state.status == AzkarLoadStatus.error) {
                    return Center(
                      child: LocalizedText(
                        state.errorMessage ?? 'Something went wrong.',
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  if (state.chapters.isEmpty) {
                    return Center(
                      child: LocalizedText(
                        'No chapters found.',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    );
                  }

                  return Padding(
                    padding: kPagePadding,
                    child: Column(
                      children: [
                        AppCard(
                          padding: EdgeInsets.all(14.w),
                          child: Row(
                            children: [
                              Icon(
                                Icons.menu_book_rounded,
                                color: AppColors.gold(context),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: LocalizedText(
                                  'Choose a chapter',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Text('${state.chapters.length}'),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            itemCount: state.chapters.length,
                            separatorBuilder: (_, __) => SizedBox(height: 10.h),
                            itemBuilder: (context, index) {
                              final chapter = state.chapters[index];
                              final title = chapter.name;

                              return AnimatedListItem(
                                index: index,
                                child: AppCard(
                                  dimensional: true,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => AzkarItemsScreen(
                                          categoryId: state.categoryId,
                                          chapterId: chapter.id,
                                          chapterTitle: title,
                                          language: state.language,
                                        ),
                                      ),
                                    );
                                  },
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 13.h,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.medium.r,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 34.w,
                                        height: 34.w,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.softSurface(context),
                                        ),
                                        child: Text(
                                          '${index + 1}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge
                                              ?.copyWith(
                                                color: AppColors.primaryColor(
                                                  context,
                                                ),
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: LocalizedText(
                                          title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: AppColors.secondaryText(context),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
