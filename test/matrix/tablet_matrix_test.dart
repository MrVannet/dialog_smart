import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';
import 'matrix.dart';

void main() {
  matrix(
    'tablet, dark glass',
    const Size(820, 1180),
    theme: const SmartPopupTheme(style: SmartPopupStyle.liquidGlass),
    brightness: Brightness.dark,
  );

  group('embedded in a page', () {
    for (final name in popupNames) {
      testWidgets(name, (tester) async {
        setSize(tester, const Size(500, 1400));
        await pumpHost(
          tester,
          child: Center(child: allDialogs()[name] ?? allSheets()[name]!),
        );
        await settle(tester);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  });
}
