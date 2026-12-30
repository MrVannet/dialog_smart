// Renders every dialog and sheet for ../README.md and the galleries in ../docs.
// Run: flutter test tool/component_screenshots_test.dart
import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/data/demo.dart';
import 'package:example/data/dialog_demos.dart';
import 'package:example/data/sheet_demos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_support.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  void render(String folder, Demo demo) =>
      testWidgets(demo.name, (tester) async {
        await pumpForScreenshot(
          tester,
          home: const ColourfulPage(),
          size: const Size(390, 760),
          pixelRatio: 1.5,
          setUp: (app) => app.style = SmartPopupStyle.ios,
        );
        final popup = demo.build(DemoFlags(demo.flags));
        final context = tester.element(find.byType(ColourfulPage));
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

  for (final tone in SmartTone.values) {
    for (final (kind, dialog) in [
      (
        'badge',
        SmartBadgeDialog(
          tone: tone,
          message: 'Dialog description here',
          cancelText: 'Cancel',
        ),
      ),
      (
        'header',
        SmartHeaderDialog(
          tone: tone,
          title: 'Are you sure?',
          message: 'Do you want to log out?',
          confirmText: 'Yes',
          cancelText: 'No',
        ),
      ),
    ]) {
      testWidgets('$kind ${tone.name}', (tester) async {
        await pumpForScreenshot(
          tester,
          home: const ColourfulPage(),
          size: const Size(390, 420),
          pixelRatio: 1.5,
          setUp: (app) => app.style = SmartPopupStyle.ios,
        );
        dialog.present(tester.element(find.byType(ColourfulPage)));
        await settleFrames(tester);
        expect(tester.takeException(), isNull);
        await savePng(tester, '../screenshots/$kind/${tone.name}.png');
        await finish(tester);
      });
    }
  }

  for (final (name, style, page, swiped) in [
    ('tones', SmartPopupStyle.ios, const _LightPage(), false),
    ('swipe', SmartPopupStyle.ios, const _LightPage(), true),
    ('glass', SmartPopupStyle.liquidGlass, const ColourfulPage(), false),
    ('dark', SmartPopupStyle.premiumDark, const ColourfulPage(), false),
  ]) {
    testWidgets('floating $name', (tester) async {
      await pumpForScreenshot(
        tester,
        home: page,
        size: const Size(390, 330),
        pixelRatio: 1.5,
        setUp: (app) => app.style = style,
      );
      final context = tester.element(find.byWidget(page));
      for (final (tone, title, message) in [
        (SmartTone.warning, 'Low battery', '10% left'),
        (SmartTone.success, 'Order placed', 'We will tell you when it ships'),
        (SmartTone.info, 'New message', 'Tap to read it'),
      ]) {
        SmartFloatingDialog(
          tone: tone,
          title: title,
          message: message,
          duration: null,
        ).present(context);
      }
      await settleFrames(tester);
      if (swiped) {
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('New message')),
        );
        await gesture.moveBy(const Offset(30, 0));
        await gesture.moveBy(const Offset(40, 0));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      await savePng(tester, '../screenshots/floating/$name.png');
      await finish(tester);
    });
  }
}

class _LightPage extends StatelessWidget {
  const _LightPage();

  @override
  Widget build(BuildContext context) =>
      const ColoredBox(color: Color(0xFFF7F7F8), child: SizedBox.expand());
}
