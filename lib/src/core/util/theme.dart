import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../design/app_design_system.dart';

enum AppTheme { dark, light }

final Map<AppTheme, ThemeData> kAppThemeData = {
  AppTheme.light: _buildTheme(Brightness.light),
  AppTheme.dark: _buildTheme(Brightness.dark),
};

ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
  final background = isDark
      ? AppColors.darkBackground
      : AppColors.lightBackground;
  final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
  final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
  final accent = isDark ? AppColors.darkAccent : AppColors.accent;
  final text = isDark ? AppColors.darkText : AppColors.lightText;
  final secondaryText = isDark
      ? AppColors.darkSecondaryText
      : AppColors.lightSecondaryText;
  final scheme =
      ColorScheme.fromSeed(seedColor: primary, brightness: brightness).copyWith(
        primary: primary,
        onPrimary: isDark ? AppColors.darkBackground : Colors.white,
        primaryContainer: isDark
            ? AppColors.darkElevatedSurface
            : AppColors.lightSoftGreen,
        onPrimaryContainer: text,
        secondary: accent,
        onSecondary: AppColors.deepEmerald,
        surface: surface,
        onSurface: text,
        onSurfaceVariant: secondaryText,
        outline: border,
        outlineVariant: border,
        error: isDark ? AppColors.darkError : AppColors.lightError,
        onError: Colors.white,
      );
  final roundedInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.medium),
    borderSide: BorderSide(color: border),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    primaryColor: primary,
    scaffoldBackgroundColor: background,
    canvasColor: background,
    cardColor: surface,
    splashFactory: InkRipple.splashFactory,
    textTheme: AppTypography.forBrightness(brightness),
    extensions: [isDark ? AppSemanticColors.dark : AppSemanticColors.light],
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    dividerTheme: DividerThemeData(
      color: border,
      thickness: 1,
      space: AppSpacing.x4,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: secondaryText,
      selectedColor: primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      side: BorderSide(color: border),
      backgroundColor: surface,
      selectedColor: scheme.primaryContainer,
      checkmarkColor: primary,
    ),
    tabBarTheme: TabBarThemeData(
      indicatorSize: TabBarIndicatorSize.label,
      labelColor: primary,
      unselectedLabelColor: secondaryText,
      dividerColor: border,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      titleTextStyle: AppTypography.forBrightness(
        brightness,
      ).titleLarge?.copyWith(fontWeight: FontWeight.w700, color: text),
    ),
    cardTheme: CardThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: border.withValues(alpha: isDark ? 0.7 : 0.8)),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: surface,
      selectedItemColor: primary,
      unselectedItemColor: secondaryText,
      selectedLabelStyle: AppTypography.forBrightness(
        brightness,
      ).labelSmall?.copyWith(fontWeight: FontWeight.w700),
      unselectedLabelStyle: AppTypography.forBrightness(brightness).labelSmall,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: isDark
          ? AppColors.darkElevatedSurface
          : AppColors.lightSoftGreen,
      elevation: 0,
      height: 68,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? primary : secondaryText,
          size: 22,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return AppTypography.forBrightness(brightness).labelSmall?.copyWith(
          color: selected ? primary : secondaryText,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        );
      }),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(48, 48),
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x5,
          vertical: AppSpacing.x3,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x5,
          vertical: AppSpacing.x3,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        side: BorderSide(color: border),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x5,
          vertical: AppSpacing.x3,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x4,
        vertical: AppSpacing.x3,
      ),
      border: roundedInputBorder,
      enabledBorder: roundedInputBorder,
      focusedBorder: roundedInputBorder.copyWith(
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
      errorBorder: roundedInputBorder.copyWith(
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: roundedInputBorder.copyWith(
        borderSide: BorderSide(color: scheme.error, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark
          ? AppColors.darkElevatedSurface
          : AppColors.deepEmerald,
      contentTextStyle: TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
    ),
  );
}
