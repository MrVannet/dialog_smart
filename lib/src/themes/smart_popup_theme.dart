import 'package:flutter/material.dart';

import '../animations/smart_animation.dart';
import '../core/constants/smart_defaults.dart';
import '../design_tokens/smart_tokens.dart';
import '../styles/ios/ios_styles.dart' show IosControls;
import '../styles/smart_popup_style.dart';
import 'smart_glass_theme.dart';

/// Formats [amount] in [currencyCode], or as a plain number without one.
typedef SmartPriceFormatter = String Function(
  BuildContext context,
  num amount,
  String? currencyCode,
);

/// The area behind a popup.
@immutable
class SmartBackdrop {
  /// Creates a backdrop.
  const SmartBackdrop({
    this.color = Colors.black,
    this.opacity = 0.45,
    this.blur = 0,
  }) : assert(opacity >= 0 && opacity <= 1);

  /// Fully transparent.
  static const SmartBackdrop none = SmartBackdrop(opacity: 0);

  /// Colour before [opacity] is applied.
  final Color color;

  /// Opacity of [color].
  final double opacity;

  /// Blur radius of the page behind. Costly on slow devices, so 0 by default.
  final double blur;
}

/// Defaults for dialogs.
@immutable
class SmartDialogTheme {
  /// Creates dialog defaults.
  const SmartDialogTheme({
    this.style,
    this.animation,
    this.radius,
    this.maxWidth = 420,
    this.padding,
    this.insetPadding = const EdgeInsets.symmetric(
      horizontal: 24,
      vertical: 24,
    ),
  });

  /// Style of dialogs, if different from [SmartPopupTheme.style].
  final SmartPopupStyle? style;

  /// Animation of dialogs, if different from [SmartAnimationTheme.animation].
  final SmartAnimation? animation;

  /// Corner radius, if different from [SmartRadiusTokens.popup].
  final double? radius;

  /// Widest a centred dialog gets.
  final double maxWidth;

  /// Padding inside the dialog.
  final EdgeInsets? padding;

  /// Smallest distance to the edges of the screen.
  final EdgeInsets insetPadding;
}

/// Defaults for bottom sheets.
@immutable
class SmartBottomSheetTheme {
  /// Creates bottom sheet defaults.
  const SmartBottomSheetTheme({
    this.style,
    this.animation,
    this.radius,
    this.maxWidth = 640,
    this.panelWidth = 440,
    this.maxHeightFactor = 0.92,
    this.floatingMargin = 12,
    this.handleSize = const Size(36, 4),
    this.handleColor,
  }) : assert(maxHeightFactor > 0 && maxHeightFactor <= 1);

  /// Style of sheets, if different from [SmartPopupTheme.style].
  final SmartPopupStyle? style;

  /// Animation of sheets. [SmartAnimation.slideUp] by default.
  final SmartAnimation? animation;

  /// Corner radius, if different from [SmartRadiusTokens.popup].
  final double? radius;

  /// Widest a sheet at the bottom gets.
  final double maxWidth;

  /// Width of side panels and centred panels.
  final double panelWidth;

  /// Largest share of the available height a sheet may use.
  final double maxHeightFactor;

  /// Distance of floating sheets to the edges of the screen.
  final double floatingMargin;

  /// Size of the drag handle.
  final Size handleSize;

  /// Colour of the drag handle.
  final Color? handleColor;
}

/// Defaults for movement and haptics.
@immutable
class SmartAnimationTheme {
  /// Creates animation defaults.
  const SmartAnimationTheme({
    this.animation = SmartAnimation.scale,
    this.duration = const Duration(milliseconds: 260),
    this.reverseDuration = const Duration(milliseconds: 180),
    this.curve = Curves.easeOutCubic,
    this.reverseCurve = Curves.easeInCubic,
    this.staggerInterval = const Duration(milliseconds: 40),
    this.pressScale = 0.97,
    this.haptics = false,
    this.respectReducedMotion = true,
  });

  /// Default popup animation.
  final SmartAnimation animation;

  /// Duration for animations that do not have their own.
  final Duration duration;

  /// Reverse duration for animations that do not have their own.
  final Duration reverseDuration;

  /// Curve for animations that do not have their own.
  final Curve curve;

  /// Reverse curve for animations that do not have their own.
  final Curve reverseCurve;

  /// Delay between items of a staggered entrance.
  final Duration staggerInterval;

  /// Size of a button while it is pressed.
  final double pressScale;

  /// Whether components give haptic feedback.
  final bool haptics;

