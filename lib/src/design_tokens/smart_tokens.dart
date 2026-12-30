import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../core/enums/smart_enums.dart';

/// Colours used by every component.
@immutable
class SmartColorTokens {
  /// Creates a full set of colours.
  const SmartColorTokens({
    required this.surface,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.fill,
    required this.outline,
    required this.primary,
    required this.onPrimary,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.error,
    required this.onError,
    required this.info,
    required this.onInfo,
    required this.rating,
  });

  /// Derives the colours from a Material [scheme].
  factory SmartColorTokens.fromScheme(ColorScheme scheme) {
    final dark = scheme.brightness == Brightness.dark;
    return SmartColorTokens(
      surface: scheme.surfaceContainerHigh,
      onSurface: scheme.onSurface,
      onSurfaceMuted: scheme.onSurfaceVariant,
      fill: scheme.onSurface.withValues(alpha: dark ? 0.09 : 0.055),
      outline: scheme.outlineVariant,
      primary: scheme.primary,
      onPrimary: scheme.onPrimary,
      success: dark ? const Color(0xFF6EE7A0) : const Color(0xFF166534),
      onSuccess: dark ? const Color(0xFF052E16) : Colors.white,
      warning: dark ? const Color(0xFFFCD34D) : const Color(0xFF92400E),
      onWarning: dark ? const Color(0xFF451A03) : Colors.white,
      error: scheme.error,
      onError: scheme.onError,
      info: dark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8),
      onInfo: dark ? const Color(0xFF172554) : Colors.white,
      rating: dark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
    );
  }

  /// The colours of iOS, made a little deeper where text would otherwise be
  /// hard to read. [tint] replaces the blue.
  factory SmartColorTokens.ios(Brightness brightness, {Color? tint}) {
    final dark = brightness == Brightness.dark;
    final primary =
        tint ?? (dark ? const Color(0xFF4DA6FF) : const Color(0xFF0A66E0));
    return SmartColorTokens(
      surface: dark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7),
      onSurface: dark ? Colors.white : Colors.black,
      onSurfaceMuted: dark ? const Color(0xFFAEAEB6) : const Color(0xFF55555C),
      fill: const Color(0xFF787880).withValues(alpha: dark ? 0.32 : 0.16),
      outline: dark ? const Color(0x99636368) : const Color(0x333C3C43),
      primary: primary,
      onPrimary: primary.computeLuminance() > 0.18
          ? Colors.black
          : Colors.white,
      success: dark ? const Color(0xFF4AD968) : const Color(0xFF007D2E),
      onSuccess: dark ? Colors.black : Colors.white,
      warning: dark ? const Color(0xFFFFA056) : const Color(0xFFB04A00),
      onWarning: dark ? Colors.black : Colors.white,
      error: dark ? const Color(0xFFFF6961) : const Color(0xFFD70015),
      onError: dark ? Colors.black : Colors.white,
      info: dark ? const Color(0xFF4DA6FF) : const Color(0xFF0A66E0),
      onInfo: dark ? Colors.black : Colors.white,
      rating: dark ? const Color(0xFFFFA056) : const Color(0xFFB04A00),
    );
  }

  /// Background of opaque popups.
  final Color surface;

  /// Main text and icons.
  final Color onSurface;

  /// Secondary text.
  final Color onSurfaceMuted;

  /// Subtle fill of tiles, fields and skeletons.
  final Color fill;

  /// Borders and dividers.
  final Color outline;

  /// Brand colour.
  final Color primary;

  /// Content on [primary].
  final Color onPrimary;

  /// Success.
  final Color success;

  /// Content on [success].
  final Color onSuccess;

  /// Warning.
  final Color warning;

  /// Content on [warning].
  final Color onWarning;

  /// Error and destructive actions.
  final Color error;

  /// Content on [error].
  final Color onError;

  /// Information.
  final Color info;

  /// Content on [info].
  final Color onInfo;

  /// Rating stars.
  final Color rating;

  /// The main colour for [tone].
  Color forTone(SmartTone tone) => switch (tone) {
    SmartTone.neutral => primary,
    SmartTone.info => info,
    SmartTone.success => success,
    SmartTone.warning => warning,
    SmartTone.error => error,
  };

  /// The content colour on [forTone].
  Color onTone(SmartTone tone) => switch (tone) {
    SmartTone.neutral => onPrimary,
    SmartTone.info => onInfo,
    SmartTone.success => onSuccess,
    SmartTone.warning => onWarning,
    SmartTone.error => onError,
  };

  /// A copy with some colours replaced.
  SmartColorTokens copyWith({
    Color? surface,
    Color? onSurface,
    Color? onSurfaceMuted,
    Color? fill,
    Color? outline,
    Color? primary,
    Color? onPrimary,
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? error,
    Color? onError,
    Color? info,
    Color? onInfo,
    Color? rating,
  }) => SmartColorTokens(
    surface: surface ?? this.surface,
    onSurface: onSurface ?? this.onSurface,
    onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
    fill: fill ?? this.fill,
    outline: outline ?? this.outline,
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
    error: error ?? this.error,
    onError: onError ?? this.onError,
    info: info ?? this.info,
    onInfo: onInfo ?? this.onInfo,
    rating: rating ?? this.rating,
  );

  /// Interpolates between two sets of colours.
  static SmartColorTokens lerp(
    SmartColorTokens a,
    SmartColorTokens b,
    double t,
  ) {
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return SmartColorTokens(
      surface: mix(a.surface, b.surface),
      onSurface: mix(a.onSurface, b.onSurface),
      onSurfaceMuted: mix(a.onSurfaceMuted, b.onSurfaceMuted),
      fill: mix(a.fill, b.fill),
      outline: mix(a.outline, b.outline),
      primary: mix(a.primary, b.primary),
      onPrimary: mix(a.onPrimary, b.onPrimary),
      success: mix(a.success, b.success),
      onSuccess: mix(a.onSuccess, b.onSuccess),
      warning: mix(a.warning, b.warning),
      onWarning: mix(a.onWarning, b.onWarning),
      error: mix(a.error, b.error),
      onError: mix(a.onError, b.onError),
      info: mix(a.info, b.info),
      onInfo: mix(a.onInfo, b.onInfo),
      rating: mix(a.rating, b.rating),
    );
  }
}

