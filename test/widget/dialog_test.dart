import 'dart:async';

import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('returns typed results', (tester) async {
    final context = await pumpHost(tester);
    final result = SmartDialog.show<int>(
      context,
      title: 'Pick',
      actions: const [
        SmartPopupAction(label: 'One', value: 1),
        SmartPopupAction(label: 'Two', value: 2),
      ],
    );
    await settle(tester);
    await tester.tap(find.text('Two'));
    await settle(tester);
    expect(await result, 2);
    expect(find.text('Pick'), findsNothing);
  });

  testWidgets('confirm is false when dismissed', (tester) async {
    final context = await pumpHost(tester);
    final result = SmartDialog.confirm(context, title: 'Sure?');
    await settle(tester);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(await result, isFalse);
  });

  testWidgets('Escape closes, unless it is not dismissible', (tester) async {
    final context = await pumpHost(tester);
    unawaited(SmartDialog.info(context, title: 'First'));
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(find.text('First'), findsNothing);

    unawaited(
      SmartDialog.show<void>(
        context,
        title: 'Second',
        barrierDismissible: false,
      ),
    );
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(find.text('Second'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await settle(tester);
  });

  testWidgets('keeps the focus inside and gives it back', (tester) async {
    final opener = FocusNode();
    addTearDown(opener.dispose);
    final context = await pumpHost(
      tester,
      child: TextButton(
        focusNode: opener,
        onPressed: () {},
        child: const Text('Open'),
      ),
    );
    opener.requestFocus();
    await tester.pump();
    unawaited(SmartDialog.confirm(context, title: 'Sure?'));
    await settle(tester);
    expect(opener.hasPrimaryFocus, isFalse);
    for (var i = 0; i < 5; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(opener.hasPrimaryFocus, isFalse);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(find.text('Sure?'), findsNothing);
    expect(opener.hasPrimaryFocus, isTrue);
  });

  testWidgets('an id prevents duplicates', (tester) async {
    final context = await pumpHost(tester);
    const options = SmartDialogOptions(id: 'login');
    final first = SmartDialog.info(context, title: 'Login', options: options);
    expect(
      await SmartDialog.info(context, title: 'Login', options: options),
      isNull,
    );
    await settle(tester);
    expect(find.text('Login'), findsOneWidget);
    expect(SmartPopup.isShowing(context, 'login'), isTrue);
    SmartPopup.dismiss(context, 'login', result: true);
    expect(await first, isTrue);
    expect(SmartPopup.isShowing(context, 'login'), isFalse);
    await settle(tester);
    unawaited(SmartDialog.info(context, title: 'Login', options: options));
    await settle(tester);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('a second tap does not close the page below', (tester) async {
    final context = await pumpHost(tester, child: const Text('Page'));
    unawaited(SmartDialog.info(context, title: 'Hi'));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.text('OK'), warnIfMissed: false);
    await settle(tester);
    expect(find.text('Page'), findsOneWidget);
  });

  testWidgets('loading closes even below another dialog', (tester) async {
    final context = await pumpHost(tester);
    final loading = SmartDialog.loading(context, message: 'Saving');
    await settle(tester);
    unawaited(SmartDialog.info(context, title: 'On top'));
    await settle(tester);
    loading.close();
    loading.close();
    await settle(tester);
    expect(find.text('Saving'), findsNothing);
    expect(find.text('On top'), findsOneWidget);
    expect(loading.isShowing, isFalse);
    await loading.closed;
  });

  testWidgets('whileLoading returns the result and passes errors on', (
    tester,
  ) async {
    final context = await pumpHost(tester);
    final answer = Completer<int>();
    final result = SmartDialog.whileLoading(context, () => answer.future);
    await settle(tester);
    expect(find.text('Loading'), findsOneWidget);
    answer.complete(4);
    expect(await result, 4);
    await settle(tester);
    expect(find.text('Loading'), findsNothing);

    await expectLater(
      SmartDialog.whileLoading<int>(context, () async => throw 'broken'),
      throwsA('broken'),
    );
    await settle(tester);
    expect(find.text('Loading'), findsNothing);
  });

  group('asynchronous actions', () {
    testWidgets('run once and block dismissal', (tester) async {
      final context = await pumpHost(tester);
      final answer = Completer<bool>();
      var calls = 0;
      final result = SmartDialog.confirm(
        context,
        title: 'Pay?',
        onConfirm: () {
          calls++;
          return answer.future;
        },
      );
      await settle(tester);
      await tester.tap(find.text('Confirm'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.tap(find.text('Cancel'));
      await tester.tapAt(const Offset(5, 5));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Pay?'), findsOneWidget);
      answer.complete(true);
      await settle(tester);
      expect(await result, isTrue);
      expect(calls, 1);
    });

    testWidgets('keep the dialog open on false or an error', (tester) async {
      final context = await pumpHost(tester);
      var attempt = 0;
      final result = SmartDialog.confirm(
        context,
        title: 'Send?',
        onConfirm: () async => switch (attempt++) {
          0 => false,
          1 => throw 'offline',
          _ => true,
        },
      );
      await settle(tester);
      await tester.tap(find.text('Confirm'));
      await settle(tester);
      expect(find.text('Send?'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await settle(tester);
      expect(find.text('Something went wrong'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await settle(tester);
      expect(await result, isTrue);
    });

    testWidgets('survive removal while running', (tester) async {
      final context = await pumpHost(tester);
      final answer = Completer<bool>();
      unawaited(
        SmartDialog.confirm(
          context,
          title: 'Go?',
          onConfirm: () => answer.future,
        ),
      );
      await settle(tester);
      await tester.tap(find.text('Confirm'));
      await tester.pumpWidget(const SizedBox());
      answer.complete(true);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('input validates before it returns', (tester) async {
    final context = await pumpHost(tester);
    final result = SmartDialog.input(
      context,
      title: 'Name',
      validator: (value) => value.isEmpty ? 'Needed' : null,
    );
    await settle(tester);
    await tester.tap(find.text('Submit'));
    await tester.pump();
    expect(find.text('Needed'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Dara');
    await tester.tap(find.text('Submit'));
    await settle(tester);
    expect(await result, 'Dara');
  });

  testWidgets('embedded dialogs report instead of popping', (tester) async {
    Object? closed;
    await pumpHost(
      tester,
      child: Center(
        child: SmartPopupHost(
          onClose: (result) => closed = result,
          child: const SmartConfirmDialog(title: 'Embedded'),
        ),
      ),
    );
    await tester.tap(find.text('Confirm'));
    await settle(tester);
    expect(closed, isTrue);
    expect(find.text('Embedded'), findsOneWidget);
  });

  group('data', () {
    testWidgets('async shows loading, an error, a retry and data', (
      tester,
    ) async {
      final context = await pumpHost(tester);
      var calls = 0;
      unawaited(
        SmartDialog.async<String>(
          context,
          fetch: () async {
            await Future<void>.delayed(const Duration(seconds: 2));
            if (calls++ == 0) throw 'offline';
            return 'Lamp';
          },
          builder: (context, data) => Text(data),
          errorBuilder: (context, error, retry) =>
              SmartErrorState(message: 'Unable to load', onRetry: retry),
        ),
      );
      await settle(tester);
      expect(find.byType(SmartSkeleton), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Unable to load'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.text('Lamp'), findsOneWidget);
      expect(calls, 2);
    });

    testWidgets('closing while loading is safe', (tester) async {
      final context = await pumpHost(tester);
      final answer = Completer<String>();
      unawaited(
        SmartDialog.async<String>(
          context,
          fetch: () => answer.future,
          builder: (context, data) => Text(data),
        ),
      );
      await settle(tester);
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      answer.complete('late');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('late'), findsNothing);
    });

    testWidgets('stream updates and stops when closed', (tester) async {
      final context = await pumpHost(tester);
      final prices = StreamController<int>();
      unawaited(
        SmartDialog.stream<int>(
          context,
          stream: prices.stream,
          builder: (context, price) => Text('Price $price'),
        ),
      );
      await settle(tester);
      prices.add(10);
      await tester.pump();
      await tester.pump();
      expect(find.text('Price 10'), findsOneWidget);
      prices.addError('lost');
      await tester.pump();
      await tester.pump();
      expect(find.byType(SmartErrorState), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      expect(prices.hasListener, isFalse);
      unawaited(prices.close());
    });

    testWidgets('listenable rebuilds', (tester) async {
      final context = await pumpHost(tester);
      final count = ValueNotifier(1);
      addTearDown(count.dispose);
      unawaited(
        SmartDialog.listenable<ValueNotifier<int>>(
          context,
          listenable: count,
          builder: (context, value) => Text('Count ${value.value}'),
        ),
      );
      await settle(tester);
      count.value = 2;
      await tester.pump();
      expect(find.text('Count 2'), findsOneWidget);
    });

    testWidgets('a refresh keeps the scroll position', (tester) async {
      final controller = SmartDataController<List<int>>(
        fetch: () async => List.generate(50, (i) => i),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        testApp(
          SmartDataBuilder<List<int>>(
            controller: controller,
            builder: (context, items) => ListView(
              children: [for (final i in items) ListTile(title: Text('$i'))],
            ),
          ),
        ),
      );
      await controller.load();
      await tester.pump();
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pump();
      final refresh = controller.refresh();
      await tester.pump();
      await refresh;
      await tester.pump();
      expect(find.text('0'), findsNothing);
    });
  });

  group('payment results', () {
    testWidgets('success only for a confirmation', (tester) async {
      final context = await pumpHost(tester);
      unawaited(
        SmartDialog.paymentResult(context, const SmartPaymentPending()),
      );
      await settle(tester);
      expect(find.text('Payment pending'), findsOneWidget);
      expect(find.byType(SmartPaymentSuccessDialog), findsNothing);
      await tester.tap(find.text('OK'));
      await settle(tester);

      final declined = SmartDialog.paymentResult(
        context,
        const SmartPaymentDeclined(message: 'No funds'),
      );
      await settle(tester);
      expect(find.text('No funds'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await settle(tester);
      expect(await declined, SmartPaymentNextStep.retry);

      unawaited(
        SmartDialog.paymentResult(
          context,
          const SmartPaymentConfirmed(reference: 'R1', amount: 5),
        ),
      );
      await settle(tester);
      expect(find.byType(SmartPaymentSuccessDialog), findsOneWidget);
    });
  });

  testWidgets('every style and animation opens and closes', (tester) async {
    final context = await pumpHost(tester);
    final custom = SmartPopupStyle.custom(
      'custom',
      surface: (context, theme) =>
          const SmartSurfaceSpec(color: Color(0xFF223344)),
      brightness: Brightness.dark,
    );
    for (final style in [...SmartPopupStyle.values, custom]) {
      for (final animation in [
        ...SmartAnimation.presets.values,
        SmartAnimation.fromWidget(context),
      ]) {
        unawaited(
          SmartDialog.info(
            context,
            title: 'Hello',
            style: style,
            animation: animation,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 90));
        await tester.pump(const Duration(milliseconds: 700));
        expect(find.text('Hello'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 700));
        expect(find.text('Hello'), findsNothing, reason: '$style');
      }
    }
  });

  testWidgets('premium dark is dark in light mode', (tester) async {
    final context = await pumpHost(tester);
    late Brightness inside;
    unawaited(
      SmartDialog.show<void>(
        context,
        style: SmartPopupStyle.premiumDark,
        content: Builder(
          builder: (context) {
            inside = Theme.of(context).brightness;
            return const Text('x');
          },
        ),
      ),
    );
    await settle(tester);
    expect(inside, Brightness.dark);
  });

  testWidgets('any dialog can cover the screen', (tester) async {
    final context = await pumpHost(tester);
    final result = SmartDialog.info(
      context,
      title: 'Large',
      options: const SmartDialogOptions(layout: SmartDialogLayout.fullscreen),
    );
    await settle(tester);
    expect(
      tester.getSize(find.byType(SmartSurface)),
      tester.view.physicalSize / tester.view.devicePixelRatio,
    );
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(await result, isTrue);
  });

  testWidgets('reduced motion does not move the dialog', (tester) async {
    final context = await pumpHost(tester, reduceMotion: true);
    unawaited(
      SmartDialog.info(
        context,
        title: 'Still',
        animation: SmartAnimation.bounce,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    final early = tester.getRect(find.text('Still'));
    await settle(tester);
    expect(tester.getRect(find.text('Still')), early);
  });

  group('glass', () {
    Finder blur() => find.descendant(
      of: find.byType(SmartGlass),
      matching: find.byWidgetPredicate((w) => w is BackdropFilter && w.enabled),
    );

    Future<void> open(
      WidgetTester tester, {
      SmartGlassTheme glass = const SmartGlassTheme(),
      bool highContrast = false,
    }) async {
      final context = await pumpHost(
        tester,
        highContrast: highContrast,
        theme: SmartPopupTheme(
          style: SmartPopupStyle.liquidGlass,
          glass: glass,
        ),
      );
      unawaited(
        SmartDialog.show<void>(
          context,
          content: const SmartGlass(child: Text('nested')),
        ),
      );
      await settle(tester);
    }

    testWidgets('blurs once, even when nested', (tester) async {
      await open(tester);
      expect(blur(), findsOneWidget);
    });

    testWidgets('turns opaque when asked to', (tester) async {
      await open(
        tester,
        glass: const SmartGlassTheme(reduceTransparency: true),
      );
      expect(blur(), findsNothing);
    });

    testWidgets('turns opaque with high contrast', (tester) async {
      await open(tester, highContrast: true);
      expect(blur(), findsNothing);
    });
  });

  group('badge dialog', () {
    // The badge is the circle with the ring, the card is what is below it.
    Finder badge() => find
        .ancestor(
          of: find.byIcon(Icons.priority_high_rounded),
          matching: find.byType(Container),
        )
        .first;

    testWidgets('sits half outside the card and returns the choice', (
      tester,
    ) async {
      final context = await pumpHost(tester);
      for (final (label, expected) in [('OK', true), ('Cancel', false)]) {
        final result = SmartDialog.badge(
          context,
          message: 'Battery is low',
          cancelText: 'Cancel',
        );
        await settle(tester);
        expect(find.text('Warning'), findsOneWidget);
        final card = tester.getRect(find.byType(SmartSurface));
        final circle = tester.getRect(badge());
        expect(circle.center.dy, moreOrLessEquals(card.top));
        expect(circle.center.dx, moreOrLessEquals(card.center.dx));
        expect(
          tester.getTopLeft(find.text('Warning')).dy,
          greaterThan(circle.bottom),
        );
        await tester.tap(find.text(label));
        await settle(tester);
        expect(await result, expected);
      }
    });

    testWidgets('a tap next to the badge dismisses', (tester) async {
      final context = await pumpHost(tester);
      final result = SmartDialog.badge(context);
      await settle(tester);
      final card = tester.getRect(find.byType(SmartSurface));
      await tester.tapAt(card.topLeft + const Offset(20, -10));
      await settle(tester);
      expect(await result, isNull);
    });

    testWidgets('is inside a side panel', (tester) async {
      final context = await pumpHost(tester);
      unawaited(
        SmartDialog.badge(
          context,
          options: const SmartDialogOptions(
            layout: SmartDialogLayout.sidePanel,
          ),
        ),
      );
      await settle(tester);
      final panel = tester.getRect(find.byType(SmartSurface));
      final icon = tester.getRect(find.byIcon(Icons.priority_high_rounded));
      expect(panel.contains(icon.topLeft), isTrue);
      expect(panel.contains(icon.bottomRight), isTrue);
    });

    testWidgets('fades with the card', (tester) async {
      final context = await pumpHost(tester);
      unawaited(SmartDialog.badge(context, animation: SmartAnimation.fade));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      final fade = tester.widget<FadeTransition>(
        find.ancestor(of: badge(), matching: find.byType(FadeTransition)).first,
      );
      expect(fade.opacity.value, lessThan(1));
      await settle(tester);
      expect(fade.opacity.value, 1);
    });

    testWidgets('has an icon and a title for every tone', (tester) async {
      final context = await pumpHost(tester);
      for (final (tone, icon, title) in [
        (SmartTone.neutral, Icons.notifications_rounded, 'Information'),
        (SmartTone.info, Icons.info_rounded, 'Information'),
        (SmartTone.success, Icons.check_rounded, 'Success'),
        (SmartTone.warning, Icons.priority_high_rounded, 'Warning'),
        (SmartTone.error, Icons.close_rounded, 'Something went wrong'),
      ]) {
        unawaited(SmartDialog.badge(context, tone: tone));
        await settle(tester);
        expect(find.byIcon(icon), findsOneWidget);
        expect(find.text(title), findsOneWidget);
        await tester.tap(find.text('OK'));
        await settle(tester);
      }
    });
  });

  group('header dialog', () {
    Finder header() => find
        .ancestor(
          of: find.byIcon(Icons.check_rounded),
          matching: find.byType(ColoredBox),
        )
        .first;

    testWidgets('fills the top of the card and returns the choice', (
      tester,
    ) async {
      final context = await pumpHost(tester);
      for (final (label, expected) in [('Yes', true), ('No', false)]) {
        final result = SmartDialog.header(
          context,
          title: 'Are you sure?',
          confirmText: 'Yes',
          cancelText: 'No',
        );
        await settle(tester);
        final card = tester.getRect(find.byType(SmartSurface));
        final top = tester.getRect(header());
        expect(top.topLeft, card.topLeft);
        expect(top.width, card.width);
        expect(
          tester.getTopLeft(find.text('Are you sure?')).dy,
          greaterThan(top.bottom),
        );
        await tester.tap(find.text(label));
        await settle(tester);
        expect(await result, expected);
      }
    });

    double iconSize(WidgetTester tester) =>
        tester.getRect(find.byIcon(Icons.check_rounded)).width;

    testWidgets('the icon grows', (tester) async {
      final context = await pumpHost(tester);
      unawaited(SmartDialog.header(context, animation: SmartAnimation.fade));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(iconSize(tester), lessThan(10));
      await settle(tester);
      expect(iconSize(tester), moreOrLessEquals(48));
    });

    testWidgets('the icon does not move with reduced motion', (tester) async {
      final context = await pumpHost(tester, reduceMotion: true);
      unawaited(SmartDialog.header(context));
      await tester.pump();
      await tester.pump();
      expect(iconSize(tester), moreOrLessEquals(48));
      await settle(tester);
    });

    testWidgets('the buttons can be reached in a low window', (tester) async {
      setSize(tester, const Size(640, 240));
      final context = await pumpHost(tester);
      final result = SmartDialog.header(context);
      await settle(tester);
      await tester.ensureVisible(find.text('OK'));
      await settle(tester);
      await tester.tap(find.text('OK'));
      await settle(tester);
      expect(await result, isTrue);
    });
  });

  group('iOS style', () {
    testWidgets('is the default and changes the controls', (tester) async {
      final context = await pumpHost(tester, theme: const SmartPopupTheme());
      unawaited(
        SmartDialog.confirm(context, title: 'Sure?', message: 'Really?'),
      );
      await settle(tester);
      final inside = tester.element(find.text('Sure?'));
      expect(SmartPopupTheme.of(inside).usesIosControls, isTrue);
      expect(
        SmartPopupTheme.of(inside).colors.primary,
        SmartColorTokens.ios(Brightness.light).primary,
      );
      final button = tester.widget<TextButton>(find.byType(TextButton).first);
      expect(button.style!.shape!.resolve({}), isA<StadiumBorder>());
      // Without an icon, the text starts at the edge.
      expect(
        tester.getTopLeft(find.text('Sure?')).dx,
        tester.getTopLeft(find.text('Really?')).dx,
      );
      // The page around it is left alone.
      expect(SmartPopupTheme.of(context).usesIosControls, isFalse);
    });

    testWidgets('has its own spinner', (tester) async {
      final context = await pumpHost(tester, theme: const SmartPopupTheme());
      SmartDialog.loading(context);
      await settle(tester);
      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('uses the colours of the app when given', (tester) async {
      const tint = Color(0xFF7A1FA2);
      final context = await pumpHost(
        tester,
        theme: SmartPopupTheme(
          colors: SmartColorTokens.ios(Brightness.light, tint: tint),
        ),
      );
      unawaited(SmartDialog.info(context, title: 'Hi'));
      await settle(tester);
      final button = tester.widget<TextButton>(find.byType(TextButton).first);
      expect(button.style!.backgroundColor!.resolve({}), tint);
    });

    testWidgets('does not leak into another style', (tester) async {
      final context = await pumpHost(tester, theme: const SmartPopupTheme());
      unawaited(SmartDialog.info(context, title: 'First'));
      await settle(tester);
      unawaited(
        SmartDialog.info(
          tester.element(find.text('First')),
          title: 'Second',
          style: SmartPopupStyle.material3,
        ),
      );
      await settle(tester);
      final inside = tester.element(find.text('Second'));
      expect(SmartPopupTheme.of(inside).usesIosControls, isFalse);
    });
  });
}
