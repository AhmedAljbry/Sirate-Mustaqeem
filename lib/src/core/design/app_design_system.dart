import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

export 'app_animations.dart';
export 'app_components.dart';

abstract final class AppColors {
  // Light Theme Palette
  static const emerald = Color(0xFF065F46);
  static const primary = emerald;
  static const deepEmerald = Color(0xFF064E3B);
  static const secondaryGreen = Color(0xFF10B981);
  static const accent = Color(0xFFC9A96E);

  static const lightBackground = Color(0xFFF8FAF7);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSoftGreen = Color(0xFFEAF4EE);
  static const lightText = Color(0xFF14251D);
  static const lightSecondaryText = Color(0xFF687970);
  static const lightBorder = Color(0xFFE3EAE5);

  // Dark Theme Palette
  static const darkBackground = Color(0xFF0B1511);
  static const darkSurface = Color(0xFF14231C);
  static const darkElevatedSurface = Color(0xFF1C3027);
  static const darkPrimary = Color(0xFF34D399);
  static const darkAccent = Color(0xFFD4B477);
  static const darkText = Color(0xFFF2F6F3);
  static const darkSecondaryText = Color(0xFFA6B7AC);
  static const darkBorder = Color(0xFF293D32);

  // Semantic Palette
  static const lightSuccess = Color(0xFF16845B);
  static const darkSuccess = Color(0xFF34D399);
  static const lightWarning = Color(0xFF986B16);
  static const darkWarning = Color(0xFFE9C46A);
  static const lightError = Color(0xFFB42318);
  static const darkError = Color(0xFFFF8A80);
  static const lightInfo = Color(0xFF216A8A);
  static const darkInfo = Color(0xFF7CC7E8);
  static const lightPending = Color(0xFF68786F);
  static const darkPending = Color(0xFFA6B7AC);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color primaryColor(BuildContext context) =>
      isDark(context) ? darkPrimary : emerald;

  static Color gold(BuildContext context) =>
      isDark(context) ? darkAccent : accent;

  static Color background(BuildContext context) =>
      isDark(context) ? darkBackground : lightBackground;

  static Color surface(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color elevatedSurface(BuildContext context) =>
      isDark(context) ? darkElevatedSurface : lightSurface;

  static Color softSurface(BuildContext context) =>
      isDark(context) ? darkElevatedSurface : lightSoftGreen;

  static Color text(BuildContext context) =>
      isDark(context) ? darkText : lightText;

  static Color secondaryText(BuildContext context) =>
      isDark(context) ? darkSecondaryText : lightSecondaryText;

  static Color border(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;
}

abstract final class AppSpacing {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;
  static const double x10 = 40;
  static const double page = x4;
  static const double card = x4;
  static const double sectionGap = x5;
}

abstract final class AppIconSize {
  static const double small = 16;
  static const double medium = 20;
  static const double standard = 24;
  static const double large = 32;
}

abstract final class AppMotion {
  static const Duration buttonPress = Duration(milliseconds: 100);
  static const Duration buttonRelease = Duration(milliseconds: 150);
  static const Duration quick = Duration(milliseconds: 140);
  static const Duration button = Duration(milliseconds: 120);
  static const Duration icon = Duration(milliseconds: 180);
  static const Duration selection = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration card = Duration(milliseconds: 260);
  static const Duration expandable = Duration(milliseconds: 240);
  static const Duration page = Duration(milliseconds: 300);
  static const Duration theme = Duration(milliseconds: 300);
  static const Duration emphasis = Duration(milliseconds: 340);
  static const Duration progress = Duration(milliseconds: 420);
  static const Duration achievement = Duration(milliseconds: 650);
  static const Curve curve = Curves.easeOutCubic;
  static const Curve emphasizedCurve = Curves.easeInOutCubic;

  static Duration effective(BuildContext context, Duration duration) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return Duration.zero;
    }
    return duration;
  }
}

abstract final class AppRadius {
  static const double small = 10;
  static const double medium = 14;
  static const double card = 20;
  static const double sheet = 24;
  static const double pill = 999;
}

