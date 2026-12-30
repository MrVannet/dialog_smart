import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/foundation.dart';

import 'catalog.dart';

// Data that the demos and their source code use.

final SmartProductData product = toView(products.first);
final SmartProductData soldOut = toView(products[3]);
final SmartProductSelection selection = SmartProductSelection(
  product: product,
  variant: product.variants.first,
  quantity: 2,
);

final ValueNotifier<SmartCartData> cart = ValueNotifier(
  SmartCartData(
    currencyCode: 'USD',
    items: [
      SmartCartItemData(
        id: 'lamp',
        name: 'Halo Table Lamp',
        variantLabel: 'Coral, S',
        price: 59,
        originalPrice: 79,
        currencyCode: 'USD',
        quantity: 2,
        maxQuantity: 5,
        image: productImage('lamp', 'coral'),
      ),
      SmartCartItemData(
        id: 'mug',
        name: 'Slow Morning Mug',
        variantLabel: 'Ocean',
        price: 18,
        currencyCode: 'USD',
        image: productImage('mug', 'ocean'),
      ),
    ],
    lines: const [
      SmartPriceLine('Subtotal', 136),
      SmartPriceLine('Discount', 13.6, kind: SmartPriceLineKind.discount),
      SmartPriceLine('Shipping', 0, isFree: true),
      SmartPriceLine('Total', 122.4, kind: SmartPriceLineKind.total),
    ],
  ),
);

final ValueNotifier<SmartCheckoutData> checkout = ValueNotifier(
  SmartCheckoutData(
    cart: cart.value,
    address: addressBook.first,
    shippingMethod: shippingMethods.first,
    paymentMethod: paymentMethods.first,
  ),
);

final ValueNotifier<List<SmartOrderStep>> steps = ValueNotifier(orderSteps(2));
final ValueNotifier<double?> progress = ValueNotifier(0.64);

final SmartPaymentConfirmed confirmation = SmartPaymentConfirmed(
  reference: 'MOCK-1001',
  amount: 122.4,
  currencyCode: 'USD',
  paidAt: DateTime.now(),
  methodLabel: 'Mock card',
);

final DateTime saleEnd = DateTime.now().add(const Duration(hours: 5));
final DateTime delivery = DateTime.now().add(const Duration(days: 4));

/// Stands in for a call to a server.
Future<bool> save(Object? value) async {
  await Future<void>.delayed(const Duration(seconds: 1));
  return true;
}

Future<List<String>> loadNames() async {
  await Future<void>.delayed(const Duration(seconds: 1));
  return [for (final product in products) product.title];
}

Future<List<String>> searchNames(String query) async => [
  for (final name in await loadNames())
    if (name.toLowerCase().contains(query.toLowerCase())) name,
];
