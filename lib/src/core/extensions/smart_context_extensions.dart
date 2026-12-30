import 'package:flutter/widgets.dart';

import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../responsive/smart_window_size.dart';
import '../../themes/smart_popup_theme.dart';
import '../presentation/smart_popup.dart';

/// Shortcuts for building your own popup content.
extension SmartContextExtensions on BuildContext {
  /// The resolved popup theme.
  SmartResolvedTheme get smartTheme => SmartPopupTheme.of(this);

  /// The texts for the current locale.
  SmartDialogLocalizations get smartTexts => SmartDialogLocalizations.of(this);

  /// Formats for the current locale.
  SmartFormat get smartFormat => SmartFormat.of(this);

  /// The width class of the window.
  SmartWindowSize get smartWindowSize => SmartWindowSize.of(this);

  /// Closes the popup around this context. See [SmartPopup.close].
  void closePopup<T extends Object?>([T? result]) =>
      SmartPopup.close<T>(this, result);
}
