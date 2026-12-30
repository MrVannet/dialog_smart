# Bottom sheets

Every bottom sheet of the package, rendered from the real widgets. The code uses
data such as `product` and `save`, which is in `example/lib/data`.

`SmartBottomSheet` has functions for the common ones: `show`, `showData`, `async`,
`stream`, `listenable`, `select` and `multiSelect`.

## Options

| Option | Effect |
| --- | --- |
| `snapPoints` | Heights at which the sheet rests, as shares of the window |
| `isDraggable`, `isDismissible` | Whether it can be dragged and closed |
| `isFloating` | Keeps a distance to the edges |
| `showHandle` | Shows the drag handle |
| `minHeight`, `maxHeight`, `maxWidth` | Limits in logical pixels |
| `layout` | Bottom, centred, side panel, or adaptive to the window |
| `controller` | Moves the sheet between its snap points from code |
| `id` | Prevents the sheet from opening twice |

Set them in `SmartSheetOptions`.

## Checkout

### SmartCouponSheet

Pick a coupon or type a code.

<img src="../screenshots/sheets/SmartCouponSheet.png" width="260" alt="SmartCouponSheet">

```dart
final result = await SmartCouponSheet(
  coupons: couponList,
  onCodeEntered: (code) => code == 'WELCOME10' ? null : 'Not valid',
).open(context);
```

### SmartCheckoutSheet

Everything about the order before it is placed.

<img src="../screenshots/sheets/SmartCheckoutSheet.png" width="260" alt="SmartCheckoutSheet">

```dart
final result = await SmartCheckoutSheet(
  checkout: checkout,
  onChangeAddress: () => debugPrint('Choose an address'),
  onChangePayment: () => debugPrint('Choose a payment method'),
  onPlaceOrder: () => save('order'),
).open(context);
```

### SmartPaymentMethodSheet

Pick a payment method.

<img src="../screenshots/sheets/SmartPaymentMethodSheet.png" width="260" alt="SmartPaymentMethodSheet">

```dart
final result = await SmartPaymentMethodSheet(
  methods: paymentMethods,
  selected: paymentMethods.first,
  amount: 122.4,
  currencyCode: 'USD',
).open(context);
```

### SmartShippingMethodSheet

Pick how the order travels.

<img src="../screenshots/sheets/SmartShippingMethodSheet.png" width="260" alt="SmartShippingMethodSheet">

```dart
final result = await SmartShippingMethodSheet(
  methods: shippingMethods,
  selected: shippingMethods.first,
).open(context);
```

### SmartAddressSheet

Pick, add or edit an address.

<img src="../screenshots/sheets/SmartAddressSheet.png" width="260" alt="SmartAddressSheet">

```dart
final result = await SmartAddressSheet(
  addresses: addressBook,
  selected: addressBook.first,
  onAdd: () => debugPrint('Add'),
  onEdit: (address) => debugPrint('Edit ${address.id}'),
).open(context);
```

### SmartCartSheet

The cart. Follows a ValueListenable.

<img src="../screenshots/sheets/SmartCartSheet.png" width="260" alt="SmartCartSheet">

```dart
final result = await SmartCartSheet(
  cart: cart,
  onQuantityChanged: (item, quantity) => debugPrint('$quantity'),
  onRemove: (item) => debugPrint('Remove ${item.id}'),
  onApplyCoupon: (code) => code == 'WELCOME10' ? null : 'Not valid',
).open(context);
```

## Orders

### SmartOrderTrackingSheet

Where the order is. Follows a ValueListenable.

<img src="../screenshots/sheets/SmartOrderTrackingSheet.png" width="260" alt="SmartOrderTrackingSheet">

```dart
final result = await SmartOrderTrackingSheet(
  orderNumber: 'DEMO-1001',
  estimatedDelivery: delivery,
  steps: steps,
).open(context);
```

### SmartReviewSheet

Stars and a text.

<img src="../screenshots/sheets/SmartReviewSheet.png" width="260" alt="SmartReviewSheet">

