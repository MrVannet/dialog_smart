import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../animations/smart_animation.dart';
import '../../themes/smart_popup_theme.dart';
import 'smart_popup.dart';

/// The route behind every dialog and sheet.
///
/// Focus is trapped inside while it is open and returns to where it was
/// afterwards. The Escape key, the back button and a tap on the barrier close
/// it when [barrierDismissible] is true.
class SmartPopupRoute<T> extends PopupRoute<T> {
  /// Creates a route.
  SmartPopupRoute({
    required this.builder,
    required this.transition,
    required SmartAnimation animation,
    required SmartAnimationTheme defaults,
    required SmartBackdrop backdrop,
    required this.barrierLabel,
    required this.themes,
    required this.barrierDismissible,
    required bool reduceMotion,
    super.settings,
  }) : barrierColor = backdrop.color.withValues(alpha: backdrop.opacity),
       transitionDuration = _duration(
         animation.duration ?? defaults.duration,
         reduceMotion,
       ),
       reverseTransitionDuration = _duration(
         animation.reverseDuration ?? defaults.reverseDuration,
         reduceMotion,
       ),
       super(
         filter: backdrop.blur > 0
             ? ui.ImageFilter.blur(sigmaX: backdrop.blur, sigmaY: backdrop.blur)
             : null,
         traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
       );

  // With reduced motion only a short fade is left.
  static Duration _duration(Duration wanted, bool reduceMotion) {
    const short = Duration(milliseconds: 120);
    return reduceMotion && wanted > short ? short : wanted;
  }

  /// Builds the popup.
  final WidgetBuilder builder;

  /// Wraps the popup in its transition.
  final Widget Function(
    BuildContext context,
    Animation<double> animation,
    Widget child,
  )
  transition;

  /// Themes of the place the popup was opened from.
  final CapturedThemes themes;

  @override
  final Color barrierColor;

  @override
  final String? barrierLabel;

  @override
  final bool barrierDismissible;

  @override
  final Duration transitionDuration;

  @override
  final Duration reverseTransitionDuration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => SmartPopupHost(
    onClose: (result) => closeSmartRoute(this, result),
    child: themes.wrap(Builder(builder: builder)),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => themes.wrap(
    Builder(builder: (context) => transition(context, animation, child)),
  );
}
