import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/util/bloc/dua/dua_bloc.dart';
import '../bloc/dropdown/dropdown_bloc.dart';
import '../widget/dua_category_card.dart';

class DuaScreen extends StatelessWidget {
  const DuaScreen();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DuaBloc, DuaState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: LocalizedText('Dua')),
          body: SafeArea(
            child: ListView.builder(
              padding: EdgeInsets.only(bottom: 20.h),
              itemCount: state.duas.categorizedDuas.length + 1,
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
                                  'Supplications from the Quran',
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
                final categoryIndex = index - 1;
                return Padding(
                  padding: categoryIndex == 0
                      ? EdgeInsets.only(top: 8.h, bottom: 8.0.h)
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
