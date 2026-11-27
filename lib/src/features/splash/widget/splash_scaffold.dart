import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../routes/routes.dart';
import '../../../core/util/bloc/database/database_bloc.dart';

class SplashScaffold extends StatefulWidget {
  const SplashScaffold({super.key});

  @override
  State<SplashScaffold> createState() => _SplashScaffoldState();
}

class _SplashScaffoldState extends State<SplashScaffold>
    with TickerProviderStateMixin {
  static const _logoAsset = AssetImage('assets/brand/sirate_logo.png');

  late final AnimationController _controller;
  late final AnimationController _exitController;
  late final Animation<double> _backgroundReveal;
  late final Animation<double> _goldenGlow;
  late final Animation<double> _logoReveal;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _brandAccentReveal;
  late final Animation<double> _lightSweep;
  late final Animation<double> _exitFade;
  late final Animation<double> _exitScale;

  bool _animationStarted = false;
  bool _precached = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );

    // Phase 1 (0-400ms): Background & geometric pattern reveal
    _backgroundReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.18, curve: Curves.easeOutCubic),
    );
    // Phase 2 (300-800ms): Soft golden ambient light behind logo
    _goldenGlow = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.14, 0.38, curve: Curves.easeInOutCubic),
    );
    // Phase 3 (600-1500ms): Official logo reveal
    _logoReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.27, 0.68, curve: Curves.easeOutCubic),
    );
    _logoScale = Tween<double>(begin: 0.93, end: 1.0).animate(_logoReveal);
    _logoSlide = Tween<Offset>(
      begin: const Offset(0, 0.03),
      end: Offset.zero,
    ).animate(_logoReveal);

    // Phase 4 (1100-1900ms): Subtle brand accent settle
    _brandAccentReveal = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.50, 0.86, curve: Curves.easeOutCubic),
    );
    // Phase 5 (1800-2200ms): Refined golden light sweep across the logo
    _lightSweep = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.80, 1.0, curve: Curves.easeInOutCubic),
    );

    // Phase 6: Smooth coordinated exit
    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeInOutCubic),
    );
    _exitScale = Tween<double>(begin: 1.0, end: 1.035).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      unawaited(precacheImage(_logoAsset, context));
    }
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1.0;
      _animationStarted = true;
    } else if (!_animationStarted) {
      _animationStarted = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _exitController.dispose();
    super.dispose();
  }

  Future<void> _navigateTo(String routeName) async {
    if (_navigated || !mounted) return;
    _navigated = true;

    final reducedMotion = MediaQuery.of(context).disableAnimations;
    if (!reducedMotion) {
      // Wait for at least the logo reveal (Phase 3) to complete if DB loaded
      // ultra-fast, without adding any artificial delay if DB took longer.
      if (_controller.value < 0.72) {
        final completer = Completer<void>();
        void listener() {
          if (_controller.value >= 0.72 || !_controller.isAnimating) {
            _controller.removeListener(listener);
            if (!completer.isCompleted) completer.complete();
          }
        }

        _controller.addListener(listener);
        await completer.future;
      }
      if (!mounted) return;
      unawaited(_exitController.forward());
      await Future.delayed(const Duration(milliseconds: 220));
    }

    if (!mounted) return;
    final generated = RouteGenerator.generateRoute(
      RouteSettings(name: routeName),
    );
    if (generated is MaterialPageRoute) {
      await Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          settings: RouteSettings(name: routeName),
          transitionDuration: reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 420),
          pageBuilder: (context, animation, secondaryAnimation) =>
              generated.builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.985, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
      return;
    }

    await Navigator.of(context).pushReplacementNamed(routeName);
  }

  Future<void> _handleDatabaseState(DatabaseState state) async {
    if (state is DatabaseLoaded) {
      final results = await Future.wait([
        Permission.location.status,
        Permission.notification.status,
        SharedPreferences.getInstance(),
      ]);
      if (!mounted) return;
      final locationPermission = results[0] as PermissionStatus;
      final notificationPermission = results[1] as PermissionStatus;
      final preferences = results[2] as SharedPreferences;

      final locationPromptDismissed =
          preferences.getBool('location_permission_prompt_dismissed') ?? false;
      final notificationPromptDismissed =
          preferences.getBool('notification_permission_prompt_dismissed') ??
          false;

      if (!locationPermission.isGranted && !locationPromptDismissed) {
        await _navigateTo(RouteGenerator.locationPermission);
      } else if (!notificationPermission.isGranted &&
          !notificationPromptDismissed) {
        await _navigateTo(RouteGenerator.notificationPermission);
      } else {
        await _navigateTo(RouteGenerator.tabScreen);
      }
    } else if (state is DatabaseFailed) {
      await _navigateTo(RouteGenerator.databaseError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark
        ? const Color(0xFF02211B)
        : const Color(0xFF032D25);

    return BlocListener<DatabaseBloc, DatabaseState>(
      listener: (context, state) => unawaited(_handleDatabaseState(state)),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: baseColor,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: baseColor,
          body: FadeTransition(
            opacity: _exitFade,
            child: ScaleTransition(
              scale: _exitScale,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedBuilder(
                    animation: Listenable.merge([
                      _backgroundReveal,
                      _goldenGlow,
                    ]),
                    builder: (context, child) => RepaintBoundary(
                      child: CustomPaint(
                        painter: _SplashBackgroundPainter(
                          reveal: _backgroundReveal.value,
                          glow: _goldenGlow.value,
                          isDark: isDark,
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final side = math
                            .min(
                              math.min(
                                constraints.maxWidth * 0.78,
                                constraints.maxHeight * 0.48,
                              ),
                              356.0,
                            )
                            .toDouble();
                        final isArabic =
                            Localizations.localeOf(context).languageCode ==
                            'ar';

                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FadeTransition(
                                opacity: _logoReveal,
                                child: SlideTransition(
                                  position: _logoSlide,
                                  child: ScaleTransition(
                                    scale: _logoScale,
                                    child: Semantics(
                                      image: true,
                                      label: isArabic
                                          ? 'شعار صراط مستقيم'
                                          : 'Sirate Mustaqeem logo',
                                      child: Container(
                                        width: side,
                                        height: side,
                                        padding: EdgeInsets.all(side * 0.02),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF8F9F5),
                                          borderRadius: BorderRadius.circular(
                                            side * 0.075,
                                          ),
                                          border: Border.all(
                                            color: const Color(
                                              0xFFC9A96E,
                                            ).withValues(alpha: 0.35),
                                            width: 1.2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(
                                                alpha: 0.28,
                                              ),
                                              blurRadius: side * 0.16,
                                              offset: Offset(0, side * 0.07),
                                            ),
                                            BoxShadow(
                                              color: const Color(
                                                0xFFC9A96E,
                                              ).withValues(alpha: 0.16),
                                              blurRadius: side * 0.20,
                                              spreadRadius: side * 0.015,
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            side * 0.055,
                                          ),
                                          child: AnimatedBuilder(
                                            animation: _lightSweep,
                                            child: Image(
                                              image: _logoAsset,
                                              width: side,
                                              height: side,
                                              fit: BoxFit.contain,
                                              filterQuality: FilterQuality.high,
                                              excludeFromSemantics: true,
                                            ),
                                            builder: (context, image) =>
                                                ShaderMask(
                                                  blendMode: BlendMode.srcATop,
                                                  shaderCallback: (bounds) {
                                                    final shift =
                                                        (_lightSweep.value *
                                                            4.6) -
                                                        2.3;
                                                    return LinearGradient(
                                                      begin: Alignment(
                                                        shift,
                                                        -0.25,
                                                      ),
                                                      end: Alignment(
                                                        shift + 0.56,
                                                        0.25,
                                                      ),
                                                      colors: const [
                                                        Colors.transparent,
                                                        Color(0x55C9A96E),
                                                        Color(0x88FFF6D8),
                                                        Color(0x44C9A96E),
                                                        Colors.transparent,
                                                      ],
                                                      stops: const [
                                                        0.0,
                                                        0.34,
                                                        0.50,
                                                        0.66,
                                                        1.0,
                                                      ],
                                                    ).createShader(bounds);
                                                  },
                                                  child: image,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: side * 0.09),
                              FadeTransition(
                                opacity: _brandAccentReveal,
                                child: AnimatedBuilder(
                                  animation: _brandAccentReveal,
                                  builder: (context, child) {
                                    final lineWidth =
                                        (side * 0.36) *
                                        _brandAccentReveal.value;
                                    return Container(
                                      width: lineWidth,
                                      height: 2,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Colors.transparent,
                                            Color(0xFFC9A96E),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashBackgroundPainter extends CustomPainter {
  const _SplashBackgroundPainter({
    required this.reveal,
    required this.glow,
    required this.isDark,
  });

  final double reveal;
  final double glow;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final deep = isDark ? const Color(0xFF02211B) : const Color(0xFF032D25);
    final mid = isDark ? const Color(0xFF053D2E) : const Color(0xFF064E3B);
    final accent = isDark ? const Color(0xFF045842) : const Color(0xFF047857);

    final background = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          deep,
          Color.lerp(deep, mid, reveal)!,
          Color.lerp(deep, accent, 0.25 * reveal)!,
          deep,
        ],
        stops: const [0.0, 0.42, 0.65, 1.0],
      ).createShader(bounds);
    canvas.drawRect(bounds, background);

    // Phase 2: Soft Champagne Gold ambient light behind the logo
    if (glow > 0) {
      final center = Offset(size.width * 0.5, size.height * 0.47);
      final radius = math.min(size.width, size.height) * 0.62;
      final light = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFC9A96E).withValues(alpha: 0.22 * glow),
            const Color(0xFF047857).withValues(alpha: 0.14 * glow),
            Colors.transparent,
          ],
          stops: const [0.0, 0.44, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, light);
    }

    // Subtle sacred geometry rings & corner rosettes
    if (reveal > 0) {
      final center = Offset(size.width * 0.5, size.height * 0.47);
      final minDim = math.min(size.width, size.height);
      final ringPaint = Paint()
        ..color = const Color(0xFFC9A96E).withValues(alpha: 0.055 * reveal)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      canvas.drawCircle(center, minDim * 0.34, ringPaint);
      canvas.drawCircle(center, minDim * 0.46, ringPaint);

      final pattern = Paint()
        ..color = const Color(0xFFC9A96E).withValues(alpha: 0.075 * reveal)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      final rosetteRadius = minDim * 0.062;
      for (final x in [size.width * 0.09, size.width * 0.91]) {
        for (final y in [size.height * 0.14, size.height * 0.86]) {
          _drawRosette(canvas, Offset(x, y), rosetteRadius, pattern);
        }
      }
    }
  }

  void _drawRosette(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var point = 0; point < 16; point++) {
      final angle = -math.pi / 2 + point * math.pi / 8;
      final pointRadius = point.isEven ? radius : radius * 0.62;
      final offset = Offset(
        center.dx + math.cos(angle) * pointRadius,
        center.dy + math.sin(angle) * pointRadius,
      );
      if (point == 0) {
        path.moveTo(offset.dx, offset.dy);
      } else {
        path.lineTo(offset.dx, offset.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(center, radius * 0.36, paint);
  }

  @override
  bool shouldRepaint(covariant _SplashBackgroundPainter oldDelegate) =>
      oldDelegate.reveal != reveal ||
      oldDelegate.glow != glow ||
      oldDelegate.isDark != isDark;
}
