import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/util/bloc/dua/dua_bloc.dart';
import '../../../core/util/controller/share_controller.dart';
import '../../azkar/widget/azkar_speech_button.dart';
import '../bloc/dropdown/dropdown_bloc.dart';
import '../widget/dua_category_card.dart';

class _PropheticDua {
  const _PropheticDua({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.arabic,
    required this.english,
    required this.reference,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final String arabic;
  final String english;
  final String reference;
}

const List<_PropheticDua> _propheticDuas = [
  _PropheticDua(
    id: 'istikharah',
    titleAr: 'دعاء صلاة الاستخارة',
    titleEn: 'Istikharah Supplication (Seeking Guidance)',
    arabic:
        'اللَّهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ، وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ، وَأَسْأَلُكَ مِنْ فَضْلِكَ الْعَظِيمِ، فَإِنَّكَ تَقْدِرُ وَلَا أَقْدِرُ، وَتَعْلَمُ وَلَا أَعْلَمُ، وَأَنْتَ عَلَّامُ الْغُيُوبِ، اللَّهُمَّ إِنْ كُنْتَ تَعْلَمُ أَنَّ هَذَا الْأَمْرَ خَيْرٌ لِي فِي دِينِي وَمَعَاشِي وَعَاقِبَةِ أَمْرِي فَاقْدُرْهُ لِي وَيَسِّرْهُ لِي ثُمَّ بَارِكْ لِي فِيهِ، وَإِنْ كُنْتَ تَعْلَمُ أَنَّ هَذَا الْأَمْرَ شَرٌّ لِي فِي دِينِي وَمَعَاشِي وَعَاقِبَةِ أَمْرِي فَاصْرِفْهُ عَنِّي وَاصْرِفْنِي عَنْهُ وَاقْدُرْ لِيَ الْخَيْرَ حَيْثُ كَانَ ثُمَّ أَرْضِنِي بِهِ.',
    english:
        'O Allah, I seek Your guidance by virtue of Your knowledge, and I seek ability by virtue of Your power, and I ask You of Your great bounty. You have power and I have none, You know and I know not, and You are the Knower of the unseen. O Allah, if You know that this matter is good for me in my religion, my livelihood, and the outcome of my affairs, ordain it for me, make it easy for me, and bless it for me. And if You know that it is bad for me in my religion, my livelihood, and the outcome of my affairs, turn it away from me and turn me away from it, and ordain for me the good wherever it may be, then make me pleased with it.',
    reference: 'صحيح البخاري (1162)',
  ),
  _PropheticDua(
    id: 'anxiety',
    titleAr: 'دعاء الهم والحزن',
    titleEn: 'Supplication for Anxiety & Grief',
    arabic:
        'اللَّهُمَّ إِنِّي عَبْدُكَ، ابْنُ عَبْدِكَ، ابْنُ أَمَتِكَ، نَاصِيَتِي بِيَدِكَ، مَاضٍ فِيَّ حُكْمُكَ، عَدْلٌ فِيَّ قَضَاؤُكَ، أَسْأَلُكَ بِكُلِّ اسْمٍ هُوَ لَكَ سَمَّيْتَ بِهِ نَفْسَكَ، أَوْ أَنْزَلْتَهُ فِي كِتَابِكَ، أَوْ عَلَّمْتَهُ أَحَدًا مِنْ خَلْقِكَ، أَوِ اسْتَأْثَرْتَ بِهِ فِي عِلْمِ الْغَيْبِ عِنْدَكَ، أَنْ تَجْعَلَ الْقُرْآنَ رَبِيعَ قَلْبِي، وَنُورَ صَدْرِي، وَجَلَاءَ حُزْنِي، وَذَهَابَ هَمِّي.',
    english:
        'O Allah, I am Your servant, son of Your servant, son of Your maidservant; my forelock is in Your hand, Your command over me is forever executed and Your decree over me is just. I ask You by every name belonging to You which You named Yourself with, or revealed in Your Book, or taught to any of Your creation, or preserved in the knowledge of the unseen with You, that You make the Quran the life of my heart, the light of my breast, and a departure for my sorrow and a release for my anxiety.',
    reference: 'مسند أحمد (3712)',
  ),
  _PropheticDua(
    id: 'distress',
    titleAr: 'دعاء الكرب والشدة',
    titleEn: 'Supplication in Times of Distress',
    arabic:
        'لَا إِلَهَ إِلَّا اللَّهُ الْعَظِيمُ الْحَلِيمُ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ الْعَرْشِ الْعَظِيمِ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ السَّمَاوَاتِ وَرَبُّ الْأَرْضِ وَرَبُّ الْعَرْشِ الْكَرِيمِ.',
    english:
        'There is none worthy of worship but Allah, the Almighty, the Forbearing. There is none worthy of worship but Allah, Lord of the Magnificent Throne. There is none worthy of worship but Allah, Lord of the heavens, Lord of the earth, and Lord of the Noble Throne.',
    reference: 'متفق عليه (البخاري 6346، مسلم 2730)',
  ),
  _PropheticDua(
    id: 'travel',
    titleAr: 'دعاء السفر',
    titleEn: 'Travel Supplication',
    arabic:
        'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ، اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى، وَمِنَ الْعَمَلِ مَا تَرْضَى، اللَّهُمَّ هَوِّنْ عَلَيْنَا سَفَرَنَا هَذَا وَاطْوِ عَنَّا بُعْدَهُ، اللَّهُمَّ أَنْتَ الصَّاحِبُ فِي السَّفَرِ، وَالْخَلِيفَةُ فِي الْأَهْلِ.',
    english:
        'Glory be to Him who has subjected this to us, and we could never have done it by our efforts, and surely to our Lord we shall return. O Allah, we ask You on this journey of ours for righteousness and piety, and such deeds as are pleasing to You. O Allah, lighten this journey for us and make its distance easy for us. O Allah, You are our Companion on the journey and the Guardian over our family.',
    reference: 'صحيح مسلم (1342)',
  ),
  _PropheticDua(
    id: 'debt',
    titleAr: 'دعاء قضاء الدين',
    titleEn: 'Supplication for Relief from Debt',
    arabic:
        'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ، وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ.',
    english:
        'O Allah, suffice me with what You have made lawful against what You have made unlawful, and enrich me by Your bounty from needing anyone other than You.',
    reference: 'سنن الترمذي (3563)',
  ),
  _PropheticDua(
    id: 'sick',
    titleAr: 'دعاء عيادة المريض',
    titleEn: 'Supplication for Visiting the Sick',
    arabic:
        'أَسْأَلُ اللَّهَ الْعَظِيمَ رَبَّ الْعَرْشِ الْعَظِيمِ أَنْ يَشْفِيَكَ (سبع مرات). لَا بَأْسَ طَهُورٌ إِنْ شَاءَ اللَّهُ.',
    english:
        'I ask Allah the Almighty, Lord of the Magnificent Throne, to heal you (7 times). No harm, it is a purification if Allah wills.',
    reference: 'سنن أبي داود (3106) والبخاري (3616)',
  ),
  _PropheticDua(
    id: 'rain',
    titleAr: 'دعاء نزول المطر',
    titleEn: 'Supplication When It Rains',
    arabic: 'اللَّهُمَّ صَيِّبًا نَافِعًا.',
    english: 'O Allah, make it a beneficial downpour.',
    reference: 'صحيح البخاري (1032)',
  ),
  _PropheticDua(
    id: 'mosque',
    titleAr: 'دعاء دخول المسجد والخروج منه',
    titleEn: 'Entering & Leaving the Mosque',
    arabic:
        'عند الدخول: اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ.\nعند الخروج: اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ.',
    english:
        'Entering: O Allah, open for me the doors of Your mercy.\nLeaving: O Allah, I ask You from Your bounty.',
    reference: 'صحيح مسلم (713)',
  ),
];

class DuaScreen extends StatelessWidget {
  const DuaScreen();

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;

    return BlocBuilder<DuaBloc, DuaState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const LocalizedText('Dua')),
          body: SafeArea(
            child: ListView.builder(
              padding: EdgeInsets.only(bottom: 24.h),
              itemCount: state.duas.categorizedDuas.length + 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
                    child: AppCard(
                      padding: EdgeInsets.all(16.w),
                      borderRadius: BorderRadius.circular(AppRadius.card.r),
                      child: Row(
                        children: [
                          Container(
                            width: 48.w,
                            height: 48.w,
                            decoration: BoxDecoration(
                              color: AppColors.softSurface(context),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              color: AppColors.gold(context),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LocalizedText(
                                  'Supplications from the Quran & Sunnah',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                SizedBox(height: 4.h),
                                LocalizedText(
                                  'Take a quiet moment to read and listen.',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppColors.secondaryText(context),
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (index == 1) {
                  return Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: LocalizedText(
                            'Prophetic Duas (Istikharah & Daily Needs)',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryColor(context),
                                ),
                          ),
                        ),
                        for (final dua in _propheticDuas)
                          Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: AppCard(
                              padding: EdgeInsets.zero,
                              borderRadius: BorderRadius.circular(
                                AppRadius.card.r,
                              ),
                              child: ExpansionTile(
                                tilePadding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 4.h,
                                ),
                                childrenPadding: EdgeInsets.fromLTRB(
                                  16.w,
                                  0,
                                  16.w,
                                  14.h,
                                ),
                                title: Text(
                                  isArabic ? dua.titleAr : dua.titleEn,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                subtitle: Text(
                                  dua.reference,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: AppColors.secondaryText(context),
                                      ),
                                ),
                                children: [
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(14.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.softSurface(context),
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.medium.r,
                                      ),
                                    ),
                                    child: Text(
                                      dua.arabic,
                                      textAlign: TextAlign.right,
                                      textDirection: TextDirection.rtl,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontFamily: 'Uthman',
                                            height: 1.85,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  if (!isArabic && dua.english.isNotEmpty) ...[
                                    SizedBox(height: 10.h),
                                    Text(
                                      dua.english,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            height: 1.5,
                                            color: AppColors.secondaryText(
                                              context,
                                            ),
                                          ),
                                    ),
                                  ],
                                  SizedBox(height: 10.h),
                                  Row(
                                    children: [
                                      AzkarSpeechButton(
                                        id: 'prophetic_dua_${dua.id}',
                                        text: dua.arabic,
                                        label: 'Listen to dua',
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        tooltip: context.tr('Share dua'),
                                        onPressed: () => onShare(
                                          '${dua.titleAr}\n\n${dua.arabic}\n\n${dua.english}\n(${dua.reference})',
                                        ),
                                        icon: Icon(
                                          Icons.share_rounded,
                                          color: AppColors.primaryColor(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        SizedBox(height: 6.h),
                        LocalizedText(
                          'Supplications from the Quran',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryColor(context),
                              ),
                        ),
                      ],
                    ),
                  );
                }

                final categoryIndex = index - 2;
                return Padding(
                  padding: categoryIndex == 0
                      ? EdgeInsets.only(top: 4.h, bottom: 8.0.h)
                      : EdgeInsets.symmetric(vertical: 8.0.h),
                  child: BlocProvider(
                    create: (context) => DropdownBloc(),
                    child: DuaCategoryCard(
                      state.duas.categorizedDuasList[categoryIndex],
                      categoryIndex + 1,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
