import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart'
    show AlignedGridView;
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_design_system.dart';
import '../../../core/localization/localized_text.dart';
import '../../services/model/service_entry.dart';

class CollectionCard extends StatelessWidget {
  const CollectionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(12) / 12;
    return AppCard(
      dimensional: true,
      padding: EdgeInsets.all(AppSpacing.x4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppSectionHeader(
            icon: Icons.grid_view_rounded,
            title: 'All services',
          ),
          SizedBox(height: AppSpacing.x3.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / (108 * textScale))
                  .floor()
                  .clamp(2, 4);
              return AlignedGridView.count(
                crossAxisCount: columns,
                crossAxisSpacing: AppSpacing.x2.w,
                mainAxisSpacing: AppSpacing.x2.h,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: serviceCatalog.length,
                itemBuilder: (context, index) {
                  final service = serviceCatalog[index];
                  return AppCard(
                    onTap: () => service.open(context),
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.x2.w,
                      vertical: AppSpacing.x3.h,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.softSurface(context),
                            borderRadius: BorderRadius.circular(
                              AppRadius.small.r,
                            ),
                          ),
                          child: Icon(
                            service.icon,
                            size: 21.sp,
                            color: AppColors.primaryColor(context),
                          ),
                        ),
                        SizedBox(height: AppSpacing.x2.h),
                        LocalizedText(
                          service.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
