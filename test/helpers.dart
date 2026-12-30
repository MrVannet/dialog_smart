import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sets the window size for the rest of the test.
void setSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

/// An app around [child] with everything the components use.
Widget testApp(
  Widget child, {
  SmartPopupTheme theme = const SmartPopupTheme(
    style: SmartPopupStyle.material3,
  ),
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool reduceMotion = false,
  bool highContrast = false,
  TextDirection? direction,
  List<LocalizationsDelegate<Object?>> delegates = const [
    SmartDialogLocalizations.delegate,
  ],
  List<NavigatorObserver> observers = const [],
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  locale: locale,
  supportedLocales: [locale],
  localizationsDelegates: [
    ...delegates,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  navigatorObservers: observers,
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4F46E5),
      brightness: brightness,
    ),
    fontFamily: 'Roboto',
    fontFamilyFallback: const ['NotoSansKhmer'],
    extensions: [theme],
  ),
  builder: (context, app) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduceMotion,
      highContrast: highContrast,
    ),
    child: direction == null
        ? app!
        : Directionality(textDirection: direction, child: app!),
  ),
  home: Scaffold(body: child),
);

/// Pumps an app and returns a context inside it, for opening popups.
Future<BuildContext> pumpHost(
  WidgetTester tester, {
  SmartPopupTheme theme = const SmartPopupTheme(
    style: SmartPopupStyle.material3,
  ),
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool reduceMotion = false,
  bool highContrast = false,
  TextDirection? direction,
  Widget? child,
  List<NavigatorObserver> observers = const [],
}) async {
  late BuildContext context;
  await tester.pumpWidget(
    testApp(
      Builder(
        builder: (c) {
          context = c;
          return child ?? const SizedBox.expand();
        },
      ),
      theme: theme,
      brightness: brightness,
      locale: locale,
      textScale: textScale,
      reduceMotion: reduceMotion,
      highContrast: highContrast,
      direction: direction,
      observers: observers,
    ),
  );
  return context;
}

/// Lets transitions finish. Does not wait for endless animations, such as
/// skeletons.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const SmartVariantData redM = SmartVariantData(
  id: 'red-m',
  options: {'color': 'red', 'size': 'm'},
  price: 40,
  originalPrice: 50,
  stock: 3,
);

const SmartProductData product = SmartProductData(
  id: 'p1',
  name: 'Trail running shoe',
  brand: 'Norrvik',
  category: 'Shoes',
  description:
      'A light shoe with a grippy sole for wet paths and long distances.',
  price: 40,
  originalPrice: 50,
  currencyCode: 'USD',
  rating: 4.6,
  reviewCount: 1284,
  shippingInfo: 'Free delivery',
  optionGroups: [
    SmartOptionGroup(
      id: 'color',
      label: 'Colour',
      options: [
        SmartOption(id: 'red', label: 'Red', color: Color(0xFFDC2626)),
        SmartOption(id: 'blue', label: 'Blue', color: Color(0xFF2563EB)),
      ],
    ),
    SmartOptionGroup(
      id: 'size',
      label: 'Size',
      options: [
        SmartOption(id: 'm', label: 'M'),
        SmartOption(id: 'l', label: 'L'),
      ],
    ),
  ],
  variants: [
    redM,
    SmartVariantData(
      id: 'red-l',
      options: {'color': 'red', 'size': 'l'},
      price: 45,
      stock: 0,
    ),
    SmartVariantData(
      id: 'blue-m',
      options: {'color': 'blue', 'size': 'm'},
      price: 42,
      stock: 20,
    ),
  ],
);

const List<SmartPaymentMethod> payments = [
  SmartPaymentMethod(id: 'card', label: 'Card', description: '•••• 4242'),
  SmartPaymentMethod(id: 'cash', label: 'Cash on delivery'),
  SmartPaymentMethod(
    id: 'wallet',
    label: 'Wallet',
    description: 'Not available for this order',
    isEnabled: false,
  ),
];

final List<SmartShippingMethod> shippings = [
  SmartShippingMethod(
    id: 'standard',
    label: 'Standard',
    price: 0,
    estimatedDelivery: DateTime(2026, 3, 12),
  ),
  const SmartShippingMethod(
    id: 'express',
    label: 'Express',
    price: 4.5,
    currencyCode: 'USD',
    description: 'By courier',
  ),
];

