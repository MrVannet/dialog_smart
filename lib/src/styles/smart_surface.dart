import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../animations/smart_reveal.dart';
import '../themes/smart_popup_theme.dart';
import 'ios/ios_styles.dart';
import 'liquid_glass/smart_glass.dart';
import 'smart_popup_style.dart';

/// Applies the brightness and the controls that a [style] or the popup theme
/// asks for.
///
/// Only rebuilds the Material theme when it differs from the surroundings.
class SmartBrightness extends StatelessWidget {
  /// Creates the wrapper.
  const SmartBrightness({super.key, required this.style, required this.child});

  /// Style that may force a brightness.
  final SmartPopupStyle style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final child = IosControls(
      enabled: style.usesIosControls,
      child: style.usesIosControls ? IosTheme(child: this.child) : this.child,
    );
    final theme = Theme.of(context);
    final raw = SmartPopupTheme.raw(context);
    final wanted =
        style.brightness ??
        switch (raw.themeMode) {
          null => theme.brightness,
          ThemeMode.light => Brightness.light,
          ThemeMode.dark => Brightness.dark,
          ThemeMode.system => MediaQuery.platformBrightnessOf(context),
        };
    if (wanted == theme.brightness) return child;
    final data = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: theme.colorScheme.primary,
        brightness: wanted,
      ),
      platform: theme.platform,
      extensions: theme.extensions.values,
    );
    return Theme(
      data: data.copyWith(
        textTheme: theme.textTheme.apply(
          bodyColor: data.colorScheme.onSurface,
          displayColor: data.colorScheme.onSurface,
        ),
      ),
      child: child,
    );
  }
}

/// The background of a dialog or sheet, drawn in a [SmartPopupStyle].
class SmartSurface extends StatelessWidget {
  /// Creates a surface.
  const SmartSurface({
    super.key,
    required this.style,
    this.radius,
    this.borderRadius,
    required this.child,
  });

  /// The style.
  final SmartPopupStyle style;

  /// Corner radius, if the style does not define one.
  final double? radius;

  /// Shape of the corners, given the radius. All corners by default.
  final BorderRadius Function(Radius radius)? borderRadius;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) => SmartBrightness(
    style: style,
    child: Builder(builder: _buildSurface),
  );

  Widget _buildSurface(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final spec = style.resolve(context);
    final value = Radius.circular(
      spec.isEdgeToEdge ? 0 : radius ?? spec.radius ?? theme.radius.popup,
    );
    final corners = borderRadius?.call(value) ?? BorderRadius.all(value);
    final material = Material(
      type: MaterialType.transparency,
      textStyle: theme.body,
      child: child,
    );
    final reveal = SmartReveal.maybeOf(context);
    final content = reveal != null && reveal.blurContent
        ? _FocusPull(animation: reveal.animation!, child: material)
        : material;

    if (spec.glass case final glass?) {
      return SmartGlass(
        theme: glass,
        borderRadius: corners,
        shadows: spec.shadows,
        child: content,
      );
    }
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        color: spec.color ?? theme.colors.surface,
        gradient: spec.gradient,
        borderRadius: corners,
        boxShadow: spec.shadows,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: corners,
          border: theme.highContrast
              ? Border.all(color: theme.colors.onSurface)
              : spec.border == BorderSide.none
              ? null
              : Border.fromBorderSide(spec.border),
        ),
        child: ClipRRect(
          borderRadius: corners,
          child: SmartReveal(animation: null, child: content),
        ),
      ),
    );
    return reveal == null
        ? surface
        : FadeTransition(opacity: reveal.animation!, child: surface);
  }
}

class _FocusPull extends StatelessWidget {
  const _FocusPull({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final sigma = 10 * (1 - animation.value).clamp(0, 1).toDouble();
      return ImageFiltered(
        enabled: sigma > 0.01,
        imageFilter: ui.ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: TileMode.decal,
        ),
        child: child,
      );
    },
    child: child,
  );
}
