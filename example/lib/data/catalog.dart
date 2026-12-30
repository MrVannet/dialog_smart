import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

/// The app's own product model. The package never sees it; [toView] turns it
/// into what the components display.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.maker,
    required this.kind,
    required this.cents,
    this.oldCents,
    required this.stock,
    required this.rating,
    required this.reviews,
    required this.text,
    this.sizes = const [],
  });

  /// For example from a REST response.
  factory Product.fromJson(Map<String, Object?> json) => Product(
    id: json['id']! as String,
    title: json['title']! as String,
    maker: json['maker']! as String,
    kind: json['kind']! as String,
    cents: json['cents']! as int,
    oldCents: json['old_cents'] as int?,
    stock: json['stock']! as int,
    rating: (json['rating']! as num).toDouble(),
    reviews: json['reviews']! as int,
    text: json['text']! as String,
    sizes: [...?(json['sizes'] as List<Object?>?)?.cast<String>()],
  );

  final String id;
  final String title;
  final String maker;
  final String kind;
  final int cents;
  final int? oldCents;
  final int stock;
  final double rating;
  final int reviews;
  final String text;
  final List<String> sizes;

  Product copyWith({int? cents, int? stock}) => Product(
    id: id,
    title: title,
    maker: maker,
    kind: kind,
    cents: cents ?? this.cents,
    oldCents: oldCents,
    stock: stock ?? this.stock,
    rating: rating,
    reviews: reviews,
    text: text,
    sizes: sizes,
  );
}

const _colors = {
  'coral': ('Coral', Color(0xFFFB7185)),
  'ocean': ('Ocean', Color(0xFF60A5FA)),
  'forest': ('Forest', Color(0xFF4ADE80)),
};

ImageProvider productImage(String id, String color) =>
    AssetImage('assets/products/${id}_$color.png');

/// Adapter from [Product] to the data of the components.
SmartProductData toView(Product product, {bool isWishlisted = false}) {
  final price = product.cents / 100;
  final sizes = product.sizes.isEmpty ? [null] : product.sizes;
  return SmartProductData(
    id: product.id,
    name: product.title,
    brand: product.maker,
    category: product.kind,
    price: price,
    originalPrice: product.oldCents == null ? null : product.oldCents! / 100,
    currencyCode: 'USD',
    description: product.text,
    stock: product.stock,
    rating: product.rating,
    reviewCount: product.reviews,
    shippingInfo: 'Free delivery over \$75',
    estimatedDelivery: DateTime.now().add(const Duration(days: 4)),
    isWishlisted: isWishlisted,
    images: [for (final color in _colors.keys) productImage(product.id, color)],
    optionGroups: [
      SmartOptionGroup(
        id: 'color',
        label: 'Colour',
        options: [
          for (final MapEntry(key: id, value: (label, color))
              in _colors.entries)
            SmartOption(id: id, label: label, color: color),
        ],
      ),
      if (product.sizes.isNotEmpty)
        SmartOptionGroup(
          id: 'size',
          label: 'Size',
          options: [
            for (final size in product.sizes)
              SmartOption(id: size, label: size),
          ],
        ),
    ],
    variants: [
      for (final color in _colors.keys)
        for (final (index, size) in sizes.indexed)
          SmartVariantData(
            id: '${product.id}-$color-${size ?? 'one'}',
            options: {'color': color, 'size': ?size},
            price: price + index * 6,
            originalPrice: product.oldCents == null
                ? null
                : product.oldCents! / 100 + index * 6,
            // Shows how a combination that is sold out looks.
            stock: color == 'forest' && index == sizes.length - 1
                ? 0
                : product.stock,
            images: [
              productImage(product.id, color),
              for (final other in _colors.keys)
                if (other != color) productImage(product.id, other),
            ],
          ),
    ],
  );
}

String variantLabel(SmartProductSelection selection) => [
  for (final group in selection.product.optionGroups)
    for (final option in group.options)
      if (selection.variant?.options[group.id] == option.id) option.label,
].join(', ');