abstract final class AppBreakpoints {
  static const double compact = 360;
  static const double tablet = 600;
  static const double maxContentWidth = 680;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compact;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tablet;
}

abstract final class AppTypography {
  static const TextTheme _baseScale = TextTheme(
    displayLarge: TextStyle(
      fontSize: 38,
      height: 1.15,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    ),
    displayMedium: TextStyle(
      fontSize: 32,
      height: 1.18,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    displaySmall: TextStyle(
      fontSize: 26,
      height: 1.22,
      fontWeight: FontWeight.w700,
    ),
    headlineLarge: TextStyle(
      fontSize: 24,
      height: 1.25,
      fontWeight: FontWeight.w700,
    ),
    headlineMedium: TextStyle(
      fontSize: 21,
      height: 1.28,
      fontWeight: FontWeight.w700,
    ),
    headlineSmall: TextStyle(
      fontSize: 19,
      height: 1.3,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: TextStyle(
      fontSize: 17,
      height: 1.35,
      fontWeight: FontWeight.w600,
    ),
    titleMedium: TextStyle(
      fontSize: 15.5,
      height: 1.4,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      height: 1.4,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(
      fontSize: 15.5,
      height: 1.5,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 1.5,
      fontWeight: FontWeight.w400,
    ),
    bodySmall: TextStyle(
      fontSize: 12.5,
      height: 1.45,
      fontWeight: FontWeight.w400,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      height: 1.3,
      fontWeight: FontWeight.w500,
    ),
  );

  static TextTheme forBrightness(
    Brightness brightness, {
    bool isArabic = false,
  }) {
    final color = brightness == Brightness.dark
        ? AppColors.darkText
        : AppColors.lightText;
    return _baseScale.apply(
      fontFamilyFallback: isArabic
          ? const ['Noto Sans Arabic', 'sans-serif']
          : null,
      bodyColor: color,
      displayColor: color,
    );
  }

  static TextStyle quranStyle(
    BuildContext context, {
    double? fontSize,
    Color? color,
    double height = 1.9,
  }) {
    return TextStyle(
      fontFamily: 'Uthman',
      fontSize: fontSize ?? 22.sp,
      height: height,
      color: color ?? AppColors.text(context),
    );
  }

  static TextStyle tabular(TextStyle? style) {
    return (style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

abstract final class AppShadows {
  static List<BoxShadow> card(Brightness brightness) => [
    BoxShadow(
      color: Colors.black.withValues(
        alpha: brightness == Brightness.dark ? 0.22 : 0.04,
      ),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> elevated(Brightness brightness) => [
    BoxShadow(
      color: Colors.black.withValues(
        alpha: brightness == Brightness.dark ? 0.30 : 0.07,
      ),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ];
}

class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.completed,
    required this.pending,
    required this.disabled,
  });

  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color completed;
  final Color pending;
  final Color disabled;

  static AppSemanticColors of(BuildContext context) =>
      Theme.of(context).extension<AppSemanticColors>() ??
      (AppColors.isDark(context) ? dark : light);

  static const light = AppSemanticColors(
    success: AppColors.lightSuccess,
    warning: AppColors.lightWarning,
    error: AppColors.lightError,
    info: AppColors.lightInfo,
    completed: AppColors.lightSuccess,
    pending: AppColors.lightPending,
    disabled: AppColors.lightBorder,
  );

  static const dark = AppSemanticColors(
    success: AppColors.darkSuccess,
    warning: AppColors.darkWarning,
    error: AppColors.darkError,
    info: AppColors.darkInfo,
    completed: AppColors.darkSuccess,
    pending: AppColors.darkPending,
    disabled: AppColors.darkBorder,
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
    Color? completed,
    Color? pending,
    Color? disabled,
  }) => AppSemanticColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    error: error ?? this.error,
    info: info ?? this.info,
    completed: completed ?? this.completed,
    pending: pending ?? this.pending,
    disabled: disabled ?? this.disabled,
  );

  @override
  AppSemanticColors lerp(
    covariant ThemeExtension<AppSemanticColors>? other,
    double t,
  ) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
      completed: Color.lerp(completed, other.completed, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
    );
  }
}
