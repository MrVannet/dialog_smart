import 'package:flutter/widgets.dart';

import '../../animations/smart_animation.dart';
import '../../core/enums/smart_enums.dart';
import '../../styles/smart_popup_style.dart';
import '../../themes/smart_popup_theme.dart';
import 'smart_sheet_controller.dart';

/// Heights a sheet snaps to, as shares of the available height.
@immutable
class SmartSnapPoints {
  /// Creates snap points in ascending [sizes].
  const SmartSnapPoints(this.sizes, {this.initialIndex = 0});

  /// Collapsed at 35%, medium at 60% and expanded at 95%, starting at medium.
  static const SmartSnapPoints standard = SmartSnapPoints([
    0.35,
    0.6,
    0.95,
  ], initialIndex: 1);

  /// Medium at 55% and expanded at 95%, starting at medium.
  static const SmartSnapPoints expandable = SmartSnapPoints([0.55, 0.95]);

  /// Shares from 0 to 1, smallest first.
  final List<double> sizes;

  /// The size the sheet opens at.
  final int initialIndex;

  /// Whether the values can be used.
  bool get isValid {
    if (sizes.isEmpty || initialIndex < 0 || initialIndex >= sizes.length) {
      return false;
    }
    for (var i = 0; i < sizes.length; i++) {
      if (sizes[i] <= 0 || sizes[i] > 1) return false;
      if (i > 0 && sizes[i] <= sizes[i - 1]) return false;
    }
    return true;
  }
}

/// How a sheet is presented. Values left out come from the sheet and the
/// theme.
@immutable
class SmartSheetOptions {
  /// Creates options.
  const SmartSheetOptions({
    this.style,
    this.animation,
    this.backdrop,
    this.isDismissible,
    this.isDraggable,
    this.dragFromContent,
    this.isFloating,
    this.showHandle,
    this.snapPoints,
    this.minHeight,
    this.maxHeight,
    this.maxWidth,
    this.layout,
    this.theme,
    this.controller,
    this.id,
    this.useRootNavigator = true,
    this.routeSettings,
  });

  /// Visual style.
  final SmartPopupStyle? style;

  /// How the sheet appears.
  final SmartAnimation? animation;

  /// The area behind the sheet.
  final SmartBackdrop? backdrop;

  /// Whether dragging down, a tap outside, the Escape key or the back button
  /// closes it. True by default.
  final bool? isDismissible;

  /// Whether the sheet follows the finger. True by default.
  final bool? isDraggable;

  /// Whether dragging the content moves the sheet when the content is
  /// scrolled to its top. True by default.
  ///
  /// Turn it off for content with pull-to-refresh; the sheet then moves by its
  /// handle and header only.
  final bool? dragFromContent;

  /// Whether the sheet keeps a distance to the edges of the screen.
  final bool? isFloating;

  /// Whether the drag handle is shown. By default it is shown on draggable
  /// sheets.
  final bool? showHandle;

  /// Heights to snap to. Without them the sheet is as tall as its content.
  final SmartSnapPoints? snapPoints;

  /// Smallest height in logical pixels.
  final double? minHeight;

  /// Largest height in logical pixels.
  final double? maxHeight;

  /// Largest width in logical pixels.
  final double? maxWidth;

  /// Where the sheet is placed. [SmartSheetLayout.bottom] by default.
  final SmartSheetLayout? layout;

  /// Theme for this sheet only.
  final SmartPopupTheme? theme;

  /// Expands, collapses and closes the sheet from outside.
  final SmartSheetController? controller;

  /// Prevents duplicates: while a popup with an equal id is showing, a second
  /// one is not opened and the call returns null at once.
  final Object? id;

  /// Whether to show it above all navigators.
  final bool useRootNavigator;

  /// Settings of the route, for navigator observers.
  final RouteSettings? routeSettings;

  /// These options, completed by [other].
  SmartSheetOptions merge(SmartSheetOptions? other) => other == null
      ? this
      : SmartSheetOptions(
          style: style ?? other.style,
          animation: animation ?? other.animation,
          backdrop: backdrop ?? other.backdrop,
          isDismissible: isDismissible ?? other.isDismissible,
          isDraggable: isDraggable ?? other.isDraggable,
          dragFromContent: dragFromContent ?? other.dragFromContent,
          isFloating: isFloating ?? other.isFloating,
          showHandle: showHandle ?? other.showHandle,
          snapPoints: snapPoints ?? other.snapPoints,
          minHeight: minHeight ?? other.minHeight,
          maxHeight: maxHeight ?? other.maxHeight,
          maxWidth: maxWidth ?? other.maxWidth,
          layout: layout ?? other.layout,
          theme: theme ?? other.theme,
          controller: controller ?? other.controller,
          id: id ?? other.id,
          useRootNavigator: useRootNavigator && other.useRootNavigator,
          routeSettings: routeSettings ?? other.routeSettings,
        );
}