```dart
final result = await SmartReviewSheet(
  productName: 'Halo Table Lamp',
  onSubmit: save,
).open(context);
```

## General

### SmartBottomSheet

The basic sheet, with any content.

<img src="../screenshots/sheets/SmartBottomSheet.png" width="260" alt="SmartBottomSheet">

```dart
final result = await SmartBottomSheet<void>(
  title: 'New arrivals',
  subtitle: 'Fresh this week',
  builder: (context) => ListView.builder(
    shrinkWrap: true,
    itemCount: products.length,
    itemBuilder: (context, index) => ListTile(
      title: Text(products[index].title),
      subtitle: Text(products[index].maker),
    ),
  ),
).open(context);
```

### SmartFloatingSheet

Keeps a distance to the edges.

<img src="../screenshots/sheets/SmartFloatingSheet.png" width="260" alt="SmartFloatingSheet">

```dart
final result = await SmartFloatingSheet<void>(
  title: 'New arrivals',
  subtitle: 'Fresh this week',
  builder: (context) => ListView.builder(
    shrinkWrap: true,
    itemCount: products.length,
    itemBuilder: (context, index) => ListTile(
      title: Text(products[index].title),
      subtitle: Text(products[index].maker),
    ),
  ),
).open(context);
```

### SmartGlassSheet

Always liquid glass, whatever the theme says.

<img src="../screenshots/sheets/SmartGlassSheet.png" width="260" alt="SmartGlassSheet">

```dart
final result = await SmartGlassSheet<void>(
  title: 'New arrivals',
  builder: (context) => ListView.builder(
    shrinkWrap: true,
    itemCount: products.length,
    itemBuilder: (context, index) => ListTile(
      title: Text(products[index].title),
      subtitle: Text(products[index].maker),
    ),
  ),
).open(context);
```

### SmartDraggableSheet

Snaps to half and to almost full height.

<img src="../screenshots/sheets/SmartDraggableSheet.png" width="260" alt="SmartDraggableSheet">

```dart
final result = await SmartDraggableSheet<void>(
  title: 'New arrivals',
  builder: (context) => ListView.builder(
    shrinkWrap: true,
    itemCount: products.length,
    itemBuilder: (context, index) => ListTile(
      title: Text(products[index].title),
      subtitle: Text(products[index].maker),
    ),
  ),
).open(context);
```

### SmartExpandableSheet

Starts small and grows.

<img src="../screenshots/sheets/SmartExpandableSheet.png" width="260" alt="SmartExpandableSheet">

```dart
final result = await SmartExpandableSheet<void>(
  title: 'New arrivals',
  builder: (context) => ListView.builder(
    shrinkWrap: true,
    itemCount: products.length,
    itemBuilder: (context, index) => ListTile(
      title: Text(products[index].title),
      subtitle: Text(products[index].maker),
    ),
  ),
).open(context);
```

### SmartFullscreenSheet

Uses the full height.

<img src="../screenshots/sheets/SmartFullscreenSheet.png" width="260" alt="SmartFullscreenSheet">

```dart
final result = await SmartFullscreenSheet<void>(
  title: 'New arrivals',
  builder: (context) => ListView.builder(
    shrinkWrap: true,
    itemCount: products.length,
    itemBuilder: (context, index) => ListTile(
      title: Text(products[index].title),
      subtitle: Text(products[index].maker),
    ),
  ),
).open(context);
```

### SmartAdaptiveSheet

A sheet on phones, a dialog on tablets, a panel on desktops.

<img src="../screenshots/sheets/SmartAdaptiveSheet.png" width="260" alt="SmartAdaptiveSheet">

```dart
final result = await SmartAdaptiveSheet<void>(
  title: 'New arrivals',
  builder: (context) => ListView.builder(
    shrinkWrap: true,
    itemCount: products.length,
    itemBuilder: (context, index) => ListTile(
      title: Text(products[index].title),
      subtitle: Text(products[index].maker),
    ),
  ),
).open(context);
```

