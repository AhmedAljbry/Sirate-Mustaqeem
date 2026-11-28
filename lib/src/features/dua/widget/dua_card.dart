import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/app_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sirat_e_mustaqeem/src/core/util/svg_color_filter.dart';

import '../../../core/util/bloc/dua/dua_bloc.dart';
import '../../../core/util/model/dua.dart';
import '../../bookmark/bloc/category_bloc.dart';
import '../../utils/sirat_card.dart';
import '../../../core/util/controller/share_controller.dart';
import '../controller/dua_controller.dart';
import '../../azkar/widget/azkar_speech_button.dart';

class DuaCard extends StatelessWidget {
  const DuaCard(this.dua, {this.bookmarkScreen = false});

  final Dua dua;
  final bool bookmarkScreen;

  @override
  Widget build(BuildContext context) {
    return SiratCard(
      child: Column(
        children: [
          SvgPicture.asset(
            'assets/images/dua_icon/svg/bismillah.svg',
            colorFilter: svgColorFilter(Theme.of(context).primaryColor),
            width: 0.4.sw,
          ),
          SizedBox(height: 16.h),
          LocalizedText(
            dua.aya,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleLarge!.copyWith(fontFamily: 'Uthman'),
          ),
          Divider(height: 32.h),
          AzkarSpeechButton(
            id: 'dua_${dua.id}',
            text: dua.aya,
            label: 'Listen to dua',
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              LocalizedText(
                dua.surah,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(fontFamily: 'Uthman'),
              ),
              SizedBox(width: 4.w),
              LocalizedText(
                'Aya: ${dua.ayaNumber}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Spacer(),
              IconButton(
                tooltip: context.tr('Share dua'),
                onPressed: () =>
                    onShare('${dua.aya}\n\n${dua.surah} • ${dua.ayaNumber}'),
                icon: Icon(
                  Icons.share_rounded,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20.w,
                ),
              ),
              GestureDetector(
                onTap: () async {
                  await toggleDuaFavorite(context, dua);

                  if (bookmarkScreen) {
                    await Future.delayed(Duration.zero);

                    BlocProvider.of<CategoryBloc>(context).add(
                      UpdateFavoriteItem(
                        duas: BlocProvider.of<DuaBloc>(context).state.duas,
                      ),
                    );
                  }
                },
                child: SvgPicture.asset(
                  dua.favorite == 0
                      ? 'assets/images/tasbih_icon/svg/favorite.svg'
                      : 'assets/images/tasbih_icon/svg/favorite_filled.svg',
                  colorFilter: svgColorFilter(Theme.of(context).primaryColor),
                  width: 20.w,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
