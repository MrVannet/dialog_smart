# Dialogs

Every dialog of the package, rendered from the real widgets. The code uses data
such as `product` and `save`, which is in `example/lib/data`. Payments in the
pictures are mocked.

`SmartDialog` has functions for the common ones: `show`, `confirm`, `success`,
`error`, `warning`, `info`, `badge`, `header`, `input`, `loading`, `whileLoading`,
`progress`, `custom`, `fullscreen`, `showData`, `async`, `stream`, `listenable` and
`paymentResult`.

On large windows, `SmartDialogOptions(layout: SmartDialogLayout.sidePanel)` shows
a dialog at the side.

## General

### SmartAlertDialog

A message with buttons of your choice.

<img src="../screenshots/dialogs/SmartAlertDialog.png" width="260" alt="SmartAlertDialog">

```dart
final result = await SmartAlertDialog<String>(
  title: 'Storage almost full',
  message: 'Remove a few downloads to make room.',
  icon: const Icon(Icons.sd_storage_rounded),
  actions: const [
    SmartPopupAction(
      label: 'Later',
      value: 'later',
      kind: SmartActionKind.outlined,
    ),
    SmartPopupAction(label: 'Manage', value: 'manage'),
  ],
).open(context);
```

### SmartConfirmDialog

Asks before something happens. Can wait for a request.

<img src="../screenshots/dialogs/SmartConfirmDialog.png" width="260" alt="SmartConfirmDialog">

```dart
final result = await SmartConfirmDialog(
  title: 'Delete this list?',
  message: 'The list and its 12 items are removed.',
  confirmText: 'Delete',
  icon: const Icon(Icons.delete_outline_rounded),
  isDestructive: true,
).open(context);
```

### SmartInputDialog

One line of text, with validation.

<img src="../screenshots/dialogs/SmartInputDialog.png" width="260" alt="SmartInputDialog">

```dart
final result = await SmartInputDialog(
  title: 'Rename list',
  label: 'Name',
  initialValue: 'Living room',
  maxLength: 40,
  validator: (value) => value.trim().isEmpty ? 'Enter a name' : null,
  message: 'Everyone with access sees the new name.',
).open(context);
```

### SmartPermissionDialog

Explains a permission before the system asks.

<img src="../screenshots/dialogs/SmartPermissionDialog.png" width="260" alt="SmartPermissionDialog">

```dart
final result = await const SmartPermissionDialog(
  title: 'Allow notifications?',
  message: 'You can change this at any time.',
  reasons: ['Know when an order ships', 'Hear about price drops'],
).open(context);
```

### SmartCustomDialog

Your own content in the frame of the package.

<img src="../screenshots/dialogs/SmartCustomDialog.png" width="260" alt="SmartCustomDialog">

```dart
final result = await SmartCustomDialog<void>(
  title: 'Opening hours',
  showClose: true,
  builder: (context) => const Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ListTile(title: Text('Monday to Friday'), trailing: Text('9 – 18')),
      ListTile(title: Text('Saturday'), trailing: Text('10 – 16')),
    ],
  ),
).open(context);
```

### SmartFullscreenDialog

Fills the window, for longer tasks.

<img src="../screenshots/dialogs/SmartFullscreenDialog.png" width="260" alt="SmartFullscreenDialog">

```dart
final result = await SmartFullscreenDialog<bool>(
  title: 'Edit profile',
  actions: const [SmartPopupAction(label: 'Save', value: true)],
  builder: (context) => const SmartTextField(
    label: 'About you',
    maxLines: 5,
  ),
).open(context);
```

### SmartGlassDialog

Always liquid glass, whatever the theme says.

<img src="../screenshots/dialogs/SmartGlassDialog.png" width="260" alt="SmartGlassDialog">

```dart
final result = await SmartGlassDialog<void>(
  title: 'Now playing',
  showClose: true,
  builder: (context) => const Text('Slow Morning, side B'),
).open(context);
```

## Feedback