### SmartActionSheet

A few actions for one thing.

<img src="../screenshots/sheets/SmartActionSheet.png" width="260" alt="SmartActionSheet">

```dart
final result = await const SmartActionSheet<String>(
  title: 'Living room list',
  actions: [
    SmartSheetAction(label: 'Share', value: 'share', icon: Icons.ios_share),
    SmartSheetAction(label: 'Rename', value: 'rename', icon: Icons.edit),
    SmartSheetAction(
      label: 'Delete',
      value: 'delete',
      icon: Icons.delete_outline,
      isDestructive: true,
    ),
  ],
).open(context);
```

## Selection

### SmartSelectionSheet

Pick one item of any type.

<img src="../screenshots/sheets/SmartSelectionSheet.png" width="260" alt="SmartSelectionSheet">

```dart
final result = await SmartSelectionSheet<Product>(
  title: 'Choose a product',
  items: products,
  selected: products.first,
  itemLabel: (product) => product.title,
  itemSubtitle: (product) => product.maker,
  searchable: true,
).open(context);
```

### SmartMultiSelectionSheet

Pick several items.

<img src="../screenshots/sheets/SmartMultiSelectionSheet.png" width="260" alt="SmartMultiSelectionSheet">

```dart
final result = await SmartMultiSelectionSheet<Product>(
  title: 'Compare products',
  items: products,
  itemLabel: (product) => product.title,
  maxSelected: 2,
).open(context);
```

### SmartSearchSheet

Searches a list or a server. Waits until typing pauses.

<img src="../screenshots/sheets/SmartSearchSheet.png" width="260" alt="SmartSearchSheet">

```dart
final result = await SmartSearchSheet<String>(
  title: 'Search products',
  onSearch: searchNames,
  itemLabel: (name) => name,
).open(context);
```

### SmartFilterSheet

Groups of filters and a price range.

<img src="../screenshots/sheets/SmartFilterSheet.png" width="260" alt="SmartFilterSheet">

```dart
final result = await const SmartFilterSheet(
  groups: [
    SmartFilterGroup(
      id: 'maker',
      label: 'Maker',
      options: [
        SmartFilterOption(id: 'Norrvik', label: 'Norrvik', count: 2),
        SmartFilterOption(id: 'Aurelle', label: 'Aurelle', count: 3),
        SmartFilterOption(id: 'Kiri Goods', label: 'Kiri Goods', count: 3),
      ],
    ),
  ],
  priceBounds: RangeValues(0, 400),
  currencyCode: 'USD',
).open(context);
```

### SmartSortSheet

Pick an order.

<img src="../screenshots/sheets/SmartSortSheet.png" width="260" alt="SmartSortSheet">

```dart
final result = await SmartSortSheet<String>(
  items: const ['Popular', 'Price: low to high', 'Price: high to low'],
  selected: 'Popular',
  itemLabel: (item) => item,
).open(context);
```

## Products

### SmartProductSheet

Pictures, price, options and quantity of a product.

<img src="../screenshots/sheets/SmartProductSheet.png" width="260" alt="SmartProductSheet">

```dart
final result = await SmartProductSheet(
  product: product,
  onWishlistChanged: (value) => debugPrint('$value'),
  onAddToCart: save,
).open(context);
```

### SmartProductVariantSheet

Choose colour, size and quantity.

<img src="../screenshots/sheets/SmartProductVariantSheet.png" width="260" alt="SmartProductVariantSheet">

```dart
final result = await SmartProductVariantSheet(
  product: product,
).open(context);
```

## Data

### SmartDataSheet

Loads its content and handles every state.

<img src="../screenshots/sheets/SmartDataSheet.png" width="260" alt="SmartDataSheet">

```dart
final result = await SmartDataSheet<List<String>, void>.future(
  title: 'New arrivals',
  fetch: loadNames,
  builder: (context, names) => ListView(
    shrinkWrap: true,
    children: [for (final name in names) ListTile(title: Text(name))],
  ),
).open(context);
```
