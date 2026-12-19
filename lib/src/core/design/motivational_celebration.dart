import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../localization/app_localization.dart';
import '../update/app_update_service.dart';
import 'app_design_system.dart';

/// Tracks daily worship activities performed anywhere in the app so
/// "My Worship" updates automatically without manual entry.
class WorshipAutoTracker {
  WorshipAutoTracker._();

  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static Future<void> recordQuranPage(int page) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'auto_quran_pages_${_todayKey()}';
      final pages = (prefs.getStringList(key) ?? const []).toSet();
      if (pages.add(page.toString())) {
        await prefs.setStringList(key, pages.toList());
        revision.value++;
      }
    } catch (_) {}
  }

  static Future<int> getTodayQuranPagesCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'auto_quran_pages_${_todayKey()}';
      return (prefs.getStringList(key) ?? const []).length;
    } catch (_) {
      return 0;
    }
  }
}

/// Displays an interactive motivational reward banner with animated sparkles
/// and persists total earned reward points locally.
class MotivationalCelebration {
  MotivationalCelebration._();

  static const String _pointsKey = 'worship_reward_points_v1';
  static final ValueNotifier<int> pointsNotifier = ValueNotifier<int>(0);

  static String levelTitle(int points, {required bool isArabic}) {
    if (points >= 500) {
      return isArabic ? 'من السابقين للخيرات' : 'Forerunner in Good';
    }
    if (points >= 250) {
      return isArabic ? 'قدوة مثابرة' : 'Steadfast Role Model';
    }
    if (points >= 100) {
      return isArabic ? 'مجتهد في الطاعات' : 'Diligent Achiever';
    }
    if (points >= 30) {
      return isArabic ? 'مثابر على الخير' : 'Consistent Seeker';
    }
    return isArabic ? 'بداية مباركة' : 'Blessed Beginning';
  }

  static Future<int> getRewardPoints() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getInt(_pointsKey) ?? 0;
      pointsNotifier.value = value;
      return value;
    } catch (_) {
      return pointsNotifier.value;
    }
  }

  static Future<int> _incrementPoints(int delta) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final next = (prefs.getInt(_pointsKey) ?? 0) + delta;
      await prefs.setInt(_pointsKey, next);
      pointsNotifier.value = next;
      return next;
    } catch (_) {
      final next = pointsNotifier.value + delta;
      pointsNotifier.value = next;
      return next;
    }
  }

  static Future<void> show(
    BuildContext context, {
    required String titleAr,
    required String titleEn,
    required String messageAr,
    required String messageEn,
    int points = 10,
    IconData icon = Icons.emoji_events_rounded,
  }) async {
    HapticFeedback.mediumImpact();
    final totalPoints = await _incrementPoints(points);
    WorshipAutoTracker.revision.value++;
    if (!context.mounted) return;
    Future<void>.delayed(
      const Duration(seconds: 2),
      () => AppUpdateService.instance.maybeAutoPromptReview(totalPoints),
    );
    if (!context.mounted) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final isArabic = context.isArabic;
    late OverlayEntry entry;
    var removed = false;
    void dismiss() {
      if (removed) return;
      removed = true;
      entry.remove();
    }

    entry = OverlayEntry(
      builder: (_) => _CelebrationOverlay(
        title: isArabic ? titleAr : titleEn,
        message: isArabic ? messageAr : messageEn,
        pointsLabel: isArabic
            ? '+$points حسنة • المجموع: $totalPoints'
            : '+$points pts • Total: $totalPoints',
        icon: icon,
        onDismiss: dismiss,
      ),
    );
    overlay.insert(entry);
  }
}

class _CelebrationOverlay extends StatefulWidget {
  const _CelebrationOverlay({
    required this.title,
    required this.message,
    required this.pointsLabel,
    required this.icon,
    required this.onDismiss,
  });

  final String title;
  final String message;
  final String pointsLabel;
  final IconData icon;
  final VoidCallback onDismiss;

  @override
  State<_CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<_CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onDismiss();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primaryColor(context);
    final gold = AppColors.gold(context);

    return IgnorePointer(
      ignoring: false,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _SparkleBurstPainter(
                    progress: _controller.value,
                    primary: primary,
                    gold: gold,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final t = _controller.value;
                    final opacity = t < 0.12
                        ? t / 0.12
                        : t > 0.85
                        ? (1.0 - t) / 0.15
                        : 1.0;
                    final slideY = t < 0.15
                        ? (1.0 - Curves.easeOutBack.transform(t / 0.15)) * -32
                        : 0.0;
                    return Opacity(
                      opacity: opacity.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, slideY),
                        child: child,
                      ),
                    );
                  },
                  child: Material(
                    color: Colors.transparent,
                    child: GestureDetector(
                      onTap: widget.onDismiss,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 440),
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 14.h,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.deepEmerald, primary],
                          ),
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(
                            color: gold.withValues(alpha: 0.7),
                            width: 1.4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.24),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44.w,
                              height: 44.w,
                              decoration: BoxDecoration(
                                color: gold.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                                border: Border.all(color: gold, width: 1.2),
                              ),
                              child: Icon(widget.icon, color: gold, size: 24.w),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.title,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    widget.message,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontSize: 12.5.sp,
                                      height: 1.35,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 2.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: gold.withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(
                                        999,
                                      ),
                                    ),
                                    child: Text(
                                      widget.pointsLabel,
                                      style: TextStyle(
                                        color: gold,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SparkleBurstPainter extends CustomPainter {
  const _SparkleBurstPainter({
    required this.progress,
    required this.primary,
    required this.gold,
  });

  final double progress;
  final Color primary;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 0.95) return;
    final origin = Offset(size.width / 2, 70);
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    for (var i = 0; i < 18; i++) {
      final angle = (i / 18) * math.pi * 2;
      final dist = (40 + (i % 3) * 45) * Curves.easeOut.transform(progress);
      final dx = origin.dx + math.cos(angle) * dist * 1.4;
      final dy = origin.dy + math.sin(angle) * dist * 0.65 + progress * 40;
      final paint = Paint()
        ..color = (i.isEven ? gold : primary).withValues(alpha: fade * 0.85);
      canvas.drawCircle(Offset(dx, dy), (i % 3 + 2.2) * fade, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparkleBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