### SmartSuccessDialog

Something worked. The check mark is drawn.

<img src="../screenshots/dialogs/SmartSuccessDialog.png" width="260" alt="SmartSuccessDialog">

```dart
final result = await const SmartSuccessDialog(
  title: 'Changes saved',
  message: 'Your profile is up to date.',
  confirmText: 'OK',
).open(context);
```

### SmartErrorDialog

Something failed.

<img src="../screenshots/dialogs/SmartErrorDialog.png" width="260" alt="SmartErrorDialog">

```dart
final result = await SmartErrorDialog(
  title: 'No connection',
  message: 'Check your network and try again.',
  confirmText: 'Try again',
  cancelText: 'Cancel',
).open(context);
```

### SmartWarningDialog

Something needs attention.

<img src="../screenshots/dialogs/SmartWarningDialog.png" width="260" alt="SmartWarningDialog">

```dart
final result = await const SmartWarningDialog(
  title: 'Battery is low',
  message: 'Plug in before you start the update.',
  confirmText: 'OK',
).open(context);
```

### SmartInfoDialog

Something to know.

<img src="../screenshots/dialogs/SmartInfoDialog.png" width="260" alt="SmartInfoDialog">

```dart
final result = await const SmartInfoDialog(
  title: 'Version 2 is ready',
  message: 'It installs the next time you start the app.',
  confirmText: 'OK',
).open(context);
```

### SmartBadgeDialog

A bright badge on the top edge, with round, coloured buttons.

<img src="../screenshots/dialogs/SmartBadgeDialog.png" width="260" alt="SmartBadgeDialog">

```dart
final result = await const SmartBadgeDialog(
  title: 'Leave without saving?',
  message: 'Your changes will be lost.',
  cancelText: 'Cancel',
).open(context);
```

### SmartHeaderDialog

A coloured header with an animated icon.

<img src="../screenshots/dialogs/SmartHeaderDialog.png" width="260" alt="SmartHeaderDialog">

```dart
final result = await const SmartHeaderDialog(
  title: 'Are you sure?',
  message: 'Do you want to log out?',
  confirmText: 'Yes',
  cancelText: 'No',
).open(context);
```

### SmartLoadingDialog

Blocks the app while something short happens.

<img src="../screenshots/dialogs/SmartLoadingDialog.png" width="260" alt="SmartLoadingDialog">

```dart
final result = await const SmartLoadingDialog(message: 'Preparing your order').open(context);
```

### SmartProgressDialog

Progress that is known, from a ValueListenable.

<img src="../screenshots/dialogs/SmartProgressDialog.png" width="260" alt="SmartProgressDialog">

```dart
final result = await SmartProgressDialog(
  title: 'Uploading photos',
  progress: progress,
  onCancel: () => debugPrint('Cancelled'),
).open(context);
```

## Data

### SmartDataDialog

Loads its content and handles every state.

<img src="../screenshots/dialogs/SmartDataDialog.png" width="260" alt="SmartDataDialog">

```dart
final result = await SmartDataDialog<List<String>, void>.future(
  title: 'New arrivals',
  fetch: loadNames,
  builder: (context, names) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [for (final name in names.take(4)) Text(name)],
  ),
).open(context);
```

## Products

### SmartProductDialog

Pictures, price, options and quantity of a product.

<img src="../screenshots/dialogs/SmartProductDialog.png" width="260" alt="SmartProductDialog">

```dart
final result = await SmartProductDialog(
  product: product,
  onWishlistChanged: (value) => debugPrint('$value'),
  onAddToCart: save,
).open(context);
```

### SmartProductQuickViewDialog

The essentials, with a way to the details.

<img src="../screenshots/dialogs/SmartProductQuickViewDialog.png" width="260" alt="SmartProductQuickViewDialog">

```dart
final result = await SmartProductQuickViewDialog(
  product: product,
  onWishlistChanged: (value) => debugPrint('$value'),
  onAddToCart: save,
).open(context);
```

