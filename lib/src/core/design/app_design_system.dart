import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  static const emerald = Color(0xFF065F46);
  static const primary = Color(0xFF047857);
  static const deepEmerald = Color(0xFF064E3B);
  static const accent = Color(0xFFC9A45C);

  static const lightBackground = Color(0xFFF7F9F7);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSoftGreen = Color(0xFFEAF4EE);
  static const lightText = Color(0xFF17251E);
  static const lightSecondaryText = Color(0xFF68786F);
  static const lightBorder = Color(0xFFE2E9E4);

  static const darkBackground = Color(0xFF0C1511);
  static const darkSurface = Color(0xFF14221B);
  static const darkElevatedSurface = Color(0xFF1C3026);
  static const darkPrimary = Color(0xFF34D399);
  static const darkAccent = Color(0xFFD4B574);
  static const darkText = Color(0xFFF2F6F3);
  static const darkSecondaryText = Color(0xFFA6B7AC);
  static const darkBorder = Color(0xFF2B4034);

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
}

abstract final class AppIconSize {
  static const double small = 16;
  static const double medium = 20;
  static const double standard = 24;
  static const double large = 32;
}

abstract final class AppMotion {
  static const Duration quick = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration emphasis = Duration(milliseconds: 320);
}

abstract final class AppRadius {
  static const double small = 10;
  static const double medium = 14;
  static const double card = 20;
  static const double sheet = 24;
  static const double pill = 999;
}

abstract final class AppTypography {
  static TextTheme forBrightness(Brightness brightness) {
    final color = brightness == Brightness.dark
        ? AppColors.darkText
        : AppColors.lightText;
    return GoogleFonts.openSansTextTheme(
      const TextTheme(
        displayLarge: TextStyle(fontSize: 40, height: 1.16),
        displayMedium: TextStyle(fontSize: 34, height: 1.2),
        displaySmall: TextStyle(fontSize: 28, height: 1.22),
        headlineLarge: TextStyle(fontSize: 26, height: 1.24),
        headlineMedium: TextStyle(fontSize: 23, height: 1.28),
        headlineSmall: TextStyle(fontSize: 20, height: 1.3),
        titleLarge: TextStyle(fontSize: 18, height: 1.35),
        titleMedium: TextStyle(fontSize: 16, height: 1.4),
        titleSmall: TextStyle(fontSize: 14, height: 1.4),
        bodyLarge: TextStyle(fontSize: 16, height: 1.5),
        bodyMedium: TextStyle(fontSize: 14, height: 1.5),
        bodySmall: TextStyle(fontSize: 12, height: 1.45),
        labelLarge: TextStyle(fontSize: 14, height: 1.35),
        labelMedium: TextStyle(fontSize: 12, height: 1.35),
        labelSmall: TextStyle(fontSize: 11, height: 1.35),
      ),
    ).apply(bodyColor: color, displayColor: color);
  }
}

abstract final class AppShadows {
  static List<BoxShadow> card(Brightness brightness) => [
    BoxShadow(
      color: Colors.black.withValues(
        alpha: brightness == Brightness.dark ? 0.18 : 0.045,
      ),
      blurRadius: 18,
      offset: const Offset(0, 6),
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
