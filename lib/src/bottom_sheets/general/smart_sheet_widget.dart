import 'package:flutter/material.dart';

import '../../animations/smart_animation.dart';
import '../../animations/smart_popup_transition.dart';
import '../../core/enums/smart_enums.dart';
import '../../core/presentation/smart_popup.dart';
import '../../core/presentation/smart_popup_route.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../themes/smart_popup_theme.dart';
import 'smart_sheet_host.dart';
import 'smart_sheet_options.dart';

/// Base class of all bottom sheets.
///
/// A sheet is an ordinary widget. Call [open] to open it, or place it in a
/// page to embed it. Extend this class to create your own sheets; build a
/// `SmartSheetFrame` to get the standard look.
abstract class SmartSheetWidget<T extends Object?> extends StatelessWidget {
  /// Creates a sheet.
  const SmartSheetWidget({super.key});

  /// Presentation that suits this sheet. Options given to [open] win.
  SmartSheetOptions get defaultOptions => const SmartSheetOptions();

  /// Opens the sheet and completes with its result, or null when it is
  /// dismissed.
  Future<T?> open(BuildContext context, [SmartSheetOptions? options]) =>
      present(context, options).closed;

  /// Opens the sheet and returns a handle to close it from outside.
  SmartPopupController<T> present(
    BuildContext context, [
    SmartSheetOptions? options,
  ]) {
    final merged = (options ?? const SmartSheetOptions()).merge(defaultOptions);
    final navigator = Navigator.of(
      context,
      rootNavigator: merged.useRootNavigator,
    );
    final theme = merged.theme ?? SmartPopupTheme.raw(context);
    final style =
        merged.style ??
        (merged.theme == null
            ? SmartPopupScope.maybeOf(context)?.style
            : null) ??
        theme.bottomSheet.style ??
        theme.style;
    final spec = style.resolve(context);
    final floating =
        (merged.isFloating ?? spec.isFloating) && !spec.isEdgeToEdge;
    SmartAnimation animationFor(SmartSheetLayout layout) =>
        merged.animation ??
        switch (layout) {
          SmartSheetLayout.sidePanel => SmartAnimation.slideEnd,
          SmartSheetLayout.centered => theme.animation.animation,
          _ => theme.bottomSheet.animation ?? SmartAnimation.slideUp,
        };
    final route = SmartPopupRoute<T>(
      settings: merged.routeSettings,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      animation: animationFor(resolveSheetLayout(context, merged.layout)),
      defaults: theme.animation,
      backdrop: merged.backdrop ?? theme.backdrop,
      barrierLabel: SmartDialogLocalizations.of(context).dismiss,
      barrierDismissible: merged.isDismissible ?? true,
      reduceMotion:
          theme.animation.respectReducedMotion &&
          MediaQuery.disableAnimationsOf(context),
      builder: (context) => SmartPopupScope(
        theme: theme,
        style: style,
        child: SmartSheetHost(
          options: merged,
          isFloating: floating,
          isEdgeToEdge: spec.isEdgeToEdge,
          child: this,
        ),
      ),
      transition: (context, progress, child) {
        // Resolved again here, because the window may be resized while the
        // sheet is open.
        final layout = resolveSheetLayout(context, merged.layout);
        return SmartPopupScope(
          theme: theme,
          child: SmartPopupTransition(
            animation: progress,
            spec: animationFor(layout),
            isSheet: layout != SmartSheetLayout.centered,
            allowOvershoot: floating,
            child: child,
          ),
        );
      },
    );
    return SmartPopupController<T>(
      route,
      pushSmartRoute(navigator, route, id: merged.id),
    );
  }
}
