import 'dart:async';

import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  final card = find.byType(SmartFloatingDialog);

  testWidgets('shows its text at the top and closes itself', (tester) async {
    final context = await pumpHost(tester);
    Object? result = 'open';
    unawaited(
      SmartDialog.floating(
        context,
        title: 'Saved',
        message: 'All good',
      ).then((value) => result = value),
    );
    await settle(tester);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('All good'), findsOneWidget);
    expect(tester.getTopLeft(card).dy, 12);
    await tester.pump(const Duration(seconds: 2));
    expect(result, 'open');
    await tester.pump(const Duration(seconds: 2));
    expect(result, isNull);
    await settle(tester);
    expect(card, findsNothing);
  });

  testWidgets('the page can still be used, and going back leaves it', (
    tester,
  ) async {
    var taps = 0;
    final context = await pumpHost(
      tester,
      child: Column(
        children: [
          const SizedBox(height: 200),
          TextButton(onPressed: () => taps++, child: const Text('Page')),
        ],
      ),
    );
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => SmartDialog.floating(context, title: 'Hello'),
              child: const Text('Show'),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Show'));
    await settle(tester);
    expect(card, findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Show'), findsNothing);
    expect(card, findsOneWidget);
    await tester.tap(find.text('Page'));
    expect(taps, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the close button closes only its own message', (tester) async {
    final context = await pumpHost(tester);
    unawaited(SmartDialog.floating(context, title: 'One'));
    unawaited(SmartDialog.floating(context, title: 'Two'));
    await settle(tester);
    // The newest is closest to the edge.
    expect(
      tester.getCenter(find.text('Two')).dy,
      lessThan(tester.getCenter(find.text('One')).dy),
    );
    await tester.tap(find.byTooltip('Close').first);
    await settle(tester);
    expect(find.text('Two'), findsNothing);
    expect(find.text('One'), findsOneWidget);
    expect(tester.getTopLeft(card).dy, 12);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a fourth message replaces the oldest', (tester) async {
    final context = await pumpHost(tester);
    for (var i = 1; i <= 4; i++) {
      unawaited(SmartDialog.floating(context, title: 'Message $i'));
    }
    await settle(tester);
    expect(find.text('Message 1'), findsNothing);
    expect(card, findsNWidgets(3));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a tap calls onTap and returns true', (tester) async {
    final context = await pumpHost(tester);
    var taps = 0;
    final result = SmartDialog.floating(
      context,
      title: 'New message',
      onTap: () => taps++,
    );
    await settle(tester);
    await tester.tap(find.text('New message'));
    expect(await result, isTrue);
    expect(taps, 1);
    await settle(tester);
    expect(card, findsNothing);
  });

  group('swipe', () {
    for (final (name, offset, position, closes) in [
      ('sideways', const Offset(200, 0), SmartFloatingPosition.top, true),
      ('up', const Offset(0, -60), SmartFloatingPosition.top, true),
      ('down', const Offset(0, 60), SmartFloatingPosition.bottom, true),
      ('a little', const Offset(40, 0), SmartFloatingPosition.top, false),
      ('inwards', const Offset(0, 150), SmartFloatingPosition.top, false),
    ]) {
      testWidgets('$name ${closes ? 'closes' : 'moves back'}', (tester) async {
        final context = await pumpHost(tester);
        final popup = SmartFloatingDialog(
          title: 'Swipe me',
          duration: null,
          position: position,
        ).present(context);
        await settle(tester);
        final before = tester.getCenter(card);
        await tester.timedDrag(card, offset, const Duration(milliseconds: 600));
        await settle(tester);
        expect(popup.isShowing, !closes);
        expect(card, closes ? findsNothing : findsOneWidget);
        if (!closes) expect(tester.getCenter(card), before);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('tilts the card, unless motion is reduced', (tester) async {
      for (final reduce in [false, true]) {
        final context = await pumpHost(tester, reduceMotion: reduce);
        unawaited(SmartDialog.floating(context, title: 'Swipe me'));
        await settle(tester);
        final gesture = await tester.startGesture(tester.getCenter(card));
        await gesture.moveBy(const Offset(40, 0));
        await gesture.moveBy(const Offset(60, 0));
        await tester.pump();
        final box = tester.renderObject<RenderBox>(card);
        final left = box.localToGlobal(Offset.zero);
        final right = box.localToGlobal(Offset(box.size.width, 0));
        expect(right.dy - left.dy, reduce ? 0 : greaterThan(5));
        await gesture.up();
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  testWidgets('waits while it is hovered or touched', (tester) async {
    final context = await pumpHost(tester);
    unawaited(SmartDialog.floating(context, title: 'Read me'));
    await settle(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(card));
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    expect(card, findsOneWidget);
    await mouse.moveTo(const Offset(400, 500));
    await tester.pump();
    final touch = await tester.startGesture(tester.getCenter(card));
    await tester.pump(const Duration(seconds: 10));
    expect(card, findsOneWidget);
    await touch.up();
    await tester.pump(const Duration(seconds: 4));
    await settle(tester);
    expect(card, findsNothing);
  });

  testWidgets('waits while its close button is focused', (tester) async {
    final context = await pumpHost(tester);
    unawaited(SmartDialog.floating(context, title: 'Read me'));
    await settle(tester);
    final button = Focus.of(tester.element(find.byIcon(Icons.close_rounded)))
      ..requestFocus();
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    expect(card, findsOneWidget);
    button.unfocus();
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await settle(tester);
    expect(card, findsNothing);
  });

  testWidgets('stays while a screen reader is on, and is announced', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final context = await pumpHost(tester);
    unawaited(SmartDialog.floating(context, title: 'Saved', message: 'Done'));
    await settle(tester);
    await tester.pump(const Duration(seconds: 20));
    expect(card, findsOneWidget);
    expect(
      tester.getSemantics(card),
      isSemantics(isLiveRegion: true, hasDismissAction: true),
    );
    expect(find.bySemanticsLabel('Saved\nDone'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    semantics.dispose();
  });

  testWidgets('an id prevents duplicates and closes from outside', (
    tester,
  ) async {
    final context = await pumpHost(tester);
    const options = SmartDialogOptions(id: 'offline');
    final first = SmartDialog.floating(
      context,
      title: 'Offline',
      options: options,
    );
    expect(
      await SmartDialog.floating(context, title: 'Offline', options: options),
      isNull,
    );
    await settle(tester);
    expect(card, findsOneWidget);
    expect(SmartPopup.isShowing(context, 'offline'), isTrue);
    SmartPopup.dismiss(context, 'offline', result: true);
    expect(await first, isTrue);
    expect(SmartPopup.isShowing(context, 'offline'), isFalse);
    await settle(tester);
    expect(card, findsNothing);
  });

  testWidgets('can be closed before it was drawn', (tester) async {
    final context = await pumpHost(tester);
    const SmartFloatingDialog(title: 'Quick').present(context).close();
    await settle(tester);
    expect(card, findsNothing);
  });

  testWidgets('completes when the app goes away', (tester) async {
    final context = await pumpHost(tester);
    final result = SmartDialog.floating(context, title: 'Bye');
    await settle(tester);
    await tester.pumpWidget(const SizedBox());
    expect(await result, isNull);
  });

  testWidgets('stays above a dialog and the keyboard', (tester) async {
    setSize(tester, const Size(390, 844));
    final context = await pumpHost(tester);
    unawaited(
      SmartDialog.floating(
        context,
        title: 'Bottom',
        position: SmartFloatingPosition.bottom,
      ),
    );
    await settle(tester);
    expect(tester.getBottomLeft(card).dy, 844 - 12);
    unawaited(SmartDialog.info(context, title: 'Dialog'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await settle(tester);
    expect(tester.getBottomLeft(card).dy, 844 - 300 - 12);
    await tester.tap(find.byTooltip('Close'));
    await settle(tester);
    expect(card, findsNothing);
    expect(find.text('Dialog'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('every tone has a title, and the radius can be set', (
    tester,
  ) async {
    for (final (tone, title) in [
      (SmartTone.neutral, 'Information'),
      (SmartTone.info, 'Information'),
      (SmartTone.success, 'Success'),
      (SmartTone.warning, 'Warning'),
      (SmartTone.error, 'Something went wrong'),
    ]) {
      final context = await pumpHost(
        tester,
        theme: const SmartPopupTheme(dialog: SmartDialogTheme(radius: 7)),
      );
      unawaited(
        SmartDialog.floating(
          context,
          tone: tone,
          animation: SmartAnimation.scale,
        ),
      );
      await settle(tester);
      expect(find.text(title), findsOneWidget);
      expect(tester.widget<SmartSurface>(find.byType(SmartSurface)).radius, 7);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