### SmartProductVariantDialog

Choose colour, size and quantity.

<img src="../screenshots/dialogs/SmartProductVariantDialog.png" width="260" alt="SmartProductVariantDialog">

```dart
final result = await SmartProductVariantDialog(
  product: product,
).open(context);
```

### SmartAddToCartDialog

Confirms what was added.

<img src="../screenshots/dialogs/SmartAddToCartDialog.png" width="260" alt="SmartAddToCartDialog">

```dart
final result = await SmartAddToCartDialog(
  selection: selection,
  variantLabel: 'Coral, S',
).open(context);
```

### SmartRemoveCartDialog

Asks before an item leaves the cart.

<img src="../screenshots/dialogs/SmartRemoveCartDialog.png" width="260" alt="SmartRemoveCartDialog">

```dart
final result = await SmartRemoveCartDialog(
  productName: 'Halo Table Lamp',
  showMoveToWishlist: true,
).open(context);
```

### SmartQuantityDialog

Picks a number within limits.

<img src="../screenshots/dialogs/SmartQuantityDialog.png" width="260" alt="SmartQuantityDialog">

```dart
final result = await const SmartQuantityDialog(
  max: 10,
  unitPrice: 18,
  currencyCode: 'USD',
).open(context);
```

### SmartWishlistDialog

Tells that the wishlist has changed.

<img src="../screenshots/dialogs/SmartWishlistDialog.png" width="260" alt="SmartWishlistDialog">

```dart
final result = await SmartWishlistDialog(
  product: product,
  isWishlisted: true,
  viewText: 'View wishlist',
).open(context);
```

### SmartDiscountDialog

Presents an offer.

<img src="../screenshots/dialogs/SmartDiscountDialog.png" width="260" alt="SmartDiscountDialog">

```dart
final result = await SmartDiscountDialog(
  discount: 0.2,
  title: '20% off lamps',
  message: 'Until Sunday, on every lamp in the shop.',
  code: 'LIGHT20',
).open(context);
```

### SmartFlashSaleDialog

An offer with a real end. Counts down to it.

<img src="../screenshots/dialogs/SmartFlashSaleDialog.png" width="260" alt="SmartFlashSaleDialog">

```dart
final result = await SmartFlashSaleDialog(
  product: product,
  endsAt: saleEnd,
).open(context);
```

### SmartStockStatusDialog

Availability of a product.

<img src="../screenshots/dialogs/SmartStockStatusDialog.png" width="260" alt="SmartStockStatusDialog">

```dart
final result = await SmartStockStatusDialog(
  product: soldOut,
  onNotify: () => save('notify'),
).open(context);
```

### SmartPriceChangeDialog

A price changed since it was put in the cart.

<img src="../screenshots/dialogs/SmartPriceChangeDialog.png" width="260" alt="SmartPriceChangeDialog">

```dart
final result = await const SmartPriceChangeDialog(
  productName: 'Drift Headphones',
  oldPrice: 189,
  newPrice: 209,
  currencyCode: 'USD',
).open(context);
```

## Checkout

### SmartCouponDialog

Pick a coupon or type a code.

<img src="../screenshots/dialogs/SmartCouponDialog.png" width="260" alt="SmartCouponDialog">

```dart
final result = await SmartCouponDialog(
  coupons: couponList,
  onCodeEntered: (code) => code == 'WELCOME10' ? null : 'Not valid',
).open(context);
```

### SmartCheckoutDialog

Everything about the order before it is placed.

<img src="../screenshots/dialogs/SmartCheckoutDialog.png" width="260" alt="SmartCheckoutDialog">

```dart
final result = await SmartCheckoutDialog(
  checkout: checkout,
  onChangeAddress: () => debugPrint('Choose an address'),
  onChangePayment: () => debugPrint('Choose a payment method'),
  onPlaceOrder: () => save('order'),
).open(context);
```

### SmartPaymentDialog

Pick a payment method.

