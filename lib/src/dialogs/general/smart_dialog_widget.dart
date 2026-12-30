import 'package:flutter/material.dart';

import '../../animations/smart_animation.dart';
import '../../animations/smart_popup_transition.dart';
import '../../core/enums/smart_enums.dart';
import '../../core/presentation/smart_popup.dart';
import '../../core/presentation/smart_popup_route.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../themes/smart_popup_theme.dart';
import 'smart_dialog_options.dart';

/// Base class of all dialogs.
///
/// A dialog is an ordinary widget. Call [open] to open it, or place it in a
/// page to embed it. Extend this class to create your own dialogs; build a
/// `SmartDialogFrame` to get the standard look.
abstract class SmartDialogWidget<T extends Object?> extends StatelessWidget {
  /// Creates a dialog.
  const SmartDialogWidget({super.key});

  /// Presentation that suits this dialog. Options given to [open] win.
  SmartDialogOptions get defaultOptions => const SmartDialogOptions();

  /// Opens the dialog and completes with its result, or null when it is
  /// dismissed.
  Future<T?> open(BuildContext context, [SmartDialogOptions? options]) =>
      present(context, options).closed;

  /// Opens the dialog and returns a handle to close it from outside.
  SmartPopupController<T> present(
    BuildContext context, [
    SmartDialogOptions? options,
  ]) {
    final merged = (options ?? const SmartDialogOptions()).merge(
      defaultOptions,
    );
    final navigator = Navigator.of(
      context,
      rootNavigator: merged.useRootNavigator,
    );
    final theme = merged.theme ?? SmartPopupTheme.raw(context);
    final scopeStyle = merged.theme == null
        ? SmartPopupScope.maybeOf(context)?.style
        : null;
    final layout = merged.layout ?? SmartDialogLayout.centered;
    final animation =
        merged.animation ??
        switch (layout) {
          SmartDialogLayout.sidePanel => SmartAnimation.slideEnd,
          SmartDialogLayout.fullscreen => SmartAnimation.slideUp,
          SmartDialogLayout.centered =>
            theme.dialog.animation ?? theme.animation.animation,
        };
    final route = SmartPopupRoute<T>(
      settings: merged.routeSettings,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      animation: animation,
      defaults: theme.animation,
      backdrop: merged.backdrop ?? theme.backdrop,
      barrierLabel: SmartDialogLocalizations.of(context).dismiss,
      barrierDismissible: merged.barrierDismissible ?? true,
      reduceMotion:
          theme.animation.respectReducedMotion &&
          MediaQuery.disableAnimationsOf(context),
      builder: (context) => SmartPopupScope(
        theme: theme,
        style: merged.style ?? scopeStyle,
        child: _DialogPlacement(layout: layout, child: this),
      ),
      transition: (context, progress, child) => SmartPopupScope(
        theme: theme,
        child: SmartPopupTransition(
          animation: progress,
          spec: animation,
          isSheet: layout == SmartDialogLayout.sidePanel,
          allowOvershoot: false,
          child: child,
        ),
      ),
    );
    return SmartPopupController<T>(
      route,
      pushSmartRoute(navigator, route, id: merged.id),
    );
  }
}

/// Tells the frame inside a route how the dialog is placed.
class SmartDialogPlacement extends InheritedWidget {
  /// Provides the [layout].
  const SmartDialogPlacement({
    super.key,
    required this.layout,
    required super.child,
  });

  /// Where the dialog is placed.
  final SmartDialogLayout layout;

  /// The layout at [context]. Embedded dialogs are centred.
  static SmartDialogLayout of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<SmartDialogPlacement>()
          ?.layout ??
      SmartDialogLayout.centered;

  @override
  bool updateShouldNotify(SmartDialogPlacement oldWidget) =>
      layout != oldWidget.layout;
}

class _DialogPlacement extends StatelessWidget {
  const _DialogPlacement({required this.layout, required this.child});

  final SmartDialogLayout layout;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final placed = SmartDialogPlacement(layout: layout, child: child);
    // Keeps the dialog on one side of a fold or hinge.
    return DisplayFeatureSubScreen(
      child: switch (layout) {
        SmartDialogLayout.fullscreen => placed,
        SmartDialogLayout.sidePanel => Align(
          alignment: AlignmentDirectional.centerEnd,
          child: placed,
        ),
        SmartDialogLayout.centered => AnimatedPadding(
          duration: theme.motion(const Duration(milliseconds: 150)),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: SafeArea(child: Center(child: placed)),
          ),
        ),
      },
    );
  }
}
