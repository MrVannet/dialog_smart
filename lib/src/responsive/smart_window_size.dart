import 'package:flutter/widgets.dart';

/// Width class of the window, following the Material 3 breakpoints.
enum SmartWindowSize {
  /// Narrower than 600: most phones in portrait.
  compact,

  /// From 600 up to 840: small tablets, unfolded foldables.
  medium,

  /// 840 and wider: tablets in landscape and desktop windows.
  expanded;

  /// The class for a logical [width].
  static SmartWindowSize fromWidth(double width) => switch (width) {
    < 600 => compact,
    < 840 => medium,
    _ => expanded,
  };

  /// The class of the current window.
  static SmartWindowSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);
}
