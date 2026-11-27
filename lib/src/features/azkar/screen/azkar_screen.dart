import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart'
    show AlignedGridView;
import '../../../core/design/app_design_system.dart';
import '../../../core/localization/language_cubit.dart';
import '../../../core/util/constants.dart';
import '../../utils/loading_widget.dart';
import '../cubit/azkar_categories_cubit.dart';
import '../widget/azkar_language.dart';
import 'azkar_chapters_screen.dart';

class AzkarScreen extends StatelessWidget {
  const AzkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AzkarCategoriesCubit()
        ..load(
          language: azkarLanguageForLocale(context.read<LanguageCubit>().state),
        ),
      child: const _AzkarView(),
    );
  }
}

class _AzkarView extends StatelessWidget {
  const _AzkarView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<LanguageCubit, Locale>(
      listener: (context, locale) {
        context.read<AzkarCategoriesCubit>().load(
          language: azkarLanguageForLocale(locale),
        );
      },
      child: BlocBuilder<AzkarCategoriesCubit, AzkarCategoriesState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const LocalizedText('Azkars (Hisnul Muslim)'),
            ),
            body: SafeArea(
              child: Padding(
                padding: kPagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _AzkarWelcomeCard(),
                    SizedBox(height: 16.h),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          if (state.status == AzkarLoadStatus.loading ||
                              state.status == AzkarLoadStatus.initial) {
                            return const LoadingWidget();
                          }
                          if (state.status == AzkarLoadStatus.error) {
                            return AppErrorState(
                              message:
                                  state.errorMessage ?? 'Something went wrong.',
                              onRetry: () => context
                                  .read<AzkarCategoriesCubit>()
                                  .load(language: state.language),
                            );
                          }

                          if (state.categories.isEmpty) {
                            return const AppEmptyState(
                              icon: Icons.spa_outlined,
                              title: 'No Azkar categories available.',
                            );
                          }

                          return AlignedGridView.count(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12.w,
                            mainAxisSpacing: 12.w,
                            itemBuilder: (context, index) {
                              final category = state.categories[index];
                              final title = category.name;

                              return AnimatedListItem(
                                index: index,
                                child: SizedBox(
                                  height: 64.h,
                                  child: _AzkarCategoryTile(
                                    title: title,
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => AzkarChaptersScreen(
                                            categoryId: category.id,
                                            categoryTitle: title,
                                            language: state.language,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                            itemCount: state.categories.length,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AzkarWelcomeCard extends StatelessWidget {
  const _AzkarWelcomeCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: EdgeInsets.all(16.w),
      borderRadius: BorderRadius.circular(AppRadius.card.r),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.softSurface(context),
            ),
            child: Icon(
              Icons.spa_rounded,
              color: AppColors.primaryColor(context),
              size: 26.w,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocalizedText(
                  'A moment for remembrance',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.text(context),
                  ),
                ),
                SizedBox(height: 4.h),
                LocalizedText(
                  'Read, listen, and keep your daily dhikr.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryText(context),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AzkarCategoryTile extends StatelessWidget {
  const _AzkarCategoryTile({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      dimensional: true,
      onTap: onTap,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      borderRadius: BorderRadius.circular(AppRadius.medium.r),
      child: Center(
        child: LocalizedText(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.text(context),
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
