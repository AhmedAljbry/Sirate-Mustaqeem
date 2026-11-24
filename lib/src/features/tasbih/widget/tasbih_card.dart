import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sirat_e_mustaqeem/src/core/util/svg_color_filter.dart';

import '../../../core/util/bloc/tasbih/tasbih_bloc.dart';
import '../../../core/database/database_service.dart';
import '../../../core/util/bloc/database/database_bloc.dart';
import '../../../core/util/constants.dart';
import '../../../core/util/model/tasbih.dart';
import '../../bookmark/bloc/category_bloc.dart';
import '../../utils/sirat_card.dart';
import '../bloc/selected_tasbih/selected_tasbih_bloc.dart';
import '../controller/tasbih_controller.dart';
import '../screen/selected_tasbih_screen.dart';
import 'bottom_selection.dart';

class TasbihCard extends StatefulWidget {
  const TasbihCard(this.tasbih, this.index, {this.bookmarkScreen = false});

  final Tasbih tasbih;
  final int index;
  final bool bookmarkScreen;

  @override
  State<TasbihCard> createState() => _TasbihCardState();
}

class _TasbihCardState extends State<TasbihCard> {
  late final TextEditingController nameController;
  late final TextEditingController counterController;

  @override
  void initState() {
    nameController = TextEditingController();
    counterController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    nameController.dispose();
    counterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final database = context.read<DatabaseBloc>().db;
        if (database == null) return;
        final service = DatabaseService();
        final savedCount = await service.getTasbihProgress(
          database,
          widget.tasbih.id,
        );
        final countForTarget = savedCount
            .clamp(0, widget.tasbih.counter)
            .toInt();
        if (countForTarget != savedCount) {
          await service.saveTasbihProgress(
            database,
            tasbihId: widget.tasbih.id,
            currentCount: countForTarget,
          );
        }
        if (!context.mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => BlocProvider(
              create: (context) => SelectedTasbihBloc(
                widget.tasbih,
                database: database,
                initialCount: countForTarget,
              ),
              child: SelectedTasbihScreen(),
            ),
          ),
        );
      },
      child: SiratCard(
        child: Row(
          children: [
            Container(
              width: 28.w,
              height: 28.w,
              padding: EdgeInsets.symmetric(vertical: 4.w, horizontal: 8.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).primaryColor,
                  width: 2.sp,
                ),
              ),
              child: FittedBox(
                child: LocalizedText(
                  widget.index.toString(),
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: LocalizedText(
                widget.tasbih.name,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge!.copyWith(fontFamily: 'Uthman'),
              ),
            ),
            SizedBox(width: 8.w),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LocalizedText(
                  widget.tasbih.counter.toString(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                LocalizedText('counts', style: TextStyle(fontSize: 10.sp)),
              ],
            ),
            SizedBox(width: 16.w),
            GestureDetector(
              onTap: () async {
                await toggleTasbihFavorite(context, widget.tasbih);

                if (widget.bookmarkScreen) {
                  await Future.delayed(Duration.zero);

                  BlocProvider.of<CategoryBloc>(context).add(
                    UpdateFavoriteItem(
                      tasbihs: BlocProvider.of<TasbihBloc>(
                        context,
                      ).state.tasbihs,
                    ),
                  );
                }
              },
              child: SvgPicture.asset(
                widget.tasbih.favorite == 0
                    ? 'assets/images/tasbih_icon/svg/favorite.svg'
                    : 'assets/images/tasbih_icon/svg/favorite_filled.svg',
                colorFilter: svgColorFilter(Theme.of(context).primaryColor),
                width: 20.w,
              ),
            ),
            SizedBox(width: 8.w),
            GestureDetector(
              onTap: () async {
                await showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: kBottomSheetBorderRadius,
                  ),
                  builder: (context) {
                    return BottomSelection(widget.tasbih);
                  },
                );
              },
              child: SvgPicture.asset(
                'assets/images/tasbih_icon/svg/more.svg',
                colorFilter: svgColorFilter(Theme.of(context).primaryColor),
                width: 20.w,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