/// Fictional products.
const List<Product> products = [
  Product(
    id: 'lamp',
    title: 'Halo Table Lamp',
    maker: 'Norrvik',
    kind: 'Home',
    cents: 5900,
    oldCents: 7900,
    stock: 14,
    rating: 4.7,
    reviews: 1284,
    text:
        'A dimmable lamp with a warm glow. The shade is made from recycled '
        'cotton and turns in every direction.',
    sizes: ['S', 'M', 'L'],
  ),
  Product(
    id: 'headphones',
    title: 'Drift Headphones',
    maker: 'Aurelle',
    kind: 'Audio',
    cents: 18900,
    oldCents: 24900,
    stock: 4,
    rating: 4.5,
    reviews: 862,
    text:
        'Closed headphones with soft cushions, 40 hours of battery life and a '
        'case that folds flat.',
  ),
  Product(
    id: 'backpack',
    title: 'Mekong Daypack',
    maker: 'Kiri Goods',
    kind: 'Travel',
    cents: 8400,
    stock: 32,
    rating: 4.8,
    reviews: 431,
    text:
        'Room for a laptop, a jacket and lunch. The fabric keeps light rain '
        'out.',
    sizes: ['18 L', '24 L'],
  ),
  Product(
    id: 'watch',
    title: 'Meridian Watch',
    maker: 'Aurelle',
    kind: 'Accessories',
    cents: 14900,
    stock: 0,
    rating: 4.2,
    reviews: 97,
    text: 'A quiet quartz movement behind domed glass, on a woven strap.',
  ),
  Product(
    id: 'mug',
    title: 'Slow Morning Mug',
    maker: 'Kiri Goods',
    kind: 'Home',
    cents: 1800,
    stock: 120,
    rating: 4.9,
    reviews: 2310,
    text: 'Hand-glazed stoneware that keeps coffee warm. Holds 350 ml.',
  ),
  Product(
    id: 'chair',
    title: 'Fold Lounge Chair',
    maker: 'Norrvik',
    kind: 'Home',
    cents: 32900,
    oldCents: 38900,
    stock: 7,
    rating: 4.4,
    reviews: 188,
    text: 'A wide seat with a moulded back on oiled ash legs.',
  ),
  Product(
    id: 'speaker',
    title: 'Pebble Speaker',
    maker: 'Aurelle',
    kind: 'Audio',
    cents: 9900,
    stock: 3,
    rating: 4.1,
    reviews: 540,
    text: 'Two drivers in a small cabinet. Pairs with a second one for stereo.',
  ),
  Product(
    id: 'bottle',
    title: 'Trail Bottle',
    maker: 'Kiri Goods',
    kind: 'Travel',
    cents: 2600,
    oldCents: 3200,
    stock: 58,
    rating: 4.6,
    reviews: 1022,
    text: 'Insulated steel that keeps drinks cold for a day.',
    sizes: ['500 ml', '750 ml'],
  ),
];

const List<SmartPaymentMethod> paymentMethods = [
  SmartPaymentMethod(
    id: 'success',
    label: 'Mock card, succeeds',
    description: 'Demo only. No money is moved.',
    icon: Icon(Icons.credit_card_rounded),
  ),
  SmartPaymentMethod(
    id: 'decline',
    label: 'Mock card, is declined',
    description: 'Demo only',
    icon: Icon(Icons.credit_card_off_rounded),
  ),
  SmartPaymentMethod(
    id: 'pending',
    label: 'Mock bank transfer, stays pending',
    description: 'Demo only',
    icon: Icon(Icons.account_balance_rounded),
  ),
];

final List<SmartShippingMethod> shippingMethods = [
  SmartShippingMethod(
    id: 'standard',
    label: 'Standard',
    price: 0,
    currencyCode: 'USD',
    estimatedDelivery: DateTime.now().add(const Duration(days: 4)),
  ),
  SmartShippingMethod(
    id: 'express',
    label: 'Express',
    price: 9,
    currencyCode: 'USD',
    estimatedDelivery: DateTime.now().add(const Duration(days: 1)),
    icon: const Icon(Icons.bolt_rounded),
  ),
];

const List<SmartAddress> addressBook = [
  SmartAddress(
    id: 'home',
    label: 'Home',
    name: 'Sample Customer',
    address: '12 Example Street, Phnom Penh',
    phone: '000 000 000',
    isDefault: true,
  ),
  SmartAddress(
    id: 'office',
    label: 'Office',
    name: 'Sample Customer',
    address: '5 Sample Road, Siem Reap',
  ),
];

final List<SmartCoupon> couponList = [
  SmartCoupon(
    code: 'WELCOME10',
    title: '10% off your order',
    description: 'For everyone in this demo',
    expiresAt: DateTime.now().add(const Duration(days: 30)),
  ),
  const SmartCoupon(
    code: 'BIGSPENDER',
    title: r'$50 off',
    description: r'For orders over $1,000',
    isEnabled: false,
  ),
];

List<SmartOrderStep> orderSteps(int current) => [
  for (final (index, (title, text, icon)) in const [
    ('Order placed', 'We have received your order.', Icons.receipt_long),
    ('Packed', 'Your parcel is ready.', Icons.inventory_2_outlined),
    ('On the way', 'The courier has your parcel.', Icons.local_shipping),
    ('Delivered', null, Icons.home_outlined),
  ].indexed)
    SmartOrderStep(
      title: title,
      description: text,
      icon: icon,
      time: index <= current
          ? DateTime.now().subtract(Duration(hours: (current - index) * 7))
          : null,
      status: index < current || current == 3
          ? SmartOrderStepStatus.completed
          : index == current
          ? SmartOrderStepStatus.current
          : SmartOrderStepStatus.upcoming,
    ),
];
