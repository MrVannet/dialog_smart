import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../themes/smart_popup_theme.dart';

/// Accessibility helpers used by the components.
abstract final class SmartAccessibility {
  /// Whether movement should be avoided at [context].
  static bool reduceMotion(BuildContext context) =>
      SmartPopupTheme.raw(context).animation.respectReducedMotion &&
      MediaQuery.disableAnimationsOf(context);

  /// Whether text is so large that side-by-side layouts should stack.
  static bool hasLargeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(16) > 22;

  /// Gives light haptic feedback, if the theme allows it.
  static void lightImpact(BuildContext context) {
    if (SmartPopupTheme.raw(context).animation.haptics) {
      HapticFeedback.lightImpact();
    }
  }

  /// Gives the feedback for changing a selection, if the theme allows it.
  static void selectionClick(BuildContext context) {
    if (SmartPopupTheme.raw(context).animation.haptics) {
      HapticFeedback.selectionClick();
    }
  }
}

/// Reads its content out when it changes, without moving the focus.
class SmartLiveRegion extends StatelessWidget {
  /// Creates a live region.
  const SmartLiveRegion({super.key, this.label, required this.child});

  /// Read instead of the content.
  final String? label;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: label,
    child: label == null ? child : ExcludeSemantics(child: child),
  );
}
