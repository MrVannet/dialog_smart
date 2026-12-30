# E-commerce

The components display data and report what people choose. Prices, stock,
discounts, taxes and orders stay in your app.

## Your product model

Write one adapter from your class to `SmartProductData`. Only `id`, `name` and
`price` are required:

```dart
SmartProductData toView(Product product) => SmartProductData(
  id: product.id,
  name: product.name,
  price: product.price,
  originalPrice: product.originalPrice,
  currencyCode: 'USD',
  stock: product.stock,
  images: [NetworkImage(product.imageUrl)],
);
```

Put options and variants in the same adapter. A variant can have its own price,
stock and pictures. Combinations that are missing or sold out cannot be chosen:

```dart
const SmartProductData(
  id: 'lamp',
  name: 'Halo Table Lamp',
  price: 59,
  currencyCode: 'USD',
  optionGroups: [
    SmartOptionGroup(
      id: 'color',
      label: 'Colour',
      options: [
        SmartOption(id: 'coral', label: 'Coral', color: Color(0xFFFB7185)),
        SmartOption(id: 'ocean', label: 'Ocean', color: Color(0xFF60A5FA)),
      ],
    ),
  ],
  variants: [
    SmartVariantData(id: 'lamp-1', options: {'color': 'coral'}, stock: 4),
    SmartVariantData(id: 'lamp-2', options: {'color': 'ocean'}, stock: 0),
  ],
);
```

Prices are formatted for the locale and `currencyCode`. To format them yourself,
set `priceFormatter` in the `SmartPopupTheme`.

## Choose and add

```dart
final selection = await SmartProductSheet(
  product: toView(product),
  updates: repository.watchProduct(product.id).map(toView),
  onAddToCart: (selection) async {
    await repository.addToCart(selection.variant?.id, selection.quantity);
    return true;
  },
).open(context);
```

`updates` is optional. It refreshes price and stock while the sheet is open and
keeps the choice. `onAddToCart` keeps the sheet open until the request is done.

## Cart

The cart sheet follows a `ValueListenable`. Your app changes the cart and
calculates the lines:

```dart
final cart = ValueNotifier(
  const SmartCartData(
    currencyCode: 'USD',
    items: [
      SmartCartItemData(id: 'lamp-1', name: 'Halo Table Lamp', price: 59),
    ],
    lines: [
      SmartPriceLine('Subtotal', 59),
      SmartPriceLine('Shipping', 0, isFree: true),
      SmartPriceLine('Total', 59, kind: SmartPriceLineKind.total),
    ],
  ),
);

final checkout = await SmartCartSheet(
  cart: cart,
  onQuantityChanged: (item, quantity) => debugPrint('${item.id}: $quantity'),
  onRemove: (item) => debugPrint('Remove ${item.id}'),
  onApplyCoupon: (code) async =>
      await repository.isValid(code) ? null : 'This code is not valid',
).open(context);
```

`onApplyCoupon` returns the text of the error, or null when the code was applied.

## Checkout

`SmartAddressSheet`, `SmartShippingMethodSheet` and `SmartPaymentMethodSheet`
return the choice. `SmartCheckoutSheet` shows everything together:

```dart
final address = await SmartAddressSheet(addresses: addresses).open(context);
final method = await SmartPaymentMethodSheet(methods: methods).open(context);

final confirmed = await SmartCheckoutSheet(
  checkout: checkoutData,
  onPlaceOrder: () async {
    await repository.save();
    return true;
  },
).open(context);
```

## Payment results

The package never processes a payment. `SmartPaymentResult` is sealed, so your
app has to say what happened:

| Result | When |
| --- | --- |
| `SmartPaymentConfirmed` | Your server has confirmed the payment |
| `SmartPaymentPending` | The outcome is not known yet |
| `SmartPaymentDeclined` | The payment did not go through |

```dart
final result = await SmartDialog.whileLoading(
  context,
  () => repository.pay(orderId),
);
if (!context.mounted) return;

final next = await SmartDialog.paymentResult(context, result);
if (next == SmartPaymentNextStep.retry) {
  // Start again.
}
```

Do not create a `SmartPaymentConfirmed` because a payment page has closed, or
because an SDK reported success on the device. Ask your server.

## Orders

```dart
final steps = ValueNotifier(const [
  SmartOrderStep(
    title: 'Order placed',
    status: SmartOrderStepStatus.completed,
  ),
  SmartOrderStep(title: 'On the way', status: SmartOrderStepStatus.current),
  SmartOrderStep(title: 'Delivered'),
]);

SmartOrderTrackingSheet(orderNumber: orderId, steps: steps).open(context);
```

## Widgets for pages

`SmartProductCard`, `SmartProductImageGallery`, `SmartPriceView`,
`SmartVariantSelector`, `SmartQuantityStepper`, `SmartCartItem`,
`SmartOrderSummary`, `SmartOrderTimeline` and others work outside popups. A
`SmartProductController` holds the choice:

```dart
final controller = SmartProductController(toView(product));

ListenableBuilder(
  listenable: controller,
  builder: (context, _) => Column(
    children: [
      SmartPriceView(price: controller.unitPrice, currencyCode: 'USD'),
      SmartVariantSelector(controller: controller),
      SmartActionButton(
        label: 'Add to cart',
        onPressed: controller.canPurchase
            ? () => repository.addToCart(
                controller.variant?.id,
                controller.quantity,
              )
            : null,
      ),
    ],
  ),
);
```

Dispose the controller with your page.
