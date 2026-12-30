import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// Names of all popups.
final List<String> popupNames = [...allDialogs().keys, ...allSheets().keys];

/// Opens the popup called [name].
Future<void> openByName(
  WidgetTester tester,
  BuildContext context,
  String name,
) {
  final dialog = allDialogs()[name];
  dialog != null
      ? dialog.present(context)
      : allSheets()[name]!.present(context);
  return settle(tester);
}

/// Opens every popup in one environment. A layout overflow, a failed assertion
/// or any other error fails the test.
void matrix(
  String description,
  Size size, {
  SmartPopupTheme theme = const SmartPopupTheme(
    style: SmartPopupStyle.material3,
  ),
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en'),
  double textScale = 1,
  TextDirection? direction,
  bool reduceMotion = false,
  bool highContrast = false,
  double keyboard = 0,
}) => group(description, () {
  for (final name in popupNames) {
    testWidgets(name, (tester) async {
      setSize(tester, size);
      if (keyboard > 0) {
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      }
      final context = await pumpHost(
        tester,
        theme: theme,
        brightness: brightness,
        locale: locale,
        textScale: textScale,
        direction: direction,
        reduceMotion: reduceMotion,
        highContrast: highContrast,
      );
      await openByName(tester, context, name);
      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is SmartDialogFrame ||
              w is SmartSheetFrame ||
              w is SmartFloatingDialog,
        ),
        findsWidgets,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
});
