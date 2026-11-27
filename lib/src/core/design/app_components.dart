import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/localized_text.dart';
import 'app_design_system.dart';

/// Subtle Islamic geometric lattice (Rub el Hizb / 8-point star motif).
class IslamicPatternOverlay extends StatelessWidget {
  const IslamicPatternOverlay({
    super.key,
    this.color = Colors.white,
    this.opacity = 0.06,
    this.tileSize = 56,
  });

  final Color color;
  final double opacity;
  final double tileSize;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _IslamicGeometryPainter(
            color: color.withValues(alpha: opacity),
            tileSize: tileSize,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _IslamicGeometryPainter extends CustomPainter {
  const _IslamicGeometryPainter({required this.color, required this.tileSize});

  final Color color;
  final double tileSize;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final cols = (size.width / tileSize).ceil() + 1;
    final rows = (size.height / tileSize).ceil() + 1;
    final half = tileSize / 2;
    final r = tileSize * 0.34;

    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        final cx = col * tileSize + (row.isOdd ? half : 0);
        final cy = row * tileSize;
        final center = Offset(cx, cy);

        // First square
        final rect1 = Rect.fromCenter(
          center: center,
          width: r * 1.414,
          height: r * 1.414,
        );
        canvas.drawRect(rect1, paint);

        // Rotated 45-degree square forming an 8-point Rub el Hizb star
        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(math.pi / 4);
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: r * 1.414,
            height: r * 1.414,
          ),
          paint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _IslamicGeometryPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.tileSize != tileSize;
}

/// Tactile press-scale wrapper for interactive cards and buttons.
class AppPressableScale extends StatefulWidget {
  const AppPressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scaleDown = 0.975,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scaleDown;
  final BorderRadius? borderRadius;

  @override
  State<AppPressableScale> createState() => _AppPressableScaleState();
}

class _AppPressableScaleState extends State<AppPressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    final duration = AppMotion.effective(context, AppMotion.quick);
    final radius =
        widget.borderRadius ?? BorderRadius.circular(AppRadius.card.r);

    return AnimatedScale(
      scale: enabled && _pressed && duration != Duration.zero
          ? widget.scaleDown
          : 1.0,
      duration: duration,
      curve: AppMotion.curve,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onHighlightChanged: enabled ? _setPressed : null,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: duration,
            foregroundDecoration: BoxDecoration(
              borderRadius: radius,
              color: enabled && _pressed
                  ? AppColors.primaryColor(context).withValues(alpha: 0.08)
                  : Colors.transparent,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Unified premium surface card with subtle border and optional elevation.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.elevated = false,
    this.dimensional = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadius? borderRadius;
  final bool elevated;
  final bool dimensional;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(AppRadius.card.r);
    final bg =
        backgroundColor ??
        (elevated
            ? AppColors.elevatedSurface(context)
            : AppColors.surface(context));
    final border =
        borderColor ??
        AppColors.border(context).withValues(alpha: isDark ? 0.75 : 0.9);

    final content = Container(
      decoration: BoxDecoration(
        color: dimensional ? null : bg,
        gradient: dimensional
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.alphaBlend(
                    Colors.white.withValues(alpha: isDark ? 0.04 : 0.65),
                    bg,
                  ),
                  bg,
                ],
              )
            : null,
        borderRadius: radius,
        border: Border.all(color: border),
        boxShadow: (elevated || dimensional)
            ? AppShadows.card(brightness)
            : null,
      ),
      child: Padding(
        padding: padding ?? EdgeInsets.all(AppSpacing.card.w),
        child: child,
      ),
    );

    final bounded = dimensional ? RepaintBoundary(child: content) : content;
    final wrapped = onTap == null
        ? bounded
        : AppPressableScale(onTap: onTap, borderRadius: radius, child: bounded);

    if (margin != null) {
      return Padding(padding: margin!, child: wrapped);
    }
    return wrapped;
  }
}

/// Consistent section header with optional leading icon and trailing action.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.localizeTitle = true,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final bool localizeTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AppColors.primaryColor(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Container(
            width: 32.w,
            height: 32.w,
            decoration: BoxDecoration(
              color: AppColors.softSurface(context),
              borderRadius: BorderRadius.circular(AppRadius.small.r),
            ),
            child: Icon(icon, size: 17.sp, color: primary),
          ),
          SizedBox(width: AppSpacing.x2.w),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              localizeTitle
                  ? LocalizedText(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
              if (subtitle != null) ...[
                SizedBox(height: 2.h),
                LocalizedText(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryText(context),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Animated circular progress ring respecting reduced-motion settings.
class AppProgressRing extends StatelessWidget {
  const AppProgressRing({
    super.key,
    required this.progress,
    this.size = 52,
    this.strokeWidth = 5,
    this.color,
    this.trackColor,
    this.child,
    this.semanticsLabel,
  });

  final double progress;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final Widget? child;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0).toDouble();
    final fillColor = color ?? AppColors.primaryColor(context);
    final bgTrack =
        trackColor ??
        AppColors.border(
          context,
        ).withValues(alpha: AppColors.isDark(context) ? 0.65 : 0.75);
    final duration = AppMotion.effective(context, AppMotion.emphasis);

    return Semantics(
      label: semanticsLabel,
      value: '${(clamped * 100).round()}%',
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: clamped),
          duration: duration,
          curve: AppMotion.curve,
          builder: (context, value, _) {
            return CustomPaint(
              painter: _ProgressRingPainter(
                progress: value,
                strokeWidth: strokeWidth,
                color: fillColor,
                trackColor: bgTrack,
              ),
              child: Center(child: child),
            );
          },
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Smooth animated linear progress bar with pill corners.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.progress,
    this.height = 6,
    this.color,
    this.trackColor,
    this.semanticsLabel,
  });

  final double progress;
  final double height;
  final Color? color;
  final Color? trackColor;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0).toDouble();
    final fillColor = color ?? AppColors.primaryColor(context);
    final bgTrack = trackColor ?? AppColors.softSurface(context);
    final duration = AppMotion.effective(context, AppMotion.standard);

    return Semantics(
      label: semanticsLabel,
      value: '${(clamped * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          height: height,
          width: double.infinity,
          color: bgTrack,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: clamped),
            duration: duration,
            curve: AppMotion.curve,
            builder: (context, value, _) {
              return FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: value,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Animated integer counter for Tasbih, statistics, and badges.
class AppAnimatedCounter extends StatelessWidget {
  const AppAnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.suffix = '',
  });

  final int value;
  final TextStyle? style;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.effective(context, AppMotion.standard);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: duration,
      curve: AppMotion.curve,
      builder: (context, animatedValue, _) {
        return Text(
          '${animatedValue.round()}$suffix',
          textDirection: TextDirection.ltr,
          style: AppTypography.tabular(style),
        );
      },
    );
  }
}

