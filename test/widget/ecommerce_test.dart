import 'dart:async';

import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('choosing options changes price, stock and result', (
    tester,
  ) async {
    setSize(tester, const Size(500, 1200));
    final context = await pumpHost(tester);
    final result = const SmartProductDialog(product: product).open(context);
    await settle(tester);
    expect(find.text(r'$40.00'), findsOneWidget);
    expect(find.text('Only 3 left'), findsOneWidget);
    await tester.tap(find.byTooltip('Blue'));
    await settle(tester);
    expect(find.text(r'$42.00'), findsOneWidget);
    expect(find.text('In stock'), findsOneWidget);
    await tester.tap(find.byTooltip('Increase quantity'));
    await settle(tester);
    expect(find.text(r'$84.00'), findsOneWidget);
    await tester.tap(find.text('Add to cart'));
    await settle(tester);
    final selection = (await result)!;
    expect(selection.variant!.id, 'blue-m');
    expect(selection.quantity, 2);
    expect(selection.total, 84);
  });

  testWidgets('an unavailable combination cannot be bought', (tester) async {
    setSize(tester, const Size(500, 1200));
    final context = await pumpHost(tester);
    unawaited(const SmartProductVariantSheet(product: product).open(context));
    await settle(tester);
    await tester.tap(find.text('L'));
    await settle(tester);
    final button = tester.widget<SmartActionButton>(
      find.widgetWithText(SmartActionButton, 'Out of stock'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('live updates change price and stock', (tester) async {
    setSize(tester, const Size(500, 1200));
    final context = await pumpHost(tester);
    final updates = StreamController<SmartProductData>();
    const before = SmartProductData(id: 'x', name: 'Lamp', price: 5, stock: 9);
    unawaited(
      SmartProductSheet(product: before, updates: updates.stream).open(context),
    );
    await settle(tester);
    updates.add(
      const SmartProductData(id: 'x', name: 'Lamp', price: 7, stock: 0),
    );
    await settle(tester);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Out of stock'), findsNWidgets(2));
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(updates.hasListener, isFalse);
    unawaited(updates.close());
  });

  testWidgets('quantity stays within its limits', (tester) async {
    final context = await pumpHost(tester);
    final result = const SmartQuantityDialog(
      initialQuantity: 9,
      min: 2,
      max: 3,
    ).open(context);
    await settle(tester);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.tap(find.byTooltip('Decrease quantity'));
    await settle(tester);
    await tester.tap(find.byTooltip('Decrease quantity'));
    await settle(tester);
    await tester.tap(find.text('Confirm'));
    await settle(tester);
    expect(await result, 2);
  });

  testWidgets('cart sheet follows the cart', (tester) async {
    setSize(tester, const Size(500, 1000));
    final context = await pumpHost(tester);
    final data = ValueNotifier(cart);
    addTearDown(data.dispose);
    final changes = <int>[];
    unawaited(
      SmartCartSheet(
        cart: data,
        onQuantityChanged: (item, quantity) => changes.add(quantity),
        onRemove: (_) => data.value = const SmartCartData(),
      ).open(context),
    );
    await settle(tester);
    expect(find.text('3 items'), findsOneWidget);
    await tester.tap(find.byTooltip('Increase quantity').first);
    expect(changes, [3]);
    await tester.tap(find.byTooltip('Remove: Merino socks'));
    await settle(tester);
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('coupon input shows errors', (tester) async {
    await tester.pumpWidget(
      testApp(
        SmartCouponInput(
          onApply: (code) async => switch (code) {
            'GOOD' => null,
            'CRASH' => throw 'offline',
            _ => 'Unknown code',
          },
        ),
      ),
    );
    Future<void> enter(String code) async {
      await tester.enterText(find.byType(TextField), code);
      await tester.tap(find.text('Apply'));
      await settle(tester);
    }

    await enter('BAD');
    expect(find.text('Unknown code'), findsOneWidget);
    await enter('CRASH');
    expect(find.text('Something went wrong'), findsOneWidget);
    await enter('GOOD');
    expect(find.text('Something went wrong'), findsNothing);
  });

  testWidgets('choosers return the choice', (tester) async {
    setSize(tester, const Size(500, 1000));
    final context = await pumpHost(tester);
    final address = const SmartAddressDialog(addresses: addresses)
        .open(context);
    await settle(tester);
    await tester.tap(find.text('Confirm'));
    await settle(tester);
    expect((await address)!.id, 'home');

    final payment = const SmartPaymentMethodSheet(methods: payments)
        .open(context);
    await settle(tester);
    await tester.tap(find.text('Continue'));
    await settle(tester);
    expect(find.text('Payment method'), findsOneWidget);
    await tester.tap(find.text('Cash on delivery'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await settle(tester);
    expect((await payment)!.id, 'cash');
  });

  testWidgets('cancelling an order needs a reason', (tester) async {
    setSize(tester, const Size(500, 1000));
    final context = await pumpHost(tester);
    final result = const SmartOrderCancelDialog(
      reasons: ['Too slow', 'Mistake'],
    ).open(context);
    await settle(tester);
    await tester.tap(find.text('Cancel order'));
    await settle(tester);
    expect(find.text('Too slow'), findsOneWidget);
    await tester.tap(find.text('Mistake'));
    await tester.pump();
    await tester.tap(find.text('Cancel order'));
    await settle(tester);
    expect(await result, 'Mistake');
  });

  testWidgets('a review needs a rating', (tester) async {
    setSize(tester, const Size(500, 1000));
    final context = await pumpHost(tester);
    final result = const SmartReviewDialog().open(context);
    await settle(tester);
    await tester.tap(find.text('Submit'));
    await settle(tester);
    expect(find.text('Write a review'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('4 out of 5 stars'));
    await tester.enterText(find.byType(TextField), ' Good ');
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await settle(tester);
    final review = (await result)!;
    expect(review.rating, 4);
    expect(review.text, 'Good');
  });

  testWidgets('a flash sale ends', (tester) async {
    final context = await pumpHost(tester);
    var now = DateTime(2026);
    unawaited(
      SmartFlashSaleDialog(
        endsAt: DateTime(2026, 1, 1, 0, 0, 3),
        now: () => now,
      ).open(context),
    );
    await settle(tester);
    expect(find.text('00:00:03'), findsOneWidget);
    now = DateTime(2026, 1, 1, 0, 0, 5);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('This sale has ended'), findsNWidgets(2));
  });

  testWidgets('product card calls back', (tester) async {
    setSize(tester, const Size(300, 600));
    final calls = <String>[];
    await tester.pumpWidget(
      testApp(
        SmartProductCard(
          product: product,
          onTap: () => calls.add('tap'),
          onAddToCart: () => calls.add('cart'),
          onWishlistChanged: (value) => calls.add('wish $value'),
        ),
      ),
    );
    await tester.tap(find.text('Trail running shoe'));
    await tester.tap(find.byTooltip('Add to cart'));
    await tester.tap(find.byTooltip('Add to wishlist'));
    expect(calls, ['tap', 'cart', 'wish true']);
  });
}
