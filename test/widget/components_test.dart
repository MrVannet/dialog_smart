import 'dart:async';
import 'dart:convert';

import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

final Uint8List _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);

void main() {
  group('SmartImage', () {
    testWidgets('shows a picture once it is decoded', (tester) async {
      await tester.pumpWidget(
        testApp(
          SizedBox.square(
            dimension: 80,
            child: SmartImage(image: MemoryImage(_pixel), semanticLabel: 'Dot'),
          ),
        ),
      );
      expect(find.byType(SmartSkeleton), findsOneWidget);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      expect(find.byType(SmartSkeleton), findsNothing);
      expect(find.bySemanticsLabel('Dot'), findsOneWidget);
    });

    testWidgets('shows a placeholder for a broken picture', (tester) async {
      await tester.pumpWidget(
        testApp(
          SizedBox.square(
            dimension: 80,
            child: SmartImage(image: MemoryImage(Uint8List(4))),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('every data state has a view', () {
    final states = <SmartDataState<String>, Finder>{
      const SmartDataLoading(): find.byType(SmartSkeleton),
      const SmartDataEmpty(): find.byType(SmartEmptyState),
      const SmartDataSuccess('data'): find.text('data'),
      const SmartDataRefreshing('data'): find.text('data'),
      const SmartDataLoadingMore('data'): find.text('data'),
      const SmartDataSubmitting('data'): find.text('data'),
      const SmartDataSubmitSuccess('data'): find.text('data'),
      const SmartDataSubmitFailure('no', data: 'data'): find.text('data'),
      // Older data could be wrong by now, such as a price.
      const SmartDataFailure('no', previous: 'data'): find.byType(
        SmartErrorState,
      ),
      const SmartDataFailure('no'): find.byType(SmartErrorState),
    };
    for (final MapEntry(key: state, value: finder) in states.entries) {
      testWidgets('${state.runtimeType} ${state.dataOrNull}', (tester) async {
        await tester.pumpWidget(
          testApp(
            SmartStateView<String>(
              state: state,
              builder: (_, data) => Text(data),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(finder, findsOneWidget);
      });
    }

    testWidgets('and each can be replaced', (tester) async {
      final builders = SmartStateBuilders<String>(
        initial: (_) => const Text('initial'),
        loading: (_) => const Text('loading'),
        empty: (_) => const Text('empty'),
        error: (_, error, _) => Text('error $error'),
        submitting: (_, data) => Text('submitting $data'),
        submitFailure: (_, error, data) => Text('failed $error $data'),
      );
      for (final (state, text) in <(SmartDataState<String>, String)>[
        (const SmartDataInitial(), 'initial'),
        (const SmartDataLoading(), 'loading'),
        (const SmartDataEmpty(), 'empty'),
        (const SmartDataFailure('x'), 'error x'),
        (const SmartDataSubmitting('d'), 'submitting d'),
        (const SmartDataSubmitFailure('x', data: 'd'), 'failed x d'),
      ]) {
        await tester.pumpWidget(
          testApp(
            SmartStateView<String>(
              state: state,
              builders: builders,
              builder: (_, data) => Text(data),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text(text), findsOneWidget);
      }
    });
  });

  testWidgets('a stream sheet follows its stream and lets go of it', (
    tester,
  ) async {
    final stream = StreamController<String>();
    addTearDown(stream.close);
    final context = await pumpHost(tester);
    final controller = SmartDataSheet<String, void>.stream(
      stream: stream.stream,
      builder: (_, data) => Text(data),
    ).present(context);
    await settle(tester);
    stream.add('one');
    await settle(tester);
    expect(find.text('one'), findsOneWidget);
    stream.add('two');
    await settle(tester);
    expect(find.text('two'), findsOneWidget);
    controller.close();
    await settle(tester);
    expect(stream.hasListener, isFalse);
  });

  testWidgets('a listenable sheet and dialog follow their source', (
    tester,
  ) async {
    final counter = ValueNotifier(1);
    addTearDown(counter.dispose);
    final context = await pumpHost(tester);
    final sheet = SmartDataSheet<int, void>.listenable(
      listenable: counter,
      select: () => counter.value,
      builder: (_, data) => Text('sheet $data'),
    ).present(context);
    await settle(tester);
    counter.value = 2;
    await settle(tester);
    expect(find.text('sheet 2'), findsOneWidget);
    sheet.close();
    await settle(tester);
    unawaited(
      SmartDialog.listenable<ValueNotifier<int>>(
        context,
        listenable: counter,
        builder: (_, counter) => Text('dialog ${counter.value}'),
      ),
    );
    await settle(tester);
    counter.value = 3;
    await settle(tester);
    expect(find.text('dialog 3'), findsOneWidget);
  });

  for (final (result, action, next) in <(SmartPaymentResult, String, Object)>[
    (
      const SmartPaymentConfirmed(reference: 'R', amount: 1),
      'Track order',
      SmartPaymentNextStep.trackOrder,
    ),
    (const SmartPaymentDeclined(), 'Try again', SmartPaymentNextStep.retry),
    (
      const SmartPaymentDeclined(),
      'Change payment method',
      SmartPaymentNextStep.changeMethod,
    ),
  ]) {
    testWidgets('${result.runtimeType}: $action', (tester) async {
      final context = await pumpHost(tester);
      Object? answer;
      unawaited(
        SmartDialog.paymentResult(
          context,
          result,
        ).then((value) => answer = value),
      );
      await settle(tester);
      expect(
        find.byType(SmartPaymentSuccessDialog),
        result is SmartPaymentConfirmed ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.text(action));
      await settle(tester);
      expect(answer, next);
    });
  }

  testWidgets('a pending payment is not a success', (tester) async {
    final context = await pumpHost(tester);
    unawaited(SmartDialog.paymentResult(context, const SmartPaymentPending()));
    await settle(tester);
    expect(find.byType(SmartPaymentSuccessDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('order summary, review and shipping widgets work', (
    tester,
  ) async {
    setSize(tester, const Size(420, 1600));
    final tapped = <String>[];
    await tester.pumpWidget(
      testApp(
        SingleChildScrollView(
          child: Column(
            children: [
              SmartOrderSummary(
                items: cart.items,
                lines: cart.lines,
                currencyCode: 'USD',
              ),
              SmartReviewCard(
                author: 'Dara',
                rating: 4,
                text: 'Good',
                isVerified: true,
                date: DateTime(2026, 3, 9),
              ),
              SmartShippingMethodTile(
                method: shippings.last,
                isSelected: false,
                onTap: () => tapped.add('shipping'),
              ),
              SmartAddressCard(
                address: addresses.first,
                onTap: () => tapped.add('address'),
                onEdit: () => tapped.add('edit'),
              ),
              SmartCouponInput(
                onApply: (_) => null,
                appliedCode: 'SPRING',
                onRemove: () => tapped.add('coupon'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Merino socks').hitTestable(), findsNothing);
    await tester.tap(find.text('3 items'));
    await settle(tester);
    expect(find.textContaining('Merino socks').hitTestable(), findsOneWidget);
    expect(find.text('Good'), findsOneWidget);
    await tester.tap(find.text('Express'));
    await tester.tap(find.text('Home · Default'));
    await tester.tap(find.byIcon(Icons.edit_outlined));
    expect(tapped, ['shipping', 'address', 'edit']);
    expect(find.textContaining('SPRING'), findsOneWidget);
  });

  testWidgets('context extensions read the theme', (tester) async {
    final context = await pumpHost(tester);
    expect(context.smartTexts.cancel, 'Cancel');
    expect(context.smartFormat.price(2, 'USD'), r'$2.00');
    expect(context.smartTheme.spacing.lg, greaterThan(0));
    expect(context.smartWindowSize, SmartWindowSize.medium);
  });

  test('colours can be copied and blended', () {
    final light = SmartColorTokens.fromScheme(
      ColorScheme.fromSeed(seedColor: Colors.teal),
    );
    final dark = SmartColorTokens.fromScheme(
      ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark),
    );
    expect(light.copyWith(primary: Colors.red).primary, Colors.red);
    expect(light.copyWith(primary: Colors.red).surface, light.surface);
    final half = SmartColorTokens.lerp(light, dark, 0.5);
    expect(half.primary, Color.lerp(light.primary, dark.primary, 0.5));
    expect(half.outline, Color.lerp(light.outline, dark.outline, 0.5));
  });

  test('animations can be copied and compared', () {
    const slow = Duration(milliseconds: 350);
    final copy = SmartAnimation.fade.copyWith(duration: slow);
    expect(copy.type, SmartAnimationType.fade);
    expect(copy.duration, slow);
    expect(SmartAnimation.presets, hasLength(10));
  });
}
