import 'dart:ui' show BlendMode, Color, ColorFilter;

/// Preserves an SVG's original colors when the requested tint is null.
ColorFilter? svgColorFilter(Color? color) {
  if (color == null) return null;
  return ColorFilter.mode(color, BlendMode.srcIn);
}
