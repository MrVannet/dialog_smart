import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Look of glass surfaces.
@immutable
class SmartGlassTheme {
  /// Creates a glass theme.
  const SmartGlassTheme({
    this.enabled = true,
    this.reduceTransparency = false,
    this.intensity = 0.5,
    this.blur = 24,
    this.tint,
    this.tintOpacity,
    this.borderOpacity = 0.7,
    this.reflection = 0.5,
  }) : assert(intensity >= 0 && intensity <= 1),
       assert(blur >= 0);

  /// Whether glass is drawn at all. Turn it off on slow devices to get opaque
  /// surfaces.
  final bool enabled;

  /// Draws opaque surfaces for people who prefer less transparency.
  ///
  /// Flutter does not expose the system setting, so the app has to supply it.
  /// High contrast mode also turns transparency off, without this flag.
  final bool reduceTransparency;

  /// How see-through the glass is, from 0 (nearly opaque) to 1.
  ///
  /// Above the default of 0.5, check that text stays readable on your pages.
  final double intensity;

  /// Blur radius of what is behind the glass.
  final double blur;

  /// Colour of the glass. White in light mode and near-black in dark mode by
  /// default.
  final Color? tint;

  /// Opacity of [tint]. Derived from [intensity] by default.
  final double? tintOpacity;

  /// Opacity of the bright rim.
  final double borderOpacity;

  /// Strength of the light reflection at the top edge.
  final double reflection;

  /// The opacity of the tint, taking [intensity] into account.
  double get effectiveTintOpacity => tintOpacity ?? 0.94 - intensity * 0.42;

  /// A copy with some values replaced.
  SmartGlassTheme copyWith({
    bool? enabled,
    bool? reduceTransparency,
    double? intensity,
    double? blur,
    Color? tint,
    double? tintOpacity,
    double? borderOpacity,
    double? reflection,
  }) => SmartGlassTheme(
    enabled: enabled ?? this.enabled,
    reduceTransparency: reduceTransparency ?? this.reduceTransparency,
    intensity: intensity ?? this.intensity,
    blur: blur ?? this.blur,
    tint: tint ?? this.tint,
    tintOpacity: tintOpacity ?? this.tintOpacity,
    borderOpacity: borderOpacity ?? this.borderOpacity,
    reflection: reflection ?? this.reflection,
  );

  /// Interpolates between two glass themes.
  static SmartGlassTheme lerp(SmartGlassTheme a, SmartGlassTheme b, double t) =>
      SmartGlassTheme(
        enabled: t < 0.5 ? a.enabled : b.enabled,
        reduceTransparency: t < 0.5
            ? a.reduceTransparency
            : b.reduceTransparency,
        intensity: lerpDouble(a.intensity, b.intensity, t)!,
        blur: lerpDouble(a.blur, b.blur, t)!,
        tint: Color.lerp(a.tint, b.tint, t),
        tintOpacity: lerpDouble(a.tintOpacity, b.tintOpacity, t),
        borderOpacity: lerpDouble(a.borderOpacity, b.borderOpacity, t)!,
        reflection: lerpDouble(a.reflection, b.reflection, t)!,
      );
}
