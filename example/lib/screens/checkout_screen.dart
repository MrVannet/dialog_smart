import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/strings.dart';
import '../data/catalog.dart';
import '../widgets/common.dart';
import 'catalog_screen.dart';
import 'tracking_screen.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  Future<void> _address(BuildContext context) async {
    final app = context.readApp;
    final address = app.useSheets
        ? await SmartAddressSheet(
            addresses: app.addresses,
            selected: app.address,
          ).open(context)
        : await SmartAddressDialog(
            addresses: app.addresses,
            selected: app.address,
          ).open(context);
    app.chooseCheckout(address: address);
  }

  Future<void> _shipping(BuildContext context) async {
    final app = context.readApp;
    final shipping = app.useSheets
        ? await SmartShippingMethodSheet(
            methods: shippingMethods,
            selected: app.shipping,
          ).open(context)
        : await SmartShippingDialog(
            methods: shippingMethods,
            selected: app.shipping,
          ).open(context);
    app.chooseCheckout(shipping: shipping);
  }

  Future<void> _payment(BuildContext context) async {
    final app = context.readApp;
    final payment = app.useSheets
        ? await SmartPaymentMethodSheet(
            methods: paymentMethods,
            selected: app.payment,
          ).open(context)
        : await SmartPaymentDialog(
            methods: paymentMethods,
            selected: app.payment,
          ).open(context);
    app.chooseCheckout(payment: payment);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final cart = app.cart.value;
    if (cart.items.isEmpty) {
      return DemoScaffold(
        title: 'Checkout',
        body: PageList(
          children: [
            SmartEmptyState(
              icon: Icons.shopping_bag_outlined,
              title: context.tr('Your cart is empty'),
              actionLabel: context.tr('Browse products'),
              onAction: () => openScreen(context, const CatalogScreen()),
            ),
          ],
        ),
      );
    }
    final texts = context.smartTexts;
    return DemoScaffold(
      title: 'Checkout',
      body: PageList(
        children: [
          const MockNotice(),
          SectionTitle(texts.shippingAddress),
          SmartAddressCard(
            address: app.address,
            isSelected: true,
            onTap: () => _address(context),
          ),
          SectionTitle(texts.shippingMethod),
          SmartShippingMethodTile(
            method: app.shipping,
            isSelected: true,
            onTap: () => _shipping(context),
          ),
          SectionTitle(texts.paymentMethod),
          SmartPaymentMethodTile(
            method: app.payment,
            isSelected: true,
            onTap: () => _payment(context),
          ),
          const SizedBox(height: 24),
          SmartOrderSummary(
            items: cart.items,
            lines: cart.lines,
            currencyCode: 'USD',
          ),
          const SizedBox(height: 20),
          SmartActionButton(
            label: texts.placeOrder,
            expand: true,
            onPressed: () => _placeOrder(context),
          ),
        ],
      ),
    );
  }

  Future<void> _placeOrder(BuildContext context) async {
    final app = context.readApp;
    final checkout = app.checkout;
    final confirmed = app.useSheets
        ? await SmartCheckoutSheet(checkout: checkout).open(context)
        : await SmartCheckoutDialog(checkout: checkout).open(context);
    if (confirmed == true && context.mounted) await payMock(context);
  }
}

/// Runs a mock payment for the cart until it works or the customer stops.
Future<void> payMock(BuildContext context) async {
  final app = context.readApp;
  while (true) {
    if (!context.mounted) return;
    final result = await SmartDialog.whileLoading(
      context,
      () => app.shop.mockPayment(app.payment, app.total),
      message: 'Mock payment',
    );
    if (!context.mounted) return;
    if (result is SmartPaymentConfirmed) {
      app
        ..clearCart()
        ..setOrderProgress(0);
    }
    final next = await showMockResult(context, result);
    if (!context.mounted) return;
    switch (next) {
      case SmartPaymentNextStep.trackOrder:
        openScreen(context, const TrackingScreen());
        return;
      case SmartPaymentNextStep.changeMethod:
        final method = await SmartPaymentMethodSheet(
          methods: paymentMethods,
          selected: app.payment,
        ).open(context);
        if (method == null) return;
        app.chooseCheckout(payment: method);
      case SmartPaymentNextStep.retry:
        break;
      case SmartPaymentNextStep.continueShopping || null:
        return;
    }
  }
}

/// Shows [result], labelled as a mock.
Future<SmartPaymentNextStep?> showMockResult(
  BuildContext context,
  SmartPaymentResult result,
) async {
  if (result is! SmartPaymentConfirmed) {
    return SmartDialog.paymentResult(context, result);
  }
  final next = await SmartPaymentSuccessDialog(
    confirmation: result,
    notice: const MockNotice(),
  ).open(context);
  return switch (next) {
    SmartOrderNextStep.trackOrder => SmartPaymentNextStep.trackOrder,
    SmartOrderNextStep.continueShopping =>
      SmartPaymentNextStep.continueShopping,
    null => null,
  };
}
