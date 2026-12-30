// Internal: not exported by the package.
// ignore_for_file: public_member_api_docs

import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';

import '../../localization/smart_dialog_localizations.dart';
import '../../themes/smart_popup_theme.dart';
import '../smart_popup_style.dart';

SmartSurfaceSpec iosSurface(BuildContext context, SmartResolvedTheme theme) {
  final glass = theme.theme.glass;
  return SmartSurfaceSpec(
    // Thicker than Liquid Glass, so that coloured text stays readable.
    glass: glass.copyWith(
      tintOpacity: glass.tintOpacity ?? 0.97 - glass.intensity * 0.2,
      reflection: glass.reflection * 0.5,
    ),
    radius: 34,
    shadows: theme.shadows.floating,
    isFloating: true,
  );
}

/// Tells the widgets inside a popup whether to look like iOS controls.
class IosControls extends InheritedWidget {
  const IosControls({super.key, required this.enabled, required super.child});

  final bool enabled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IosControls>()?.enabled ??
      false;

  @override
  bool updateShouldNotify(IosControls oldWidget) =>
      enabled != oldWidget.enabled;
}

/// Gives the Material widgets inside a popup the look of iOS.
class IosTheme extends StatelessWidget {
  const IosTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    final resolved = SmartPopupTheme.of(context);
    final colors = resolved.colors;
    return Theme(
      data: base.copyWith(
        colorScheme: base.colorScheme.copyWith(
          primary: colors.primary,
          onPrimary: colors.onPrimary,
          error: colors.error,
          onError: colors.onError,
          surface: colors.surface,
          onSurface: colors.onSurface,
          onSurfaceVariant: colors.onSurfaceMuted,
          outline: colors.outline,
          outlineVariant: colors.outline,
        ),
        // iOS dims what is pressed, without ripples.
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: colors.fill,
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: colors.primary,
          selectionColor: colors.primary.withValues(alpha: 0.25),
          selectionHandleColor: colors.primary,
        ),
        chipTheme: ChipThemeData(
          shape: const StadiumBorder(),
          side: BorderSide.none,
          showCheckmark: false,
          color: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.primary
                : Color.alphaBlend(colors.fill, colors.surface),
          ),
          labelStyle: resolved.label.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: WidgetStateColor.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? colors.onPrimary
                  : colors.onSurface,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        ),
        sliderTheme: SliderThemeData(
          trackHeight: 5,
          activeTrackColor: colors.primary,
          inactiveTrackColor: colors.fill,
          thumbColor: Colors.white,
          overlayColor: colors.primary.withValues(alpha: 0.12),
          rangeThumbShape: const RoundRangeSliderThumbShape(
            enabledThumbRadius: 13,
            elevation: 3,
            pressedElevation: 3,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// A spinner in the look of the popup around it.
class SmartSpinner extends StatelessWidget {
  const SmartSpinner({
    super.key,
    this.size = 20,
    this.strokeWidth = 2.4,
    this.color,
    this.semanticsLabel,
  });

  final double size;
  final double strokeWidth;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: IosControls.of(context)
        ? Semantics(
            label: semanticsLabel,
            child: CupertinoActivityIndicator(
              radius: size / 2,
              color: color ?? SmartPopupTheme.of(context).colors.onSurfaceMuted,
            ),
          )
        : CircularProgressIndicator(
            strokeWidth: strokeWidth,
            color: color,
            semanticsLabel: semanticsLabel,
          ),
  );
}

/// The close button in the corner of a popup.
class SmartCloseButton extends StatelessWidget {
  const SmartCloseButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = SmartPopupTheme.of(context).colors;
    final ios = IosControls.of(context);
    return IconButton(
      icon: ios
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: colors.fill,
                shape: BoxShape.circle,
              ),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.close_rounded, size: 20),
              ),
            )
          : const Icon(Icons.close_rounded),
      color: colors.onSurfaceMuted,
      tooltip: SmartDialogLocalizations.of(context).close,
      onPressed: onPressed,
    );
  }
}
