import 'dart:async';

import 'package:flutter/material.dart';

/// Closes and inspects popups.
abstract final class SmartPopup {
  static final Expando<Map<Object, Route<Object?>>> _open = Expando();

  /// Closes the popup that contains [context] and completes it with [result].
  ///
  /// Only that popup is closed, even if another one is on top of it. Does
  /// nothing when it is already closing, or when [context] is not in a popup,
  /// so embedded components never pop the page they are on.
  static void close<T extends Object?>(BuildContext context, [T? result]) {
    context.getInheritedWidgetOfExactType<SmartPopupHost>()?.onClose(result);
  }

  /// Whether [context] is inside a popup.
  static bool contains(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SmartPopupHost>() != null;

  /// Whether the popup that was opened with [id] is showing.
  static bool isShowing(
    BuildContext context,
    Object id, {
    bool useRootNavigator = true,
  }) =>
      _open[Navigator.of(context, rootNavigator: useRootNavigator)]?[id]
          ?.isActive ??
      false;

  /// Closes the popup that was opened with [id], if it is showing.
  static void dismiss(
    BuildContext context,
    Object id, {
    Object? result,
    bool useRootNavigator = true,
  }) {
    final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
    final route = _open[navigator]?[id];
    if (route != null) closeSmartRoute(route, result);
  }
}

/// Connects the content of a popup to whatever shows it.
///
/// Wrap an embedded dialog in it to be told when one of its actions would
/// close it:
///
/// ```dart
/// SmartPopupHost(
///   onClose: (result) => debugPrint('$result'),
///   child: const SmartConfirmDialog(title: 'Delete?'),
/// )
/// ```
class SmartPopupHost extends InheritedWidget {
  /// Creates a host.
  const SmartPopupHost({
    super.key,
    required this.onClose,
    required super.child,
  });

  /// Called with the result when the content closes itself.
  final ValueChanged<Object?> onClose;

  @override
  bool updateShouldNotify(SmartPopupHost oldWidget) => false;
}

/// Closes [route] once, wherever it is in the stack.
void closeSmartRoute(Route<Object?> route, [Object? result]) {
  final navigator = route.navigator;
  if (navigator == null || !route.isActive) return;
  if (route.isCurrent) {
    navigator.pop(result);
  } else {
    navigator.removeRoute(route, result);
  }
}

/// Pushes [route]. With an [id] that is already showing, nothing is pushed and
/// the result is null.
Future<T?> pushSmartRoute<T extends Object?>(
  NavigatorState navigator,
  Route<T> route, {
  Object? id,
}) async {
  if (id == null) return navigator.push(route);
  final open = SmartPopup._open[navigator] ??= {};
  if (open.containsKey(id)) return null;
  open[id] = route;
  // Freed as soon as the popup starts to close, so that it can be reopened
  // from the code that awaits it.
  unawaited(route.popped.whenComplete(() => open.remove(id)));
  return navigator.push(route);
}

/// A handle on a popup that the host app closes, such as a loading dialog.
class SmartPopupController<T extends Object?> {
  /// Wraps a pushed route and the future of its result.
  SmartPopupController(this._route, this.closed);

  final Route<Object?> _route;

  /// Completes with the result when the popup has closed.
  final Future<T?> closed;

  /// Whether the popup is showing.
  bool get isShowing => _route.isActive;

  /// Closes the popup. Safe to call more than once.
  void close([T? result]) => closeSmartRoute(_route, result);
}