const List<SmartAddress> addresses = [
  SmartAddress(
    id: 'home',
    label: 'Home',
    name: 'Sok Dara',
    address: '12 Example Street, Phnom Penh',
    phone: '000 000 000',
    isDefault: true,
  ),
  SmartAddress(id: 'work', name: 'Sok Dara', address: '5 Sample Road'),
];

final List<SmartCoupon> coupons = [
  SmartCoupon(
    code: 'WELCOME10',
    title: '10% off',
    description: 'First order',
    expiresAt: DateTime(2026, 6, 30),
  ),
  const SmartCoupon(
    code: 'SHIPFREE',
    title: 'Free shipping',
    description: r'From $100',
    isEnabled: false,
  ),
];

const SmartCartData cart = SmartCartData(
  currencyCode: 'USD',
  items: [
    SmartCartItemData(
      id: 'a',
      name: 'Trail running shoe',
      price: 40,
      originalPrice: 50,
      currencyCode: 'USD',
      quantity: 2,
      maxQuantity: 3,
      variantLabel: 'Red, M',
    ),
    SmartCartItemData(
      id: 'b',
      name: 'Merino socks',
      price: 9.5,
      currencyCode: 'USD',
    ),
  ],
  lines: [
    SmartPriceLine('Subtotal', 89.5),
    SmartPriceLine('Discount', 5, kind: SmartPriceLineKind.discount),
    SmartPriceLine('Shipping', 0, isFree: true),
    SmartPriceLine('Total', 84.5, kind: SmartPriceLineKind.total),
  ],
);

final SmartCheckoutData checkout = SmartCheckoutData(
  cart: cart,
  address: addresses.first,
  shippingMethod: shippings.first,
  paymentMethod: payments.first,
);

final List<SmartOrderStep> steps = [
  SmartOrderStep(
    title: 'Order placed',
    time: DateTime(2026, 3, 9, 10, 30),
    status: SmartOrderStepStatus.completed,
  ),
  const SmartOrderStep(
    title: 'On the way',
    description: 'With the courier',
    status: SmartOrderStepStatus.current,
  ),
  const SmartOrderStep(title: 'Delivered'),
];

