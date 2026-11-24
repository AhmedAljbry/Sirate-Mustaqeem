import 'package:sirat_e_mustaqeem/src/core/localization/localized_text.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/app_design_system.dart';

class CustomElevatedButton extends StatelessWidget {
  final void Function() onPressed;
  final String text;
  final void Function()? onLongPress;
  final Color? backgroundColor;
  const CustomElevatedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.onLongPress,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor ?? scheme.primary,
        foregroundColor: backgroundColor == null
            ? scheme.onPrimary
            : ThemeData.estimateBrightnessForColor(backgroundColor!) ==
                  Brightness.dark
            ? Colors.white
            : AppColors.lightText,
        minimumSize: const Size(0, 48),
        alignment: Alignment.center,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
      child: LocalizedText(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelLarge!.copyWith(
          fontWeight: FontWeight.w500,
          color: backgroundColor == null
              ? scheme.onPrimary
              : ThemeData.estimateBrightnessForColor(backgroundColor!) ==
                    Brightness.dark
              ? Colors.white
              : AppColors.lightText,
        ),
      ),
    );
  }
}