  /// Whether movement is removed when the system asks for less motion.
  final bool respectReducedMotion;
}

/// Look and behaviour of every component in the package.
///
/// Add it to the app's theme. Everything is optional. Popups look like iOS by
/// default; the other styles take their colours from the Material theme.
///
/// ```dart
/// ThemeData(
///   colorSchemeSeed: Colors.indigo,
///   extensions: const [SmartPopupTheme(style: SmartPopupStyle.liquidGlass)],
/// )
/// ```
///
/// Use [SmartPopupScope] to change a part of the app, and the `theme` option
/// to change a single popup.
@immutable
class SmartPopupTheme extends ThemeExtension<SmartPopupTheme> {
  /// Creates a theme.
  const SmartPopupTheme({
    this.style = SmartPopupStyle.ios,
    this.themeMode,
    this.colors,
    this.typography = const SmartTypographyTokens(),
    this.spacing = const SmartSpacingTokens(),
    this.radius = const SmartRadiusTokens(),
    this.shadows = const SmartShadowTokens(),
    this.glass = const SmartGlassTheme(),
    this.animation = const SmartAnimationTheme(),
    this.dialog = const SmartDialogTheme(),
    this.bottomSheet = const SmartBottomSheetTheme(),
    this.backdrop = const SmartBackdrop(),
    this.priceFormatter,
  });

  /// Default style of dialogs and sheets.
  final SmartPopupStyle style;

  /// Brightness of popups. Null follows the surrounding [Theme];
  /// [ThemeMode.system] follows the device, whatever the app does.
  final ThemeMode? themeMode;

  /// Colours. When null, they are those of iOS in the iOS style and derived from
  /// the Material colour scheme in the others.
  final SmartColorTokens? colors;

  /// Fonts and text styles.
  final SmartTypographyTokens typography;

  /// Distances.
  final SmartSpacingTokens spacing;

  /// Corner radii.
  final SmartRadiusTokens radius;

  /// Shadows.
  final SmartShadowTokens shadows;

  /// Glass surfaces.
  final SmartGlassTheme glass;

  /// Movement and haptics.
  final SmartAnimationTheme animation;

  /// Defaults for dialogs.
  final SmartDialogTheme dialog;

  /// Defaults for bottom sheets.
  final SmartBottomSheetTheme bottomSheet;

  /// The area behind popups.
  final SmartBackdrop backdrop;

  /// Replaces the built-in, locale-aware price format.
  final SmartPriceFormatter? priceFormatter;

  /// The theme that applies at [context], with all values resolved.
  static SmartResolvedTheme of(BuildContext context) =>
      SmartResolvedTheme._(context, raw(context));

  /// The theme as it was configured, without resolving colours or text.
  static SmartPopupTheme raw(BuildContext context) =>
      SmartPopupScope.maybeOf(context)?.theme ??
      Theme.of(context).extension<SmartPopupTheme>() ??
      const SmartPopupTheme();

  @override
  SmartPopupTheme copyWith({
    SmartPopupStyle? style,
    ThemeMode? themeMode,
    SmartColorTokens? colors,
    SmartTypographyTokens? typography,
    SmartSpacingTokens? spacing,
    SmartRadiusTokens? radius,
    SmartShadowTokens? shadows,
    SmartGlassTheme? glass,
    SmartAnimationTheme? animation,
    SmartDialogTheme? dialog,
    SmartBottomSheetTheme? bottomSheet,
    SmartBackdrop? backdrop,
    SmartPriceFormatter? priceFormatter,
  }) => SmartPopupTheme(
    style: style ?? this.style,
    themeMode: themeMode ?? this.themeMode,
    colors: colors ?? this.colors,
    typography: typography ?? this.typography,
    spacing: spacing ?? this.spacing,
    radius: radius ?? this.radius,
    shadows: shadows ?? this.shadows,
    glass: glass ?? this.glass,
    animation: animation ?? this.animation,
    dialog: dialog ?? this.dialog,
    bottomSheet: bottomSheet ?? this.bottomSheet,
    backdrop: backdrop ?? this.backdrop,
    priceFormatter: priceFormatter ?? this.priceFormatter,
  );

  @override
  SmartPopupTheme lerp(SmartPopupTheme? other, double t) {
    if (other == null) return this;
    final nearest = t < 0.5 ? this : other;
    return nearest.copyWith(
      colors: colors != null && other.colors != null
          ? SmartColorTokens.lerp(colors!, other.colors!, t)
          : null,
      spacing: SmartSpacingTokens.lerp(spacing, other.spacing, t),
      radius: SmartRadiusTokens.lerp(radius, other.radius, t),
      glass: SmartGlassTheme.lerp(glass, other.glass, t),
    );
  }
}