/// Every dialog of the package, by name.
Map<String, SmartDialogWidget<Object?>> allDialogs() => {
  'SmartAlertDialog': const SmartAlertDialog<bool>(
    title: 'Title',
    message: 'Message',
  ),
  'SmartConfirmDialog': const SmartConfirmDialog(
    title: 'Delete this list?',
    message: 'This cannot be undone.',
    isDestructive: true,
  ),
  'SmartSuccessDialog': const SmartSuccessDialog(message: 'Saved'),
  'SmartErrorDialog': const SmartErrorDialog(
    message: 'No connection',
    cancelText: 'Cancel',
  ),
  'SmartWarningDialog': const SmartWarningDialog(message: 'Low battery'),
  'SmartInfoDialog': const SmartInfoDialog(message: 'New version'),
  'SmartBadgeDialog': const SmartBadgeDialog(
    message: 'Low battery',
    cancelText: 'Cancel',
  ),
  'SmartHeaderDialog': const SmartHeaderDialog(
    title: 'Are you sure?',
    message: 'Do you want to log out?',
    confirmText: 'Yes',
    cancelText: 'No',
  ),
  'SmartLoadingDialog': const SmartLoadingDialog(),
  'SmartProgressDialog': SmartProgressDialog(
    progress: ValueNotifier(0.4),
    onCancel: () {},
  ),
  'SmartPermissionDialog': const SmartPermissionDialog(
    title: 'Allow notifications',
    reasons: ['Order updates', 'Price drops'],
  ),
  'SmartCustomDialog': SmartCustomDialog<void>(
    title: 'Custom',
    builder: (_) => const Text('Content'),
  ),
  'SmartFullscreenDialog': SmartFullscreenDialog<void>(
    title: 'Fullscreen',
    builder: (_) => const Text('Content'),
  ),
  'SmartGlassDialog': SmartGlassDialog<void>(
    title: 'Glass',
    builder: (_) => const Text('Content'),
  ),
  'SmartInputDialog': const SmartInputDialog(title: 'Name', label: 'Name'),
  'SmartProductDialog': SmartProductDialog(
    product: product,
    onWishlistChanged: (_) {},
  ),
  'SmartProductQuickViewDialog': const SmartProductQuickViewDialog(
    product: product,
  ),
  'SmartAddToCartDialog': const SmartAddToCartDialog(
    selection: SmartProductSelection(product: product, quantity: 2),
    variantLabel: 'Red, M',
  ),
  'SmartRemoveCartDialog': const SmartRemoveCartDialog(
    productName: 'Trail running shoe',
    showMoveToWishlist: true,
  ),
  'SmartProductVariantDialog': const SmartProductVariantDialog(
    product: product,
  ),
  'SmartQuantityDialog': const SmartQuantityDialog(
    max: 5,
    unitPrice: 12.5,
    currencyCode: 'USD',
  ),
  'SmartWishlistDialog': const SmartWishlistDialog(
    product: product,
    isWishlisted: true,
    viewText: 'View wishlist',
  ),
  'SmartCouponDialog': SmartCouponDialog(
    coupons: coupons,
    onCodeEntered: (_) => null,
  ),
  'SmartDiscountDialog': const SmartDiscountDialog(
    discount: 0.2,
    code: 'SPRING20',
  ),
  'SmartFlashSaleDialog': SmartFlashSaleDialog(
    product: product,
    endsAt: DateTime(2026, 1, 1, 2, 3, 4),
    now: () => DateTime(2026),
  ),
  'SmartStockStatusDialog': SmartStockStatusDialog(
    product: const SmartProductData(id: 'x', name: 'Lamp', price: 1, stock: 0),
    onNotify: () => true,
  ),
  'SmartPriceChangeDialog': const SmartPriceChangeDialog(
    productName: 'Lamp',
    oldPrice: 20,
    newPrice: 25,
    currencyCode: 'USD',
  ),
  'SmartCheckoutDialog': SmartCheckoutDialog(
    checkout: ValueNotifier(checkout),
    onChangeAddress: () {},
  ),
  'SmartPaymentDialog': SmartPaymentDialog(
    methods: payments,
    selected: payments.first,
    amount: 84.5,
    currencyCode: 'USD',
  ),
  'SmartPaymentSuccessDialog': SmartPaymentSuccessDialog(
    confirmation: SmartPaymentConfirmed(
      reference: 'MOCK-1001',
      amount: 84.5,
      currencyCode: 'USD',
      paidAt: DateTime(2026, 3, 9, 10, 30),
      methodLabel: 'Card',
    ),
  ),
  'SmartPaymentFailedDialog': const SmartPaymentFailedDialog(
    failure: SmartPaymentDeclined(message: 'Declined', code: 'E-51'),
  ),
  'SmartOrderConfirmationDialog': SmartOrderConfirmationDialog(
    orderNumber: 'A-1001',
    estimatedDelivery: DateTime(2026, 3, 12),
  ),
  'SmartOrderCancelDialog': const SmartOrderCancelDialog(
    reasons: ['Ordered by mistake', 'Takes too long'],
  ),
  'SmartOrderTrackingDialog': SmartOrderTrackingDialog(
    steps: ValueNotifier(steps),
    orderNumber: 'A-1001',
    estimatedDelivery: DateTime(2026, 3, 12),
  ),
  'SmartShippingDialog': SmartShippingDialog(
    methods: shippings,
    selected: shippings.first,
  ),
  'SmartAddressDialog': SmartAddressDialog(
    addresses: addresses,
    onAdd: () {},
    onEdit: (_) {},
  ),
  'SmartReviewDialog': const SmartReviewDialog(productName: 'Lamp'),
  'SmartRatingDialog': const SmartRatingDialog(initialRating: 3),
  'SmartLoginRequiredDialog': const SmartLoginRequiredDialog(),
  'SmartDataDialog': SmartDataDialog<String, void>.future(
    fetch: () => SynchronousFuture('data'),
    builder: (_, data) => Text(data),
  ),
};

