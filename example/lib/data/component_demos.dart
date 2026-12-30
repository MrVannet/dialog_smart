// ignore_for_file: prefer_const_constructors
import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import 'catalog.dart';
import 'demo.dart';
import 'samples.dart';

final SmartProductController controller = SmartProductController(product);

/// Widgets to use inside pages.
final List<Demo> componentDemos = [
  Demo(
    name: 'SmartProductCard',
    about: 'A product in a grid or a list.',
    group: 'Products',
    flags: const {'Wishlist button': true},
    build: (flags) => SmartProductCard(
      product: product,
      onTap: () => debugPrint('Open'),
      onWishlistChanged: flags['Wishlist button']
          ? (value) => debugPrint('$value')
          : null,
      onAddToCart: () => debugPrint('Add'),
    ),
    code: (flags) => [
      r'SmartProductCard(',
      r'  product: product,',
      r'''  onTap: () => debugPrint('Open'),''',
      if (flags['Wishlist button'])
        r'''  onWishlistChanged: (value) => debugPrint('$value'),''',
      r'''  onAddToCart: () => debugPrint('Add'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartProductImageGallery',
    about: 'Pictures to swipe through and to zoom.',
    group: 'Products',
    build: (flags) => SmartProductImageGallery(
      images: product.images,
      semanticLabel: product.name,
    ),
    code: (flags) => [
      r'SmartProductImageGallery(',
      r'  images: product.images,',
      r'  semanticLabel: product.name,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartPriceView',
    about: 'A price in any currency, with the earlier price.',
    group: 'Products',
    flags: const {'Discount badge': true},
    build: (flags) => SmartPriceView(
      price: 59,
      originalPrice: 79,
      currencyCode: 'USD',
      showDiscount: flags['Discount badge'],
    ),
    code: (flags) => [
      r'SmartPriceView(',
      r'  price: 59,',
      r'  originalPrice: 79,',
      r'''  currencyCode: 'USD',''',
      if (flags['Discount badge']) r'  showDiscount: true,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartDiscountBadge',
    about: 'How much is saved.',
    group: 'Products',
    build: (flags) => const SmartDiscountBadge(discount: 0.25),
    code: (flags) => [r'const SmartDiscountBadge(discount: 0.25)'].join('\n'),
  ),
  Demo(
    name: 'SmartStockBadge',
    about: 'Availability, in words and with an icon.',
    group: 'Products',
    build: (flags) =>
        const SmartStockBadge(status: SmartStockStatus.lowStock, stock: 3),
    code: (flags) => [
      r'const SmartStockBadge(',
      r'  status: SmartStockStatus.lowStock,',
      r'  stock: 3,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartRatingView',
    about: 'Stars to read. SmartRatingView.input lets people rate.',
    group: 'Products',
    build: (flags) => const SmartRatingView(rating: 4.6, reviewCount: 1284),
    code: (flags) =>
        [r'const SmartRatingView(rating: 4.6, reviewCount: 1284)'].join('\n'),
  ),
  Demo(
    name: 'SmartVariantSelector',
    about: 'Colours and sizes, with combinations that are sold out.',
    group: 'Products',
    build: (flags) => SmartVariantSelector(controller: controller),
    code: (flags) =>
        [r'SmartVariantSelector(controller: controller)'].join('\n'),
  ),
  Demo(
    name: 'SmartQuantityStepper',
    about: 'A number with limits.',
    group: 'Products',
    build: (flags) => SmartQuantityStepper(
      value: 2,
      max: 5,
      onChanged: (value) => debugPrint('$value'),
    ),
    code: (flags) => [
      r'SmartQuantityStepper(',
      r'  value: 2,',
      r'  max: 5,',
      r'''  onChanged: (value) => debugPrint('$value'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartReviewCard',
    about: 'What somebody thinks of a product.',
    group: 'Products',
    build: (flags) => SmartReviewCard(
      author: 'Sample reviewer',
      rating: 5,
      text: 'Warm light, and the shade stays where I put it.',
      isVerified: true,
      date: delivery,
    ),
    code: (flags) => [
      r'SmartReviewCard(',
      r'''  author: 'Sample reviewer',''',
      r'  rating: 5,',
      r'''  text: 'Warm light, and the shade stays where I put it.',''',
      r'  isVerified: true,',
      r'  date: delivery,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartWishlistButton',
    about: 'Remembers a product.',
    group: 'Products',
    build: (flags) => SmartWishlistButton(
      isWishlisted: true,
      onChanged: (value) => debugPrint('$value'),
    ),
    code: (flags) => [
      r'SmartWishlistButton(',
      r'  isWishlisted: true,',
      r'''  onChanged: (value) => debugPrint('$value'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartCartItem',
    about: 'One line of the cart.',
    group: 'Checkout',
    build: (flags) => SmartCartItem(
      item: cart.value.items.first,
      onQuantityChanged: (value) => debugPrint('$value'),
      onRemove: () => debugPrint('Remove'),
    ),
    code: (flags) => [
      r'SmartCartItem(',
      r'  item: cart.value.items.first,',
      r'''  onQuantityChanged: (value) => debugPrint('$value'),''',
      r'''  onRemove: () => debugPrint('Remove'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartOrderSummary',
    about: 'Items and prices of an order.',
    group: 'Checkout',
    build: (flags) => SmartOrderSummary(
      items: cart.value.items,
      lines: cart.value.lines,
      currencyCode: 'USD',
    ),
    code: (flags) => [
      r'SmartOrderSummary(',
      r'  items: cart.value.items,',
      r'  lines: cart.value.lines,',
      r'''  currencyCode: 'USD',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartPriceBreakdown',
    about: 'How a total comes about.',
    group: 'Checkout',
    build: (flags) =>
        SmartPriceBreakdown(lines: cart.value.lines, currencyCode: 'USD'),
    code: (flags) => [
      r'SmartPriceBreakdown(',
      r'  lines: cart.value.lines,',
      r'''  currencyCode: 'USD',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartCouponInput',
    about: 'A field for a code that is checked.',
    group: 'Checkout',
    build: (flags) => SmartCouponInput(
      onApply: (code) => code == 'WELCOME10' ? null : 'Not valid',
    ),
    code: (flags) => [
      r'SmartCouponInput(',
      r'''  onApply: (code) => code == 'WELCOME10' ? null : 'Not valid',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartPaymentMethodTile',
    about: 'One payment method.',
    group: 'Checkout',
    build: (flags) => SmartPaymentMethodTile(
      method: paymentMethods.first,
      isSelected: true,
      onTap: () => debugPrint('Selected'),
    ),
    code: (flags) => [
      r'SmartPaymentMethodTile(',
      r'  method: paymentMethods.first,',
      r'  isSelected: true,',
      r'''  onTap: () => debugPrint('Selected'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartShippingMethodTile',
    about: 'One way to ship.',
    group: 'Checkout',
    build: (flags) => SmartShippingMethodTile(
      method: shippingMethods.last,
      isSelected: false,
      onTap: () => debugPrint('Selected'),
    ),
    code: (flags) => [
      r'SmartShippingMethodTile(',
      r'  method: shippingMethods.last,',
      r'  isSelected: false,',
      r'''  onTap: () => debugPrint('Selected'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartAddressCard',
    about: 'One address.',
    group: 'Checkout',
    build: (flags) => SmartAddressCard(
      address: addressBook.first,
      isSelected: true,
      onEdit: () => debugPrint('Edit'),
    ),
    code: (flags) => [
      r'SmartAddressCard(',
      r'  address: addressBook.first,',
      r'  isSelected: true,',
      r'''  onEdit: () => debugPrint('Edit'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartOrderTimeline',
    about: 'The way of an order.',
    group: 'Orders',
    build: (flags) => SmartOrderTimeline(steps: steps.value),
    code: (flags) => [r'SmartOrderTimeline(steps: steps.value)'].join('\n'),
  ),
  Demo(
    name: 'SmartGlass',
    about: 'The glass on its own, for bars and cards.',
    group: 'General',
    build: (flags) => const SmartGlass(
      padding: EdgeInsets.all(20),
      child: Text('Any widget'),
    ),
    code: (flags) => [
      r'const SmartGlass(',
      r'  padding: EdgeInsets.all(20),',
      r'''  child: Text('Any widget'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartActionButton',
    about: 'A button that shows when its work takes time.',
    group: 'General',
    build: (flags) =>
        SmartActionButton(label: 'Save', onPressed: () => save('button')),
    code: (flags) => [
      r'SmartActionButton(',
      r'''  label: 'Save',''',
      r'''  onPressed: () => save('button'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartSkeleton',
    about: 'A placeholder while something loads.',
    group: 'General',
    build: (flags) => const SmartSkeleton(),
    code: (flags) => [r'const SmartSkeleton()'].join('\n'),
  ),
  Demo(
    name: 'SmartEmptyState',
    about: 'Nothing to show yet.',
    group: 'General',
    build: (flags) => const SmartEmptyState(
      title: 'No orders yet',
      message: 'Your orders appear here.',
    ),
    code: (flags) => [
      r'const SmartEmptyState(',
      r'''  title: 'No orders yet',''',
      r'''  message: 'Your orders appear here.',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartErrorState',
    about: 'Something could not be loaded.',
    group: 'General',
    build: (flags) => SmartErrorState(
      message: 'The server did not answer.',
      onRetry: () => debugPrint('Again'),
    ),
    code: (flags) => [
      r'SmartErrorState(',
      r'''  message: 'The server did not answer.',''',
      r'''  onRetry: () => debugPrint('Again'),''',
      r')',
    ].join('\n'),
  ),
];
