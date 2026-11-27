import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/localized_text.dart';
import 'app_design_system.dart';

/// Tactile press-and-release container with optional haptic feedback.
class AnimatedPressable extends StatefulWidget {
  const AnimatedPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scaleDown = 0.97,
    this.borderRadius,
    this.enableHaptics = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scaleDown;
  final BorderRadius? borderRadius;
  final bool enableHaptics;

  @override
  State<AnimatedPressable> createState() => _AnimatedPressableState();
}

class _AnimatedPressableState extends State<AnimatedPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _handleTap() {
    if (widget.onTap == null) return;
    if (widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    final duration = AppMotion.effective(
      context,
      _pressed ? AppMotion.buttonPress : AppMotion.buttonRelease,
    );
    final radius =
        widget.borderRadius ?? BorderRadius.circular(AppRadius.card.r);

    return AnimatedScale(
      scale: enabled && _pressed ? widget.scaleDown : 1.0,
      duration: duration,
      curve: AppMotion.curve,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: widget.onTap != null ? _handleTap : null,
          onLongPress: widget.onLongPress,
          onHighlightChanged: enabled ? _setPressed : null,
          borderRadius: radius,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Primary CTA button with press-scale feedback and smooth loading transition.
class AnimatedPrimaryButton extends StatelessWidget {
  const AnimatedPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final child = AnimatedSwitcher(
      duration: AppMotion.effective(context, AppMotion.icon),
      child: isLoading
          ? SizedBox(
              key: const ValueKey('loading'),
              width: 20.w,
              height: 20.w,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18.sp),
                  SizedBox(width: 8.w),
                ],
                LocalizedText(label),
              ],
            ),
    );

    final button = FilledButton(onPressed: effectiveOnPressed, child: child);
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Secondary outlined button with smooth state transitions.
class AnimatedSecondaryButton extends StatelessWidget {
  const AnimatedSecondaryButton({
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

/// Icon button with smooth scale and icon-swap micro-interaction.
class AnimatedIconButton extends StatelessWidget {
  const AnimatedIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.color,
    this.backgroundColor,
    this.size = 22,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;
  final Color? backgroundColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.effective(context, AppMotion.icon);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: backgroundColor != null
          ? IconButton.styleFrom(backgroundColor: backgroundColor)
          : null,
      icon: AnimatedSwitcher(
        duration: duration,
        transitionBuilder: (child, anim) => ScaleTransition(
          scale: anim,
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: Icon(
          icon,
          key: ValueKey(icon.codePoint),
          size: size,
          color: color,
        ),
      ),
    );
  }
}

/// Smoothly expandable card with rotating chevron indicator.
class AnimatedExpandableCard extends StatefulWidget {
  const AnimatedExpandableCard({
    super.key,
    required this.header,
    required this.expandedBody,
    this.initiallyExpanded = false,
    this.padding,
  });

  final Widget header;
  final Widget expandedBody;
  final bool initiallyExpanded;
  final EdgeInsetsGeometry? padding;

  @override
  State<AnimatedExpandableCard> createState() => _AnimatedExpandableCardState();
}

class _AnimatedExpandableCardState extends State<AnimatedExpandableCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.effective(context, AppMotion.expandable);
    return AppCard(
      dimensional: true,
      padding: widget.padding ?? EdgeInsets.all(AppSpacing.x4.w),
      onTap: () => setState(() => _expanded = !_expanded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: widget.header),
              AnimatedRotation(
                turns: _expanded ? 0.5 : 0.0,
                duration: duration,
                curve: AppMotion.curve,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.secondaryText(context),
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: duration,
            curve: AppMotion.curve,
            alignment: Alignment.topCenter,
            child: _expanded
                ? Padding(
                    padding: EdgeInsets.only(top: AppSpacing.x3.h),
                    child: widget.expandedBody,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Staggered list item entrance animation (capped delay for 60 FPS scrolling).
class AnimatedListItem extends StatelessWidget {
  const AnimatedListItem({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final base = AppMotion.effective(context, AppMotion.card);
    if (base == Duration.zero) return child;
    final delayMs = (index.clamp(0, 6)) * 28;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: base + Duration(milliseconds: delayMs),
      curve: AppMotion.curve,
      builder: (context, t, builtChild) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 8),
          child: builtChild,
        ),
      ),
      child: child,
    );
  }
}

/// Lightweight animated shimmer skeleton respecting reduced-motion preferences.
class AnimatedShimmerSkeleton extends StatefulWidget {
  const AnimatedShimmerSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  State<AnimatedShimmerSkeleton> createState() =>
      _AnimatedShimmerSkeletonState();
}

class _AnimatedShimmerSkeletonState extends State<AnimatedShimmerSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return AppLoadingSkeleton(
        width: widget.width,
        height: widget.height,
        borderRadius: widget.borderRadius,
      );
    }

    final baseColor = AppColors.border(context);
    return FadeTransition(
      opacity: Tween<double>(
        begin: 0.35,
        end: 0.75,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius:
              widget.borderRadius ?? BorderRadius.circular(AppRadius.small.r),
        ),
      ),
    );
  }
}

/// Animated completion checkmark badge.
class AnimatedSuccessIndicator extends StatelessWidget {
  const AnimatedSuccessIndicator({
    super.key,
    required this.completed,
    this.size = 24,
  });

  final bool completed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.effective(context, AppMotion.selection);
    final semantic = AppSemanticColors.of(context);

    return AnimatedScale(
      scale: completed ? 1.0 : 0.85,
      duration: duration,
      curve: AppMotion.curve,
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.curve,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: completed ? semantic.success : Colors.transparent,
          border: Border.all(
            color: completed ? semantic.success : AppColors.border(context),
            width: 1.5,
          ),
        ),
        child: completed
            ? Icon(Icons.check_rounded, size: size * 0.65, color: Colors.white)
            : null,
      ),
    );
  }
}
