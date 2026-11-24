import 'package:material_ui/material_ui.dart';
import 'package:sirat_e_mustaqeem/src/core/util/constants.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SiratCard extends StatelessWidget {
  const SiratCard({required this.child, this.padding, this.margin});

  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: margin ?? kPagePadding,
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding ?? EdgeInsets.all(16.w), child: child),
    );
  }
}
