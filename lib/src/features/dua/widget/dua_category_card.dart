import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/util/constants.dart';
import '../../../core/util/model/dua.dart';
import '../bloc/dropdown/dropdown_bloc.dart';
import 'dua_card.dart';

class DuaCategoryCard extends StatelessWidget {
  const DuaCategoryCard(this.surah, this.index);

  final MapEntry<String, List<Dua>> surah;
  final int index;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primaryColor(context);
    final duration = AppMotion.effective(context, AppMotion.expandable);

    return Column(
      children: [
        Padding(
          padding: kPagePadding,
          child: AppCard(
            dimensional: true,
            onTap: () {
              BlocProvider.of<DropdownBloc>(context).add(ToggleDropdown());
            },
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.x4.w,
              vertical: AppSpacing.x3.h,
            ),
            child: Row(
              children: [
                Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: AppColors.softSurface(context),
                    borderRadius: BorderRadius.circular(AppRadius.small.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    index.toString(),
                    style: AppTypography.tabular(
                      Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.x3.w),
                Expanded(
                  child: LocalizedText(
                    surah.key,
                    textAlign: TextAlign.start,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                BlocBuilder<DropdownBloc, DropdownState>(
                  builder: (context, state) {
                    return AnimatedRotation(
                      turns: state.expanded ? 0.5 : 0.0,
                      duration: duration,
                      curve: AppMotion.curve,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.secondaryText(context),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        BlocBuilder<DropdownBloc, DropdownState>(
          builder: (context, state) {
            return AnimatedSize(
              duration: duration,
              curve: AppMotion.curve,
              alignment: Alignment.topCenter,
              child: state.expanded
                  ? Column(
                      children: List.generate(surah.value.length, (index) {
                        return Padding(
                          padding: index == 0
                              ? EdgeInsets.only(top: 8.h, bottom: 4.0.h)
                              : EdgeInsets.symmetric(vertical: 4.0.h),
                          child: DuaCard(surah.value[index]),
                        );
                      }),
                    )
                  : const SizedBox.shrink(),
            );
          },
        ),
      ],
    );
  }
}
