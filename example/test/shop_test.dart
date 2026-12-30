import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/app/app_state.dart';
import 'package:example/data/catalog.dart';
import 'package:example/screens/cart_screen.dart';
import 'package:example/screens/catalog_screen.dart';
import 'package:example/screens/checkout_screen.dart';
import 'package:example/screens/product_screen.dart';
import 'package:example/screens/tracking_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void fill(AppState app) => app.add(selectionOf(app, toView(products.first)));

void main() {
  testWidgets('a product goes from the catalogue to the cart', (tester) async {
    final app = await pumpApp(tester, home: const CatalogScreen());
    // The first product by reviews is the mug.
    await tapOn(tester, find.text('Slow Morning Mug'));
    expect(find.byType(ProductScreen), findsOneWidget);
    await tapOn(tester, find.text('Add to cart'));
    expect(find.byType(SmartAddToCartDialog), findsOneWidget);
    expect(app.itemCount, 1);
    await tapOn(tester, find.text('View cart'));
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.byType(SmartCartItem), findsOneWidget);
  });

  testWidgets('filters and sorting change the catalogue', (tester) async {
    await pumpApp(tester, home: const CatalogScreen());
    await tapOn(tester, find.text('Filter'));
    await tapOn(tester, find.text('Audio (2)'));
    await tapOn(tester, find.textContaining('Apply'));
    expect(find.byType(SmartProductCard), findsNWidgets(2));
    await tapOn(tester, find.text('Sort'));
    await tapOn(tester, find.text('Price: high to low'));
    final cards = tester.widgetList<SmartProductCard>(
      find.byType(SmartProductCard),
    );
    expect(cards.first.product.id, 'headphones');
  });

  testWidgets('a coupon changes the total', (tester) async {
    final app = await pumpApp(tester, home: const CartScreen(), setUp: fill);
    expect(app.total, 59);
    await tester.enterText(find.byType(TextField), 'nope');
    await tapOn(tester, find.text('Apply'));
    expect(find.text('This demo only knows WELCOME10'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'welcome10');
    await tapOn(tester, find.text('Apply'));
    expect(app.total, closeTo(53.1, 0.001));
  });

  for (final useSheets in [true, false]) {
    testWidgets('checkout with a mock payment, sheets: $useSheets', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        home: const CheckoutScreen(),
        setUp: (app) {
          fill(app);
          app.useSheets = useSheets;
        },
      );
      await tapOn(tester, find.text('Place order'));
      await tapOn(tester, find.text('Place order').last);
      await settle(tester);
      expect(find.byType(SmartPaymentSuccessDialog), findsOneWidget);
      expect(find.textContaining('MOCK PAYMENT'), findsWidgets);
      expect(app.itemCount, 0);
      await tapOn(tester, find.text('Track order'));
      expect(find.byType(TrackingScreen), findsOneWidget);
    });
  }

  testWidgets('a declined payment is never shown as a success', (tester) async {
    final app = await pumpApp(
      tester,
      home: const CheckoutScreen(),
      setUp: (app) {
        fill(app);
        app.payment = paymentMethods[1];
      },
    );
    await tapOn(tester, find.text('Place order'));
    await tapOn(tester, find.text('Place order').last);
    await settle(tester);
    expect(find.byType(SmartPaymentSuccessDialog), findsNothing);
    expect(find.byType(SmartPaymentFailedDialog), findsOneWidget);
    expect(app.itemCount, 1);
  });

  testWidgets('an item can move to the wishlist', (tester) async {
    final app = await pumpApp(tester, home: const CartScreen(), setUp: fill);
    await tapOn(tester, find.byIcon(Icons.delete_outline_rounded));
    await tapOn(tester, find.text('Move to wishlist'));
    expect(app.wishlist, contains('lamp'));
    expect(app.itemCount, 0);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });
}