/// Fonts and text styles.
///
/// The styles are merged over the app's Material text theme, so only the
/// differences need to be given.
@immutable
class SmartTypographyTokens {
  /// Creates typography tokens.
  const SmartTypographyTokens({
    this.fontFamily,
    this.fontFamilyFallback,
    this.title,
    this.body,
    this.label,
    this.caption,
    this.price,
  });

  /// Font of all component text. The app's font by default.
  final String? fontFamily;

  /// Fonts tried when [fontFamily] lacks a character. Common Khmer fonts by
  /// default.
  final List<String>? fontFamilyFallback;

  /// Popup titles.
  final TextStyle? title;

  /// Body text.
  final TextStyle? body;

  /// Buttons, tiles and field labels.
  final TextStyle? label;

  /// Secondary, smaller text.
  final TextStyle? caption;

  /// Prices.
  final TextStyle? price;
}

/// Distances between and inside components.
@immutable
class SmartSpacingTokens {
  /// Creates spacing tokens.
  const SmartSpacingTokens({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
  });

  /// Extra small.
  final double xs;

  /// Small.
  final double sm;

  /// Medium.
  final double md;

  /// Large.
  final double lg;

  /// Extra large. The padding of popups.
  final double xl;

  /// Interpolates between two sets of spacing.
  static SmartSpacingTokens lerp(
    SmartSpacingTokens a,
    SmartSpacingTokens b,
    double t,
  ) => SmartSpacingTokens(
    xs: lerpDouble(a.xs, b.xs, t)!,
    sm: lerpDouble(a.sm, b.sm, t)!,
    md: lerpDouble(a.md, b.md, t)!,
    lg: lerpDouble(a.lg, b.lg, t)!,
    xl: lerpDouble(a.xl, b.xl, t)!,
  );
}

/// Corner radii.
@immutable
class SmartRadiusTokens {
  /// Creates radius tokens.
  const SmartRadiusTokens({
    this.sm = 8,
    this.md = 14,
    this.lg = 20,
    this.popup = 28,
    this.button = 16,
  });

  /// Badges and swatches.
  final double sm;

  /// Tiles and fields.
  final double md;

  /// Cards.
  final double lg;

  /// Dialogs and sheets.
  final double popup;

  /// Buttons.
  final double button;

  /// Interpolates between two sets of radii.
  static SmartRadiusTokens lerp(
    SmartRadiusTokens a,
    SmartRadiusTokens b,
    double t,
  ) => SmartRadiusTokens(
    sm: lerpDouble(a.sm, b.sm, t)!,
    md: lerpDouble(a.md, b.md, t)!,
    lg: lerpDouble(a.lg, b.lg, t)!,
    popup: lerpDouble(a.popup, b.popup, t)!,
    button: lerpDouble(a.button, b.button, t)!,
  );
}

/// Shadows, from subtle to strong.
@immutable
class SmartShadowTokens {
  /// Creates shadow tokens.
  const SmartShadowTokens({
    this.card = const [
      BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 4)),
    ],
    this.popup = const [
      BoxShadow(
        color: Color(0x1F000000),
        blurRadius: 32,
        offset: Offset(0, 12),
      ),
      BoxShadow(color: Color(0x0F000000), blurRadius: 6, offset: Offset(0, 2)),
    ],
    this.floating = const [
      BoxShadow(
        color: Color(0x33000000),
        blurRadius: 48,
        offset: Offset(0, 24),
      ),
      BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4)),
    ],
  });

  /// No shadows at all.
  static const SmartShadowTokens none = SmartShadowTokens(
    card: [],
    popup: [],
    floating: [],
  );

  /// Shadow of cards.
  final List<BoxShadow> card;

  /// Shadow of popups.
  final List<BoxShadow> popup;

  /// Shadow of the floating style.
  final List<BoxShadow> floating;
}
