import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../animations/smart_reveal.dart';
import '../../themes/smart_glass_theme.dart';
import '../../themes/smart_popup_theme.dart';

/// Marks the inside of a glass surface.
///
/// Glass inside glass only draws a tint. Blurring twice costs a lot and looks
/// muddy.
class _InsideGlass extends InheritedWidget {
  const _InsideGlass({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InsideGlass>() != null;

  @override
  bool updateShouldNotify(_InsideGlass oldWidget) => false;
}

/// A glass surface drawn with Flutter's own blur, gradients and shadows.
///
/// It turns opaque when transparency is disabled in the [SmartGlassTheme] or
/// when the system asks for high contrast.
///
/// When several glass surfaces are visible at once, put a [BackdropGroup]
/// above them so that they share one blur pass.
class SmartGlass extends StatelessWidget {
  /// Creates a glass surface.
  const SmartGlass({
    super.key,
    this.theme,
    this.borderRadius,
    this.padding = EdgeInsets.zero,
    this.shadows,
    required this.child,
  });

  /// Look of the glass. Taken from the popup theme by default.
  final SmartGlassTheme? theme;

  /// Corners. The theme's card radius by default.
  final BorderRadius? borderRadius;

  /// Padding around [child].
  final EdgeInsetsGeometry padding;

  /// Shadows around the glass. The theme's card shadow by default.
  final List<BoxShadow>? shadows;

  /// The content.
  final Widget child;

  /// Whether glass would be see-through at [context].
  static bool isTransparent(BuildContext context, [SmartGlassTheme? theme]) {
    final glass = theme ?? SmartPopupTheme.raw(context).glass;
    return glass.enabled &&
        !glass.reduceTransparency &&
        !MediaQuery.highContrastOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final resolved = SmartPopupTheme.of(context);
    final glass = theme ?? resolved.theme.glass;
    final dark = resolved.brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(resolved.radius.lg);
    final shadow = shadows ?? resolved.shadows.card;
    final transparent = isTransparent(context, glass);
    final nested = _InsideGlass.of(context);
    final reveal = SmartReveal.maybeOf(context);
    final content = _InsideGlass(
      child: SmartReveal(
        animation: null,
        child: Padding(padding: padding, child: child),
      ),
    );

    if (!transparent) {
      final base = resolved.colors.surface;
      final surface = DecoratedBox(
        decoration: BoxDecoration(
          color: glass.tint == null
              ? base
              : Color.alphaBlend(glass.tint!.withValues(alpha: 0.12), base),
          borderRadius: radius,
          border: Border.all(
            color: resolved.highContrast
                ? resolved.colors.onSurface
                : resolved.colors.outline,
          ),
          boxShadow: nested ? null : shadow,
        ),
        child: ClipRRect(borderRadius: radius, child: content),
      );
      return reveal == null
          ? surface
          : FadeTransition(opacity: reveal.animation!, child: surface);
    }

    final tint = glass.tint ?? (dark ? const Color(0xFF17171C) : Colors.white);
    final opacity = nested ? (dark ? 0.35 : 0.4) : glass.effectiveTintOpacity;

    Widget build(double t, Widget child) {
      final painted = CustomPaint(
        painter: _GlassFillPainter(
          radius: radius,
          tint: tint.withValues(alpha: opacity * t),
          reflection: glass.reflection * t * (dark ? 0.16 : 0.55),
        ),
        foregroundPainter: _GlassRimPainter(
          radius: radius,
          color: Colors.white.withValues(
            alpha: glass.borderOpacity * t * (dark ? 0.45 : 1),
          ),
          edge: Colors.black.withValues(alpha: (dark ? 0.3 : 0.07) * t),
        ),
        child: child,
      );
      final sigma = glass.blur * t;
      return CustomPaint(
        painter: nested ? null : _OuterShadowPainter(radius, shadow, t),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter.grouped(
            enabled: !nested && sigma > 0.01,
            filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: painted,
          ),
        ),
      );
    }

    if (reveal == null) return RepaintBoundary(child: build(1, content));
    final animation = reveal.animation!;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) =>
          build(animation.value.clamp(0, 1).toDouble(), child!),
      child: FadeTransition(opacity: animation, child: content),
    );
  }
}

class _GlassFillPainter extends CustomPainter {
  const _GlassFillPainter({
    required this.radius,
    required this.tint,
    required this.reflection,
  });

  final BorderRadius radius;
  final Color tint;
  final double reflection;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = tint);
    if (reflection <= 0) return;
    // Light falls in from the top left and leaves a faint glow at the bottom.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          [
            Colors.white.withValues(alpha: reflection),
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: reflection * 0.4),
          ],
          const [0, 0.35, 0.75, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_GlassFillPainter old) =>
      tint != old.tint || reflection != old.reflection || radius != old.radius;
}

class _GlassRimPainter extends CustomPainter {
  const _GlassRimPainter({
    required this.radius,
    required this.color,
    required this.edge,
  });

  final BorderRadius radius;
  final Color color;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..drawRRect(
        radius.toRRect(rect).deflate(0.25),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = edge,
      )
      ..drawRRect(
        radius.toRRect(rect).deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..shader = ui.Gradient.linear(
            rect.topLeft,
            rect.bottomRight,
            [
              color,
              color.withValues(alpha: color.a * 0.2),
              color.withValues(alpha: color.a * 0.55),
            ],
            const [0, 0.5, 1],
          ),
      );
  }

  @override
  bool shouldRepaint(_GlassRimPainter old) =>
      color != old.color || edge != old.edge || radius != old.radius;
}

/// Paints shadows only outside the shape, so they do not darken the glass.
class _OuterShadowPainter extends CustomPainter {
  const _OuterShadowPainter(this.radius, this.shadows, this.opacity);

  final BorderRadius radius;
  final List<BoxShadow> shadows;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (shadows.isEmpty || opacity == 0) return;
    final shape = radius.toRRect(Offset.zero & size);
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect((Offset.zero & size).inflate(160))
          ..addRRect(shape),
      );
    for (final shadow in shadows) {
      canvas.drawRRect(
        shape.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint()
          ..color = shadow.color.withValues(alpha: shadow.color.a * opacity),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OuterShadowPainter old) =>
      opacity != old.opacity || radius != old.radius || shadows != old.shadows;
}