/// A [SmartPopupTheme] with its colours and text styles resolved for a place
/// in the widget tree.
class SmartResolvedTheme {
  SmartResolvedTheme._(BuildContext context, this.theme)
    : brightness = Theme.of(context).brightness,
      usesIosControls = IosControls.of(context),
      colors =
          theme.colors ??
          (IosControls.of(context)
              ? SmartColorTokens.ios(Theme.of(context).brightness)
              : SmartColorTokens.fromScheme(Theme.of(context).colorScheme)),
      _text = Theme.of(context).textTheme,
      reduceMotion =
          theme.animation.respectReducedMotion &&
          MediaQuery.disableAnimationsOf(context),
      highContrast = MediaQuery.highContrastOf(context),
      _khmer = Localizations.maybeLocaleOf(context)?.languageCode == 'km';

  /// The configured theme.
  final SmartPopupTheme theme;

  /// Whether the surroundings are light or dark.
  final Brightness brightness;

  /// Whether this place is inside a popup with iOS controls.
  final bool usesIosControls;

  /// The colours.
  final SmartColorTokens colors;

  /// Whether movement should be avoided.
  final bool reduceMotion;

  /// Whether the system asks for high contrast.
  final bool highContrast;

  final TextTheme _text;
  final bool _khmer;

  /// Distances.
  SmartSpacingTokens get spacing => theme.spacing;

  /// Corner radii.
  SmartRadiusTokens get radius => theme.radius;

  /// Shadows.
  SmartShadowTokens get shadows => theme.shadows;

  /// Movement and haptics.
  SmartAnimationTheme get animation => theme.animation;

  /// [duration], or nothing when movement should be avoided.
  Duration motion([Duration? duration]) =>
      reduceMotion ? Duration.zero : duration ?? theme.animation.duration;

  TextStyle _style(TextStyle? base, TextStyle own, TextStyle? override) {
    final tokens = theme.typography;
    return (base ?? const TextStyle())
        .merge(own)
        .copyWith(
          fontFamily: tokens.fontFamily,
          fontFamilyFallback:
              tokens.fontFamilyFallback ??
              own.fontFamilyFallback ??
              SmartDefaults.khmerFontFallback,
          // Khmer stacks marks above and below, so it needs more room.
          height: _khmer ? 1.6 : null,
          letterSpacing: _khmer ? 0 : null,
        )
        .merge(override);
  }

  /// Popup titles.
  TextStyle get title => _style(
    _text.titleLarge,
    TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: usesIosControls ? -0.45 : -0.2,
      color: colors.onSurface,
    ),
    theme.typography.title,
  );

  /// Body text.
  TextStyle get body => _style(
    _text.bodyMedium,
    TextStyle(fontSize: 15, height: 1.45, color: colors.onSurfaceMuted),
    theme.typography.body,
  );

  /// Buttons, tiles and field labels.
  TextStyle get label => _style(
    _text.labelLarge,
    TextStyle(
      fontSize: usesIosControls ? 16 : 15,
      fontWeight: FontWeight.w600,
      letterSpacing: usesIosControls ? -0.3 : 0,
      color: colors.onSurface,
    ),
    theme.typography.label,
  );

  /// Secondary, smaller text.
  TextStyle get caption => _style(
    _text.bodySmall,
    TextStyle(fontSize: 13, height: 1.35, color: colors.onSurfaceMuted),
    theme.typography.caption,
  );

  /// Prices.
  TextStyle get price => _style(
    _text.titleMedium,
    TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
      color: colors.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
    theme.typography.price,
  );
}

/// Overrides the theme or style for a part of the widget tree.
///
/// Popups opened from inside the scope use it as well.
class SmartPopupScope extends InheritedTheme {
  /// Creates a scope.
  const SmartPopupScope({
    super.key,
    this.theme,
    this.style,
    required super.child,
  });

  /// Replaces the theme.
  final SmartPopupTheme? theme;

  /// Replaces the style of dialogs and sheets.
  final SmartPopupStyle? style;

  /// The closest scope, if any.
  static SmartPopupScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SmartPopupScope>();

  @override
  Widget wrap(BuildContext context, Widget child) =>
      SmartPopupScope(theme: theme, style: style, child: child);

  @override
  bool updateShouldNotify(SmartPopupScope oldWidget) =>
      theme != oldWidget.theme || style != oldWidget.style;
}
