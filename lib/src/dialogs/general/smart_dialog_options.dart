import 'package:flutter/widgets.dart';

import '../../animations/smart_animation.dart';
import '../../core/enums/smart_enums.dart';
import '../../styles/smart_popup_style.dart';
import '../../themes/smart_popup_theme.dart';

/// How a dialog is presented. Values left out come from the dialog and the
/// theme.
@immutable
class SmartDialogOptions {
  /// Creates options.
  const SmartDialogOptions({
    this.style,
    this.animation,
    this.backdrop,
    this.barrierDismissible,
    this.layout,
    this.theme,
    this.id,
    this.useRootNavigator = true,
    this.routeSettings,
  });

  /// Visual style.
  final SmartPopupStyle? style;

  /// How the dialog appears.
  final SmartAnimation? animation;

  /// The area behind the dialog.
  final SmartBackdrop? backdrop;

  /// Whether a tap outside, the Escape key or the back button closes it.
  final bool? barrierDismissible;

  /// Where the dialog is placed.
  final SmartDialogLayout? layout;

  /// Theme for this dialog only.
  final SmartPopupTheme? theme;

  /// Prevents duplicates: while a popup with an equal id is showing, a second
  /// one is not opened and the call returns null at once.
  final Object? id;

  /// Whether to show it above all navigators.
  final bool useRootNavigator;

  /// Settings of the route, for navigator observers.
  final RouteSettings? routeSettings;

  /// These options, completed by [other].
  SmartDialogOptions merge(SmartDialogOptions? other) => other == null
      ? this
      : SmartDialogOptions(
          style: style ?? other.style,
          animation: animation ?? other.animation,
          backdrop: backdrop ?? other.backdrop,
          barrierDismissible: barrierDismissible ?? other.barrierDismissible,
          layout: layout ?? other.layout,
          theme: theme ?? other.theme,
          id: id ?? other.id,
          useRootNavigator: useRootNavigator && other.useRootNavigator,
          routeSettings: routeSettings ?? other.routeSettings,
        );
}
