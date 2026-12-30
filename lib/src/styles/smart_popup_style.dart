import 'package:flutter/material.dart';

import '../design_tokens/smart_tokens.dart';
import '../themes/smart_glass_theme.dart';
import '../themes/smart_popup_theme.dart';
import 'ios/ios_styles.dart' as ios_styles;
import 'liquid_glass/glass_styles.dart' as glass_styles;
import 'material/material_styles.dart' as material_styles;
import 'minimal/minimal_styles.dart' as minimal_styles;

/// Describes the surface of a popup for the current theme.
typedef SmartSurfaceResolver = SmartSurfaceSpec Function(
  BuildContext context,
  SmartResolvedTheme theme,
);

/// What the surface of a popup looks like.
@immutable
class SmartSurfaceSpec {
  /// Creates a surface description.
  const SmartSurfaceSpec({
    this.color,
    this.gradient,
    this.radius,
    this.border = BorderSide.none,
    this.shadows = const [],
    this.glass,
    this.isFloating = false,
    this.isEdgeToEdge = false,
  });

  /// Background. The theme's surface colour by default.
  final Color? color;

  /// Background gradient, painted over [color].
  final Gradient? gradient;

  /// Corner radius. The theme's popup radius by default.
  final double? radius;

  /// Outline.
  final BorderSide border;

  /// Shadows.
  final List<BoxShadow> shadows;

  /// Draws the surface as glass when set.
  final SmartGlassTheme? glass;

  /// Whether sheets keep a distance to the edges of the screen.
  final bool isFloating;

  /// Whether popups span the full width without rounded corners.
  final bool isEdgeToEdge;
}

/// A visual style for dialogs and sheets.
///
/// Create your own with [SmartPopupStyle.custom]:
///
/// ```dart
/// final aurora = SmartPopupStyle.custom(
///   'aurora',
///   surface: (context, theme) => SmartSurfaceSpec(
///     gradient: LinearGradient(colors: [Colors.teal, Colors.indigo]),
///     shadows: theme.shadows.floating,
///   ),
///   brightness: Brightness.dark,
/// );
/// ```
@immutable
final class SmartPopupStyle {
  /// Creates a developer-defined style.
  const SmartPopupStyle.custom(
    this.name, {
    required this._surface,
    this.brightness,
    this.usesIosControls = false,
  });

  const SmartPopupStyle._(
    this.name,
    this._surface, {
    this.brightness,
    this.usesIosControls = false,
  });

  /// The look of iOS on every platform: glass, system colours, capsule buttons
  /// and iOS controls. The default.
  static const ios = SmartPopupStyle._(
    'ios',
    ios_styles.iosSurface,
    usesIosControls: true,
  );

  /// Glass on Apple platforms and Material 3 elsewhere.
  static const adaptive = SmartPopupStyle._(
    'adaptive',
    glass_styles.adaptiveSurface,
  );

  /// Material 3.
  static const material3 = SmartPopupStyle._(
    'material3',
    material_styles.material3Surface,
  );

  /// Material 3 Expressive: larger corners and tinted surfaces.
  static const material3Expressive = SmartPopupStyle._(
    'material3Expressive',
    material_styles.expressiveSurface,
  );

  /// Translucent glass with a bright rim and a light reflection.
  static const liquidGlass = SmartPopupStyle._(
    'liquidGlass',
    glass_styles.liquidGlassSurface,
  );

  /// Classic frosted glass: more blur, more tint, a plain border.
  static const glassmorphism = SmartPopupStyle._(
    'glassmorphism',
    glass_styles.frostedSurface,
  );

  /// Flat, with a hairline border.
  static const minimal = SmartPopupStyle._(
    'minimal',
    minimal_styles.minimalSurface,
  );

  /// Dark in both light and dark mode.
  static const premiumDark = SmartPopupStyle._(
    'premiumDark',
    minimal_styles.premiumDarkSurface,
    brightness: Brightness.dark,
  );

  /// Detached from the edges, with a deep shadow.
  static const floating = SmartPopupStyle._(
    'floating',
    minimal_styles.floatingSurface,
  );

  /// Spans the full width of the window.
  static const edgeToEdge = SmartPopupStyle._(
    'edgeToEdge',
    minimal_styles.edgeToEdgeSurface,
  );

  /// The built-in styles.
  static const List<SmartPopupStyle> values = [
    ios,
    adaptive,
    material3,
    material3Expressive,
    liquidGlass,
    glassmorphism,
    minimal,
    premiumDark,
    floating,
    edgeToEdge,
  ];

  /// Name of the style, for debugging and settings.
  final String name;

  /// Forces the popup to be light or dark. Null follows the theme.
  final Brightness? brightness;

  /// Whether buttons, fields and other controls look like those of iOS, with
  /// the colours of [SmartColorTokens.ios].
  final bool usesIosControls;

  final SmartSurfaceResolver _surface;

  /// Describes the surface at [context].
  SmartSurfaceSpec resolve(BuildContext context) =>
      _surface(context, SmartPopupTheme.of(context));

  @override
  String toString() => 'SmartPopupStyle.$name';
}
