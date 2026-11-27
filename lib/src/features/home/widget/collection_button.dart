import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';

import '../../../../routes/routes.dart';
import '../../../core/design/app_design_system.dart';
import '../../utils/coming_soon_dialog.dart';
import '../model/collection.dart';

class CollectionButton extends StatelessWidget {
  const CollectionButton(this.collection, {super.key});

  final Collection collection;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.medium.r);
    final icon = switch (collection.routeName) {
      RouteGenerator.quran => Icons.menu_book_outlined,
      RouteGenerator.azkar => Icons.spa_outlined,
      RouteGenerator.tasbih => Icons.touch_app_outlined,
      RouteGenerator.qibla => Icons.explore_outlined,
      _ => null,
    };

    return AppPressableScale(
      borderRadius: radius,
      onTap: () {
        if (collection.routeName == 'Coming Soon') {
          showDialog(
            context: context,
            builder: (context) => ComingSoonDialog(),
          );
          return;
        }
        if (collection.routeName != '') {
          Navigator.of(context).pushNamed(collection.routeName);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: AppColors.softSurface(
            context,
          ).withValues(alpha: AppColors.isDark(context) ? 0.65 : 0.72),
          borderRadius: radius,
          border: Border.all(
            color: AppColors.border(context).withValues(alpha: 0.55),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null)
              Icon(icon, color: AppColors.primaryColor(context), size: 24)
            else
              SvgPicture.asset(collection.assetName, width: 24, height: 24),
            SizedBox(height: 6.h),
            LocalizedText(
              collection.title,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.text(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