<img src="../screenshots/dialogs/SmartPaymentDialog.png" width="260" alt="SmartPaymentDialog">

```dart
final result = await SmartPaymentDialog(
  methods: paymentMethods,
  selected: paymentMethods.first,
  amount: 122.4,
  currencyCode: 'USD',
).open(context);
```

### SmartShippingDialog

Pick how the order travels.

<img src="../screenshots/dialogs/SmartShippingDialog.png" width="260" alt="SmartShippingDialog">

```dart
final result = await SmartShippingDialog(
  methods: shippingMethods,
  selected: shippingMethods.first,
).open(context);
```

### SmartAddressDialog

Pick, add or edit an address.

<img src="../screenshots/dialogs/SmartAddressDialog.png" width="260" alt="SmartAddressDialog">

```dart
final result = await SmartAddressDialog(
  addresses: addressBook,
  selected: addressBook.first,
  onAdd: () => debugPrint('Add'),
  onEdit: (address) => debugPrint('Edit ${address.id}'),
).open(context);
```

### SmartPaymentSuccessDialog

Needs a confirmation from your server. This one is mocked.

<img src="../screenshots/dialogs/SmartPaymentSuccessDialog.png" width="260" alt="SmartPaymentSuccessDialog">

```dart
final result = await SmartPaymentSuccessDialog(
  confirmation: confirmation,
  notice: const Text('Mock payment. No money was moved.'),
).open(context);
```

### SmartPaymentFailedDialog

A payment that was declined. This one is mocked.

<img src="../screenshots/dialogs/SmartPaymentFailedDialog.png" width="260" alt="SmartPaymentFailedDialog">

```dart
final result = await const SmartPaymentFailedDialog(
  failure: SmartPaymentDeclined(
    message: 'Mock result: the card was declined.',
    code: 'MOCK-DECLINED',
  ),
).open(context);
```

### SmartLoginRequiredDialog

Explains why an account is needed.

<img src="../screenshots/dialogs/SmartLoginRequiredDialog.png" width="260" alt="SmartLoginRequiredDialog">

```dart
final result = await const SmartLoginRequiredDialog(
  message: 'Sign in to keep your wishlist on every device.',
).open(context);
```

## Orders

### SmartOrderConfirmationDialog

The order has been placed.

<img src="../screenshots/dialogs/SmartOrderConfirmationDialog.png" width="260" alt="SmartOrderConfirmationDialog">

```dart
final result = await SmartOrderConfirmationDialog(
  orderNumber: 'DEMO-1001',
  estimatedDelivery: delivery,
).open(context);
```

### SmartOrderCancelDialog

Asks for the reason of a cancellation.

<img src="../screenshots/dialogs/SmartOrderCancelDialog.png" width="260" alt="SmartOrderCancelDialog">

```dart
final result = await SmartOrderCancelDialog(
  reasons: const ['Ordered by mistake', 'Found it elsewhere', 'Too slow'],
  onCancelOrder: save,
).open(context);
```

### SmartOrderTrackingDialog

Where the order is. Follows a ValueListenable.

<img src="../screenshots/dialogs/SmartOrderTrackingDialog.png" width="260" alt="SmartOrderTrackingDialog">

```dart
final result = await SmartOrderTrackingDialog(
  orderNumber: 'DEMO-1001',
  estimatedDelivery: delivery,
  steps: steps,
).open(context);
```

### SmartReviewDialog

Stars and a text.

<img src="../screenshots/dialogs/SmartReviewDialog.png" width="260" alt="SmartReviewDialog">

```dart
final result = await SmartReviewDialog(
  productName: 'Halo Table Lamp',
  onSubmit: save,
).open(context);
```

### SmartRatingDialog

Stars only.

<img src="../screenshots/dialogs/SmartRatingDialog.png" width="260" alt="SmartRatingDialog">

```dart
final result = await const SmartRatingDialog(
  title: 'How was the delivery?',
).open(context);
```