/// Subtle pill badge for metadata, dates, and status labels.
class AppBadgePill extends StatelessWidget {
  const AppBadgePill({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.localize = false,
  });

  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool localize;

  @override
  Widget build(BuildContext context) {
    final fg = foregroundColor ?? AppColors.primaryColor(context);
    final bg = backgroundColor ?? AppColors.softSurface(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.sp, color: fg),
            SizedBox(width: 5.w),
          ],
          Flexible(
            child: localize
                ? LocalizedText(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Primary CTA button with consistent 48dp minimum touch target and scale feedback.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = icon != null
        ? FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 18.sp),
            label: LocalizedText(label),
          )
        : FilledButton(onPressed: onPressed, child: LocalizedText(label));

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Secondary outlined button with consistent 48dp minimum touch target.
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = icon != null
        ? OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 18.sp),
            label: LocalizedText(label),
          )
        : OutlinedButton(onPressed: onPressed, child: LocalizedText(label));

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Refined filter chip with smooth animated transition.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primaryColor(context);
    final duration = AppMotion.effective(context, AppMotion.quick);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: AnimatedContainer(
          duration: duration,
          curve: AppMotion.curve,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: selected ? primary : AppColors.surface(context),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected ? primary : AppColors.border(context),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15.sp,
                  color: selected
                      ? Theme.of(context).colorScheme.onPrimary
                      : AppColors.secondaryText(context),
                ),
                SizedBox(width: 6.w),
              ],
              LocalizedText(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected
                      ? Theme.of(context).colorScheme.onPrimary
                      : AppColors.text(context),
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Unified empty state with calm iconography and optional recovery action.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.x6.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                color: AppColors.softSurface(context),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 26.sp,
                color: iconColor ?? AppColors.primaryColor(context),
              ),
            ),
            SizedBox(height: AppSpacing.x3.h),
            LocalizedText(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null) ...[
              SizedBox(height: AppSpacing.x1.h),
              LocalizedText(
                subtitle!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.secondaryText(context),
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: AppSpacing.x4.h),
              AppSecondaryButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

/// Unified error state with calm retry action.
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Retry',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final semantic = AppSemanticColors.of(context);
    return AppEmptyState(
      icon: Icons.error_outline_rounded,
      iconColor: semantic.error,
      title: message,
      actionLabel: onRetry != null ? retryLabel : null,
      onAction: onRetry,
    );
  }
}

/// Subtle loading skeleton placeholder.
class AppLoadingSkeleton extends StatelessWidget {
  const AppLoadingSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.border(context).withValues(alpha: 0.45),
        borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.small.r),
      ),
    );
  }
}

/// Subtle entrance transition (fade + gentle upward slide) respecting reduced motion.
class AppEntrance extends StatelessWidget {
  const AppEntrance({
    super.key,
    required this.child,
    this.offsetY = 10,
    this.duration = AppMotion.card,
  });

  final Widget child;
  final double offsetY;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final effective = AppMotion.effective(context, duration);
    if (effective == Duration.zero) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: effective,
      curve: AppMotion.curve,
      builder: (context, t, builtChild) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * offsetY),
            child: builtChild,
          ),
        );
      },
      child: child,
    );
  }
}

/// Dimensional 3D-inspired achievement medal badge with specular highlight.
class AppAchievementBadge extends StatelessWidget {
  const AppAchievementBadge({
    super.key,
    required this.icon,
    required this.unlocked,
    this.size = 46,
  });

  final IconData icon;
  final bool unlocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final primary = AppColors.primaryColor(context);
    final gold = AppColors.gold(context);
    final duration = AppMotion.effective(context, AppMotion.achievement);

    return AnimatedScale(
      scale: unlocked ? 1.0 : 0.94,
      duration: duration,
      curve: AppMotion.curve,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: unlocked
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [gold.withValues(alpha: 0.92), primary],
                )
              : null,
          color: unlocked ? null : AppColors.softSurface(context),
          border: Border.all(
            color: unlocked
                ? gold.withValues(alpha: 0.65)
                : AppColors.border(context),
            width: unlocked ? 1.5 : 1,
          ),
          boxShadow: unlocked
              ? [
                  BoxShadow(
                    color: (isDark ? gold : primary).withValues(alpha: 0.24),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: size * 0.46,
          color: unlocked ? Colors.white : AppColors.secondaryText(context),
        ),
      ),
    );
  }
}
