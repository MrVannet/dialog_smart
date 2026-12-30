import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/data/component_demos.dart';
import 'package:example/data/dialog_demos.dart';
import 'package:example/data/sheet_demos.dart';
import 'package:example/screens/gallery_screen.dart';
import 'package:example/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  for (final demo in [...dialogDemos, ...sheetDemos, ...componentDemos]) {
    for (final size in const [Size(390, 844), Size(1280, 900)]) {
      testWidgets('${demo.name} at ${size.width.round()}', (tester) async {
        await pumpApp(
          tester,
          home: ShowcaseScreen(demo: demo),
          size: size,
        );
        expect(find.text('Preview'), findsOneWidget);
        expect(tester.takeException(), isNull);

        final open = find.widgetWithText(FilledButton, 'Open');
        if (open.evaluate().isNotEmpty) {
          await tapOn(tester, open);
          expect(tester.takeException(), isNull);
          if (demo.name == 'SmartFloatingDialog') {
            // Going back leaves the page, not the message.
            await tester.tap(find.byTooltip('Close').last);
          } else {
            // The popup is on top of the page. Leave it like Escape does.
            tester.state<NavigatorState>(find.byType(Navigator).first).pop();
          }
          await settle(tester);
          expect(find.byKey(const ValueKey('result')), findsOneWidget);
        }
        // Every switch works and changes the source code.
        for (final flag in demo.flags.keys) {
          final before = _code(tester);
          await tapOn(tester, find.widgetWithText(SwitchListTile, flag));
          expect(_code(tester), isNot(before), reason: flag);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a GIF plays in the badge', (tester) async {
    // A picture from an earlier test would wait for the clock of that test.
    imageCache
      ..clear()
      ..clearLiveImages();
    Future<Set<int>> frames({required bool reduceMotion}) async {
      final seen = <int>{};
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduceMotion),
            child: SmartBadgeDialog(
              icon: ClipOval(
                child: Image.asset(
                  'assets/animations/bell.gif',
                  frameBuilder: (context, child, frame, _) {
                    if (frame != null) seen.add(frame);
                    return child;
                  },
                ),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 12; i++) {
        // Frames are decoded in real time.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      return seen;
    }

    expect(await frames(reduceMotion: false), hasLength(greaterThan(3)));
    expect(await frames(reduceMotion: true), hasLength(lessThan(2)));
  });

  test('every kind of popup is in a gallery', () {
    expect(dialogDemos.map((demo) => demo.name).toSet(), hasLength(37));
    expect(sheetDemos.map((demo) => demo.name).toSet(), hasLength(24));
    expect(SmartPopupStyle.values, hasLength(10));
  });
}

String? _code(WidgetTester tester) {
  final block = find.byType(CodeBlock, skipOffstage: false);
  return block.evaluate().isEmpty
      ? 'not built ${DateTime.now().microsecondsSinceEpoch}'
      : tester.widget<CodeBlock>(block).code;
}
