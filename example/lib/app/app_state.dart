import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/fake_shop.dart';

/// Window in which the app is previewed.
enum PreviewWindow {
  full(null),
  mobile(Size(390, 844)),
  tablet(Size(820, 1180)),
  desktop(Size(1280, 800));

  const PreviewWindow(this.size);

  final Size? size;
}

/// Settings and shop of the demo.
///
/// The package does not ask for a particular way to manage state. This is a
/// plain [ChangeNotifier].
class AppState extends ChangeNotifier {
  AppState({this.shop = const FakeShop()}) {
    _updateCart();
  }

  final FakeShop shop;

  // Settings.
  SmartPopupStyle style = SmartPopupStyle.liquidGlass;
  Brightness brightness = Brightness.light;
  Locale locale = const Locale('en');
  String animation = 'scale';
  int durationMs = 260;
  bool useSheets = true;
  PreviewWindow window = PreviewWindow.full;
  Color seed = const Color(0xFF4F46E5);
  double radius = 28;
  double glassIntensity = 0.5;
  double glassBlur = 24;
  bool reduceTransparency = false;
  double backdropBlur = 0;

  /// Changes settings: `state.update(() => state.useSheets = true)`.
  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  SmartPopupTheme get popupTheme => SmartPopupTheme(
    style: style,
    radius: SmartRadiusTokens(popup: radius),
    glass: SmartGlassTheme(
      intensity: glassIntensity,
      blur: glassBlur,
      reduceTransparency: reduceTransparency,
    ),
    animation: SmartAnimationTheme(
      animation: SmartAnimation.presets[animation]!,
      duration: Duration(milliseconds: durationMs),
    ),
    backdrop: SmartBackdrop(blur: backdropBlur),
  );

  // Shop.
  final ValueNotifier<SmartCartData> cart = ValueNotifier(
    const SmartCartData(currencyCode: 'USD'),
  );
  late final ValueNotifier<SmartCheckoutData> checkout = ValueNotifier(
    SmartCheckoutData(cart: cart.value),
  );
  final ValueNotifier<List<SmartOrderStep>> order = ValueNotifier(
    orderSteps(0),
  );
  final Set<String> wishlist = {'chair'};
  final List<SmartAddress> addresses = [...addressBook];
  SmartAddress address = addressBook.first;
  SmartShippingMethod shipping = shippingMethods.first;
  SmartPaymentMethod payment = paymentMethods.first;
  String? couponCode;
  int orderProgress = 0;

  final List<SmartCartItemData> _items = [];

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  num get total => cart.value.lines.last.amount;

  SmartProductData view(Product product) =>
      toView(product, isWishlisted: wishlist.contains(product.id));

  void add(SmartProductSelection selection) {
    final variant = selection.variant;
    final id = variant?.id ?? selection.product.id;
    final index = _items.indexWhere((item) => item.id == id);
    final stock = variant?.stock ?? selection.product.stock ?? 99;
    final quantity =
        selection.quantity + (index < 0 ? 0 : _items[index].quantity);
    final item = SmartCartItemData(
      id: id,
      name: selection.product.name,
      price: variant?.price ?? selection.product.price,
      originalPrice: variant?.originalPrice,
      currencyCode: 'USD',
      quantity: quantity.clamp(1, stock),
      maxQuantity: stock,
      image: (variant?.images ?? selection.product.images).first,
      variantLabel: variantLabel(selection),
    );
    index < 0 ? _items.add(item) : _items[index] = item;
    _updateCart();
  }

  void setQuantity(SmartCartItemData item, int quantity) {
    final index = _items.indexWhere((other) => other.id == item.id);
    if (index < 0) return;
    _items[index] = SmartCartItemData(
      id: item.id,
      name: item.name,
      price: item.price,
      originalPrice: item.originalPrice,
      currencyCode: item.currencyCode,
      quantity: quantity,
      maxQuantity: item.maxQuantity,
      image: item.image,
      variantLabel: item.variantLabel,
    );
    _updateCart();
  }

  void remove(SmartCartItemData item) {
    _items.removeWhere((other) => other.id == item.id);
    _updateCart();
  }

  void clearCart() {
    _items.clear();
    couponCode = null;
    _updateCart();
  }

  void setWishlisted(String id, bool value) =>
      update(() => value ? wishlist.add(id) : wishlist.remove(id));

  /// Returns the text to show when [code] cannot be used.
  Future<String?> applyCoupon(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (code.trim().toUpperCase() != 'WELCOME10') {
      return 'This demo only knows WELCOME10';
    }
    couponCode = 'WELCOME10';
    _updateCart();
    return null;
  }

  void removeCoupon() {
    couponCode = null;
    _updateCart();
  }

  void chooseCheckout({
    SmartAddress? address,
    SmartShippingMethod? shipping,
    SmartPaymentMethod? payment,
  }) {
    this.address = address ?? this.address;
    this.shipping = shipping ?? this.shipping;
    this.payment = payment ?? this.payment;
    _updateCart();
  }

  void setOrderProgress(int value) {
    orderProgress = value;
    order.value = orderSteps(value);
    notifyListeners();
  }

  /// The totals are the shop's business, so they are calculated here.
  void _updateCart() {
    final km = locale.languageCode == 'km';
    final subtotal = _items.fold<num>(
      0,
      (sum, item) => sum + item.price * item.quantity,
    );
    final discount = couponCode == null ? 0 : subtotal * 0.1;
    final delivery = _items.isEmpty ? 0 : shipping.price;
    cart.value = SmartCartData(
      currencyCode: 'USD',
      couponCode: couponCode,
      items: [..._items],
      lines: [
        SmartPriceLine(km ? 'សរុបរង' : 'Subtotal', subtotal),
        if (discount > 0)
          SmartPriceLine(
            km ? 'បញ្ចុះតម្លៃ' : 'Discount',
            discount,
            kind: SmartPriceLineKind.discount,
          ),
        SmartPriceLine(
          km ? 'ការដឹកជញ្ជូន' : 'Shipping',
          delivery,
          isFree: delivery == 0,
        ),
        SmartPriceLine(
          km ? 'សរុប' : 'Total',
          subtotal - discount + delivery,
          kind: SmartPriceLineKind.total,
        ),
      ],
    );
    checkout.value = SmartCheckoutData(
      cart: cart.value,
      address: address,
      shippingMethod: shipping,
      paymentMethod: payment,
      canPlaceOrder: _items.isNotEmpty,
    );
    notifyListeners();
  }

  void setLocale(Locale value) {
    locale = value;
    _updateCart();
  }

  @override
  void dispose() {
    cart.dispose();
    checkout.dispose();
    order.dispose();
    super.dispose();
  }
}

/// Makes the [AppState] available.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);
}

extension AppContext on BuildContext {
  /// Listens to the state.
  AppState get app => dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Reads the state, for callbacks.
  AppState get readApp => getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
