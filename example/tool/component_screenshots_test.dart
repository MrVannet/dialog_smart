// Renders every dialog and sheet for the galleries in ../docs.
// Run: flutter test tool/component_screenshots_test.dart
import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/data/demo.dart';
import 'package:example/data/dialog_demos.dart';
import 'package:example/data/sheet_demos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_support.dart';

/// A colourful page, so that glass has something to show.
class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC7D2FE), Color(0xFFFBCFE8), Color(0xFFFDE68A)],
        ),
      ),
      child: SizedBox.expand(),
    ),
  );
}

void main() {
  setUpAll(loadScreenshotFonts);

  void render(String folder, Demo demo) =>
      testWidgets(demo.name, (tester) async {
        await pumpForScreenshot(
          tester,
          home: const _Page(),
          size: const Size(390, 760),
          pixelRatio: 1.5,
          setUp: (app) => app.style = SmartPopupStyle.material3,
        );
        final popup = demo.build(DemoFlags(demo.flags));
        final context = tester.element(find.byType(_Page));
        if (popup is SmartDialogWidget) {
          popup.present(context);
        } else if (popup is SmartSheetWidget) {
          popup.present(context);
        }
        await settleFrames(tester);
        expect(tester.takeException(), isNull);
        await savePng(tester, '../screenshots/$folder/${demo.name}.png');
        await finish(tester);
      });

  for (final demo in dialogDemos) {
    render('dialogs', demo);
  }
  for (final demo in sheetDemos) {
    render('sheets', demo);
  }
}
