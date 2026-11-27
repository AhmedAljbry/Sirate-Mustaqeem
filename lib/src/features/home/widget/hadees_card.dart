import 'package:material_ui/material_ui.dart';

import '../../../../routes/routes.dart';
import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/localization/localized_text.dart';
import '../../hadith/data/hadith_repository.dart';
import 'editorial_excerpt.dart';

class HadessCard extends StatefulWidget {
  const HadessCard({super.key});

  @override
  State<HadessCard> createState() => _HadessCardState();
}

class _HadessCardState extends State<HadessCard> {
  Future<HadithEntry?>? _hadith;
  bool? _includeEnglish;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final includeEnglish = !context.isArabic;
    if (_includeEnglish != includeEnglish) {
      _includeEnglish = includeEnglish;
      _hadith = HadithRepository.instance.getHadithOfTheDay(
        includeEnglish: includeEnglish,
      );
    }
  }

  void _browse() => Navigator.of(context).pushNamed(RouteGenerator.hadith);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSectionHeader(
            icon: Icons.format_quote_rounded,
            title: 'Hadees of the Day',
          ),
          const SizedBox(height: AppSpacing.x3),
          FutureBuilder<HadithEntry?>(
            future: _hadith,
            builder: (context, snapshot) {
              final entry = snapshot.data;
              if (snapshot.connectionState != ConnectionState.done) {
                return const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppLoadingSkeleton(),
                    SizedBox(height: AppSpacing.x2),
                    AppLoadingSkeleton(width: 160),
                  ],
                );
              }
              if (entry == null) {
                return LocalizedText(
                  'Hadith is unavailable right now.',
                  style: theme.textTheme.bodyMedium,
                );
              }
              final inArabic = context.isArabic || entry.englishText.isEmpty;
              final book = context.isArabic
                  ? entry.book.arabicName
                  : entry.book.englishName;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EditorialExcerpt(
                    key: ValueKey((book, entry.number, inArabic)),
                    text: inArabic ? entry.arabicText : entry.englishText,
                    direction: inArabic ? TextDirection.rtl : TextDirection.ltr,
                    style: inArabic
                        ? AppTypography.quranStyle(context, fontSize: 18)
                        : theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.x2),
                  Text(
                    '$book · ${entry.number}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primaryColor(context),
                    ),
                  ),
                ],
              );
            },
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: _browse,
              child: const LocalizedText('Browse Hadiths'),
            ),
          ),
        ],
      ),
    );
  }
}