/// Every sheet of the package, by name.
Map<String, SmartSheetWidget<Object?>> allSheets() {
  Widget content(BuildContext context) => ListView.builder(
    shrinkWrap: true,
    itemCount: 12,
    itemBuilder: (_, i) => ListTile(title: Text('Row $i')),
  );
  return {
    'SmartBottomSheet': SmartBottomSheet<void>(
      title: 'Sheet',
      footer: const Text('Footer'),
      builder: content,
    ),
    'SmartFloatingSheet': SmartFloatingSheet<void>(
      title: 'Floating',
      builder: content,
    ),
    'SmartGlassSheet': SmartGlassSheet<void>(title: 'Glass', builder: content),
    'SmartDraggableSheet': SmartDraggableSheet<void>(
      title: 'Draggable',
      builder: content,
    ),
    'SmartExpandableSheet': SmartExpandableSheet<void>(
      title: 'Expandable',
      builder: content,
    ),
    'SmartFullscreenSheet': SmartFullscreenSheet<void>(
      title: 'Fullscreen',
      builder: content,
    ),
    'SmartAdaptiveSheet': SmartAdaptiveSheet<void>(
      title: 'Adaptive',
      builder: content,
    ),
    'SmartActionSheet': const SmartActionSheet<String>(
      title: 'Actions',
      actions: [
        SmartSheetAction(label: 'Share', value: 's', icon: Icons.share),
        SmartSheetAction(label: 'Delete', value: 'd', isDestructive: true),
      ],
    ),
    'SmartSelectionSheet': SmartSelectionSheet<String>(
      title: 'Country',
      items: const ['Cambodia', 'France', 'Japan'],
      selected: 'Japan',
      searchable: true,
      itemLabel: (item) => item,
    ),
    'SmartMultiSelectionSheet': SmartMultiSelectionSheet<String>(
      title: 'Tags',
      items: const ['New', 'Sale', 'Eco'],
      selected: const ['Sale'],
      itemLabel: (item) => item,
    ),
    'SmartSearchSheet': SmartSearchSheet<String>(
      title: 'Search',
      items: const ['Lamp', 'Chair'],
      itemLabel: (item) => item,
    ),
    'SmartFilterSheet': const SmartFilterSheet(
      groups: [
        SmartFilterGroup(
          id: 'brand',
          label: 'Brand',
          options: [
            SmartFilterOption(id: 'n', label: 'Norrvik', count: 12),
            SmartFilterOption(id: 'k', label: 'Kiri'),
          ],
        ),
      ],
      priceBounds: RangeValues(0, 200),
      currencyCode: 'USD',
    ),
    'SmartSortSheet': SmartSortSheet<String>(
      items: const ['Newest', 'Price'],
      selected: 'Newest',
      itemLabel: (item) => item,
    ),
    'SmartProductSheet': SmartProductSheet(
      product: product,
      onWishlistChanged: (_) {},
    ),
    'SmartCartSheet': SmartCartSheet(
      cart: ValueNotifier(cart),
      onQuantityChanged: (_, _) {},
      onRemove: (_) {},
      onApplyCoupon: (_) => null,
    ),
    'SmartCheckoutSheet': SmartCheckoutSheet(
      checkout: ValueNotifier(checkout),
      onChangePayment: () {},
    ),
    'SmartPaymentMethodSheet': const SmartPaymentMethodSheet(methods: payments),
    'SmartShippingMethodSheet': SmartShippingMethodSheet(methods: shippings),
    'SmartAddressSheet': const SmartAddressSheet(addresses: addresses),
    'SmartProductVariantSheet': const SmartProductVariantSheet(
      product: product,
    ),
    'SmartCouponSheet': SmartCouponSheet(coupons: coupons),
    'SmartReviewSheet': const SmartReviewSheet(),
    'SmartOrderTrackingSheet': SmartOrderTrackingSheet(
      steps: ValueNotifier(steps),
    ),
    'SmartDataSheet': SmartDataSheet<String, void>.future(
      fetch: () => SynchronousFuture('data'),
      builder: (_, data) => Text(data),
    ),
  };
}
