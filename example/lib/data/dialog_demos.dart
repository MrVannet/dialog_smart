// ignore_for_file: prefer_const_constructors
import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import 'catalog.dart';
import 'demo.dart';
import 'samples.dart';

/// Every dialog of the package.
final List<Demo> dialogDemos = [
  Demo(
    name: 'SmartAlertDialog',
    about: 'A message with buttons of your choice.',
    group: 'General',
    flags: const {'Icon': true, 'Close button': false},
    build: (flags) => SmartAlertDialog<String>(
      title: 'Storage almost full',
      message: 'Remove a few downloads to make room.',
      icon: flags['Icon'] ? const Icon(Icons.sd_storage_rounded) : null,
      showClose: flags['Close button'],
      actions: const [
        SmartPopupAction(
          label: 'Later',
          value: 'later',
          kind: SmartActionKind.outlined,
        ),
        SmartPopupAction(label: 'Manage', value: 'manage'),
      ],
    ),
    code: (flags) => [
      r'SmartAlertDialog<String>(',
      r'''  title: 'Storage almost full',''',
      r'''  message: 'Remove a few downloads to make room.',''',
      if (flags['Icon']) r'  icon: const Icon(Icons.sd_storage_rounded),',
      if (flags['Close button']) r'  showClose: true,',
      r'  actions: const [',
      r'    SmartPopupAction(',
      r'''      label: 'Later',''',
      r'''      value: 'later',''',
      r'      kind: SmartActionKind.outlined,',
      r'    ),',
      r'''    SmartPopupAction(label: 'Manage', value: 'manage'),''',
      r'  ],',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartConfirmDialog',
    about: 'Asks before something happens. Can wait for a request.',
    group: 'General',
    flags: const {
      'Destructive': true,
      'Icon': true,
      'Asynchronous confirm': false,
    },
    build: (flags) => SmartConfirmDialog(
      title: 'Delete this list?',
      message: 'The list and its 12 items are removed.',
      confirmText: 'Delete',
      icon: flags['Icon'] ? const Icon(Icons.delete_outline_rounded) : null,
      isDestructive: flags['Destructive'],
      onConfirm: flags['Asynchronous confirm'] ? () => save('delete') : null,
    ),
    code: (flags) => [
      r'SmartConfirmDialog(',
      r'''  title: 'Delete this list?',''',
      r'''  message: 'The list and its 12 items are removed.',''',
      r'''  confirmText: 'Delete',''',
      if (flags['Icon']) r'  icon: const Icon(Icons.delete_outline_rounded),',
      if (flags['Destructive']) r'  isDestructive: true,',
      if (flags['Asynchronous confirm'])
        r'''  onConfirm: () => save('delete'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartInputDialog',
    about: 'One line of text, with validation.',
    group: 'General',
    flags: const {'Message': true, 'Asynchronous confirm': false},
    build: (flags) => SmartInputDialog(
      title: 'Rename list',
      label: 'Name',
      initialValue: 'Living room',
      maxLength: 40,
      validator: (value) => value.trim().isEmpty ? 'Enter a name' : null,
      message: flags['Message']
          ? 'Everyone with access sees the new name.'
          : null,
      onSubmit: flags['Asynchronous confirm'] ? save : null,
    ),
    code: (flags) => [
      r'SmartInputDialog(',
      r'''  title: 'Rename list',''',
      r'''  label: 'Name',''',
      r'''  initialValue: 'Living room',''',
      r'  maxLength: 40,',
      r'''  validator: (value) => value.trim().isEmpty ? 'Enter a name' : null,''',
      if (flags['Message'])
        r'''  message: 'Everyone with access sees the new name.',''',
      if (flags['Asynchronous confirm']) r'  onSubmit: save,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartPermissionDialog',
    about: 'Explains a permission before the system asks.',
    group: 'General',
    build: (flags) => const SmartPermissionDialog(
      title: 'Allow notifications?',
      message: 'You can change this at any time.',
      reasons: ['Know when an order ships', 'Hear about price drops'],
    ),
    code: (flags) => [
      r'const SmartPermissionDialog(',
      r'''  title: 'Allow notifications?',''',
      r'''  message: 'You can change this at any time.',''',
      r'''  reasons: ['Know when an order ships', 'Hear about price drops'],''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartCustomDialog',
    about: 'Your own content in the frame of the package.',
    group: 'General',
    flags: const {'Close button': true},
    build: (flags) => SmartCustomDialog<void>(
      title: 'Opening hours',
      showClose: flags['Close button'],
      builder: (context) => const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text('Monday to Friday'), trailing: Text('9 – 18')),
          ListTile(title: Text('Saturday'), trailing: Text('10 – 16')),
        ],
      ),
    ),
    code: (flags) => [
      r'SmartCustomDialog<void>(',
      r'''  title: 'Opening hours',''',
      if (flags['Close button']) r'  showClose: true,',
      r'  builder: (context) => const Column(',
      r'    mainAxisSize: MainAxisSize.min,',
      r'    children: [',
      r'''      ListTile(title: Text('Monday to Friday'), trailing: Text('9 – 18')),''',
      r'''      ListTile(title: Text('Saturday'), trailing: Text('10 – 16')),''',
      r'    ],',
      r'  ),',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartFullscreenDialog',
    about: 'Fills the window, for longer tasks.',
    group: 'General',
    build: (flags) => SmartFullscreenDialog<bool>(
      title: 'Edit profile',
      actions: const [SmartPopupAction(label: 'Save', value: true)],
      builder: (context) =>
          const SmartTextField(label: 'About you', maxLines: 5),
    ),
    code: (flags) => [
      r'SmartFullscreenDialog<bool>(',
      r'''  title: 'Edit profile',''',
      r'''  actions: const [SmartPopupAction(label: 'Save', value: true)],''',
      r'  builder: (context) => const SmartTextField(',
      r'''    label: 'About you',''',
      r'    maxLines: 5,',
      r'  ),',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartGlassDialog',
    about: 'Always liquid glass, whatever the theme says.',
    group: 'General',
    flags: const {'Close button': true},
    build: (flags) => SmartGlassDialog<void>(
      title: 'Now playing',
      showClose: flags['Close button'],
      builder: (context) => const Text('Slow Morning, side B'),
    ),
    code: (flags) => [
      r'SmartGlassDialog<void>(',
      r'''  title: 'Now playing',''',
      if (flags['Close button']) r'  showClose: true,',
      r'''  builder: (context) => const Text('Slow Morning, side B'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartSuccessDialog',
    about: 'Something worked. The check mark is drawn.',
    group: 'Feedback',
    build: (flags) => const SmartSuccessDialog(
      title: 'Changes saved',
      message: 'Your profile is up to date.',
      confirmText: 'OK',
    ),
    code: (flags) => [
      r'const SmartSuccessDialog(',
      r'''  title: 'Changes saved',''',
      r'''  message: 'Your profile is up to date.',''',
      r'''  confirmText: 'OK',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartErrorDialog',
    about: 'Something failed.',
    group: 'Feedback',
    flags: const {'Cancel button': true},
    build: (flags) => SmartErrorDialog(
      title: 'No connection',
      message: 'Check your network and try again.',
      confirmText: 'Try again',
      cancelText: flags['Cancel button'] ? 'Cancel' : null,
    ),
    code: (flags) => [
      r'SmartErrorDialog(',
      r'''  title: 'No connection',''',
      r'''  message: 'Check your network and try again.',''',
      r'''  confirmText: 'Try again',''',
      if (flags['Cancel button']) r'''  cancelText: 'Cancel',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartWarningDialog',
    about: 'Something needs attention.',
    group: 'Feedback',
    build: (flags) => const SmartWarningDialog(
      title: 'Battery is low',
      message: 'Plug in before you start the update.',
      confirmText: 'OK',
    ),
    code: (flags) => [
      r'const SmartWarningDialog(',
      r'''  title: 'Battery is low',''',
      r'''  message: 'Plug in before you start the update.',''',
      r'''  confirmText: 'OK',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartInfoDialog',
    about: 'Something to know.',
    group: 'Feedback',
    build: (flags) => const SmartInfoDialog(
      title: 'Version 2 is ready',
      message: 'It installs the next time you start the app.',
      confirmText: 'OK',
    ),
    code: (flags) => [
      r'const SmartInfoDialog(',
      r'''  title: 'Version 2 is ready',''',
      r'''  message: 'It installs the next time you start the app.',''',
      r'''  confirmText: 'OK',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartBadgeDialog',
    about: 'A bright badge on the top edge, with round, coloured buttons.',
    group: 'Feedback',
    flags: const {'Success': false, 'Cancel button': true, 'GIF icon': false},
    build: (flags) => SmartBadgeDialog(
      icon: flags['GIF icon']
          ? ClipOval(child: Image.asset('assets/animations/bell.gif'))
          : null,
      tone: flags['Success'] ? SmartTone.success : SmartTone.warning,
      title: flags['Success'] ? 'All set' : 'Leave without saving?',
      message: flags['Success']
          ? 'Your profile is up to date.'
          : 'Your changes will be lost.',
      cancelText: flags['Cancel button'] ? 'Cancel' : null,
    ),
    code: (flags) => [
      if (flags['GIF icon']) ...[
        r'SmartBadgeDialog(',
        r'  icon: ClipOval(',
        r'''    child: Image.asset('assets/animations/bell.gif'),''',
        r'  ),',
      ] else
        r'const SmartBadgeDialog(',
      if (flags['Success']) r'  tone: SmartTone.success,',
      if (flags['Success'])
        r'''  title: 'All set','''
      else
        r'''  title: 'Leave without saving?',''',
      if (flags['Success'])
        r'''  message: 'Your profile is up to date.','''
      else
        r'''  message: 'Your changes will be lost.',''',
      if (flags['Cancel button']) r'''  cancelText: 'Cancel',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartHeaderDialog',
    about: 'A coloured header with an animated icon.',
    group: 'Feedback',
    flags: const {'Warning': false, 'Cancel button': true},
    build: (flags) => SmartHeaderDialog(
      tone: flags['Warning'] ? SmartTone.warning : SmartTone.success,
      title: 'Are you sure?',
      message: 'Do you want to log out?',
      confirmText: 'Yes',
      cancelText: flags['Cancel button'] ? 'No' : null,
    ),
    code: (flags) => [
      r'const SmartHeaderDialog(',
      if (flags['Warning']) r'  tone: SmartTone.warning,',
      r'''  title: 'Are you sure?',''',
      r'''  message: 'Do you want to log out?',''',
      r'''  confirmText: 'Yes',''',
      if (flags['Cancel button']) r'''  cancelText: 'No',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartLoadingDialog',
    about: 'Blocks the app while something short happens.',
    group: 'Feedback',
    build: (flags) => const SmartLoadingDialog(message: 'Preparing your order'),
    code: (flags) =>
        [r'''const SmartLoadingDialog(message: 'Preparing your order')''']
            .join('\n'),
  ),
  Demo(
    name: 'SmartProgressDialog',
    about: 'Progress that is known, from a ValueListenable.',
    group: 'Feedback',
    flags: const {'Cancel button': true},
    build: (flags) => SmartProgressDialog(
      title: 'Uploading photos',
      progress: progress,
      onCancel: flags['Cancel button'] ? () => debugPrint('Cancelled') : null,
    ),
    code: (flags) => [
      r'SmartProgressDialog(',
      r'''  title: 'Uploading photos',''',
      r'  progress: progress,',
      if (flags['Cancel button'])
        r'''  onCancel: () => debugPrint('Cancelled'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartDataDialog',
    about: 'Loads its content and handles every state.',
    group: 'Data',
    build: (flags) => SmartDataDialog<List<String>, void>.future(
      title: 'New arrivals',
      fetch: loadNames,
      builder: (context, names) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final name in names.take(4)) Text(name)],
      ),
    ),
    code: (flags) => [
      r'SmartDataDialog<List<String>, void>.future(',
      r'''  title: 'New arrivals',''',
      r'  fetch: loadNames,',
      r'  builder: (context, names) => Column(',
      r'    mainAxisSize: MainAxisSize.min,',
      r'    crossAxisAlignment: CrossAxisAlignment.start,',
      r'    children: [for (final name in names.take(4)) Text(name)],',
      r'  ),',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartProductDialog',
    about: 'Pictures, price, options and quantity of a product.',
    group: 'Products',
    flags: const {'Wishlist button': true, 'Asynchronous confirm': true},
    build: (flags) => SmartProductDialog(
      product: product,
      onWishlistChanged: flags['Wishlist button']
          ? (value) => debugPrint('$value')
          : null,
      onAddToCart: flags['Asynchronous confirm'] ? save : null,
    ),
    code: (flags) => [
      r'SmartProductDialog(',
      r'  product: product,',
      if (flags['Wishlist button'])
        r'''  onWishlistChanged: (value) => debugPrint('$value'),''',
      if (flags['Asynchronous confirm']) r'  onAddToCart: save,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartProductQuickViewDialog',
    about: 'The essentials, with a way to the details.',
    group: 'Products',
    flags: const {'Wishlist button': true, 'Asynchronous confirm': true},
    build: (flags) => SmartProductQuickViewDialog(
      product: product,
      onWishlistChanged: flags['Wishlist button']
          ? (value) => debugPrint('$value')
          : null,
      onAddToCart: flags['Asynchronous confirm'] ? save : null,
    ),
    code: (flags) => [
      r'SmartProductQuickViewDialog(',
      r'  product: product,',
      if (flags['Wishlist button'])
        r'''  onWishlistChanged: (value) => debugPrint('$value'),''',
      if (flags['Asynchronous confirm']) r'  onAddToCart: save,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartProductVariantDialog',
    about: 'Choose colour, size and quantity.',
    group: 'Products',
    flags: const {'Quantity': true, 'Asynchronous confirm': false},
    build: (flags) => SmartProductVariantDialog(
      product: product,
      showQuantity: flags['Quantity'],
      onConfirm: flags['Asynchronous confirm'] ? save : null,
    ),
    code: (flags) => [
      r'SmartProductVariantDialog(',
      r'  product: product,',
      if (!flags['Quantity']) r'  showQuantity: false,',
      if (flags['Asynchronous confirm']) r'  onConfirm: save,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartAddToCartDialog',
    about: 'Confirms what was added.',
    group: 'Products',
    build: (flags) =>
        SmartAddToCartDialog(selection: selection, variantLabel: 'Coral, S'),
    code: (flags) => [
      r'SmartAddToCartDialog(',
      r'  selection: selection,',
      r'''  variantLabel: 'Coral, S',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartRemoveCartDialog',
    about: 'Asks before an item leaves the cart.',
    group: 'Products',
    flags: const {'Move to wishlist': true},
    build: (flags) => SmartRemoveCartDialog(
      productName: 'Halo Table Lamp',
      showMoveToWishlist: flags['Move to wishlist'],
    ),
    code: (flags) => [
      r'SmartRemoveCartDialog(',
      r'''  productName: 'Halo Table Lamp',''',
      if (flags['Move to wishlist']) r'  showMoveToWishlist: true,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartQuantityDialog',
    about: 'Picks a number within limits.',
    group: 'Products',
    build: (flags) =>
        const SmartQuantityDialog(max: 10, unitPrice: 18, currencyCode: 'USD'),
    code: (flags) => [
      r'const SmartQuantityDialog(',
      r'  max: 10,',
      r'  unitPrice: 18,',
      r'''  currencyCode: 'USD',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartWishlistDialog',
    about: 'Tells that the wishlist has changed.',
    group: 'Products',
    build: (flags) => SmartWishlistDialog(
      product: product,
      isWishlisted: true,
      viewText: 'View wishlist',
    ),
    code: (flags) => [
      r'SmartWishlistDialog(',
      r'  product: product,',
      r'  isWishlisted: true,',
      r'''  viewText: 'View wishlist',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartDiscountDialog',
    about: 'Presents an offer.',
    group: 'Products',
    flags: const {'Coupon code': true},
    build: (flags) => SmartDiscountDialog(
      discount: 0.2,
      title: '20% off lamps',
      message: 'Until Sunday, on every lamp in the shop.',
      code: flags['Coupon code'] ? 'LIGHT20' : null,
    ),
    code: (flags) => [
      r'SmartDiscountDialog(',
      r'  discount: 0.2,',
      r'''  title: '20% off lamps',''',
      r'''  message: 'Until Sunday, on every lamp in the shop.',''',
      if (flags['Coupon code']) r'''  code: 'LIGHT20',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartFlashSaleDialog',
    about: 'An offer with a real end. Counts down to it.',
    group: 'Products',
    build: (flags) => SmartFlashSaleDialog(product: product, endsAt: saleEnd),
    code: (flags) => [
      r'SmartFlashSaleDialog(',
      r'  product: product,',
      r'  endsAt: saleEnd,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartStockStatusDialog',
    about: 'Availability of a product.',
    group: 'Products',
    flags: const {'Notify me': true},
    build: (flags) => SmartStockStatusDialog(
      product: soldOut,
      onNotify: flags['Notify me'] ? () => save('notify') : null,
    ),
    code: (flags) => [
      r'SmartStockStatusDialog(',
      r'  product: soldOut,',
      if (flags['Notify me']) r'''  onNotify: () => save('notify'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartPriceChangeDialog',
    about: 'A price changed since it was put in the cart.',
    group: 'Products',
    build: (flags) => const SmartPriceChangeDialog(
      productName: 'Drift Headphones',
      oldPrice: 189,
      newPrice: 209,
      currencyCode: 'USD',
    ),
    code: (flags) => [
      r'const SmartPriceChangeDialog(',
      r'''  productName: 'Drift Headphones',''',
      r'  oldPrice: 189,',
      r'  newPrice: 209,',
      r'''  currencyCode: 'USD',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartCouponDialog',
    about: 'Pick a coupon or type a code.',
    group: 'Checkout',
    flags: const {'Coupon code': true},
    build: (flags) => SmartCouponDialog(
      coupons: couponList,
      onCodeEntered: flags['Coupon code']
          ? (code) => code == 'WELCOME10' ? null : 'Not valid'
          : null,
    ),
    code: (flags) => [
      r'SmartCouponDialog(',
      r'  coupons: couponList,',
      if (flags['Coupon code']) r'''  onCodeEntered: (code) => code == 'WELCOME10' ? null : 'Not valid',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartCheckoutDialog',
    about: 'Everything about the order before it is placed.',
    group: 'Checkout',
    flags: const {'Asynchronous confirm': true},
    build: (flags) => SmartCheckoutDialog(
      checkout: checkout,
      onChangeAddress: () => debugPrint('Choose an address'),
      onChangePayment: () => debugPrint('Choose a payment method'),
      onPlaceOrder: flags['Asynchronous confirm'] ? () => save('order') : null,
    ),
    code: (flags) => [
      r'SmartCheckoutDialog(',
      r'  checkout: checkout,',
      r'''  onChangeAddress: () => debugPrint('Choose an address'),''',
      r'''  onChangePayment: () => debugPrint('Choose a payment method'),''',
      if (flags['Asynchronous confirm'])
        r'''  onPlaceOrder: () => save('order'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartPaymentDialog',
    about: 'Pick a payment method.',
    group: 'Checkout',
    build: (flags) => SmartPaymentDialog(
      methods: paymentMethods,
      selected: paymentMethods.first,
      amount: 122.4,
      currencyCode: 'USD',
    ),
    code: (flags) => [
      r'SmartPaymentDialog(',
      r'  methods: paymentMethods,',
      r'  selected: paymentMethods.first,',
      r'  amount: 122.4,',
      r'''  currencyCode: 'USD',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartShippingDialog',
    about: 'Pick how the order travels.',
    group: 'Checkout',
    build: (flags) => SmartShippingDialog(
      methods: shippingMethods,
      selected: shippingMethods.first,
    ),
    code: (flags) => [
      r'SmartShippingDialog(',
      r'  methods: shippingMethods,',
      r'  selected: shippingMethods.first,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartAddressDialog',
    about: 'Pick, add or edit an address.',
    group: 'Checkout',
    build: (flags) => SmartAddressDialog(
      addresses: addressBook,
      selected: addressBook.first,
      onAdd: () => debugPrint('Add'),
      onEdit: (address) => debugPrint('Edit ${address.id}'),
    ),
    code: (flags) => [
      r'SmartAddressDialog(',
      r'  addresses: addressBook,',
      r'  selected: addressBook.first,',
      r'''  onAdd: () => debugPrint('Add'),''',
      r'''  onEdit: (address) => debugPrint('Edit ${address.id}'),''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartPaymentSuccessDialog',
    about: 'Needs a confirmation from your server. This one is mocked.',
    group: 'Checkout',
    flags: const {'Track order': true},
    build: (flags) => SmartPaymentSuccessDialog(
      confirmation: confirmation,
      notice: const Text('Mock payment. No money was moved.'),
      showTrackOrder: flags['Track order'],
    ),
    code: (flags) => [
      r'SmartPaymentSuccessDialog(',
      r'  confirmation: confirmation,',
      r'''  notice: const Text('Mock payment. No money was moved.'),''',
      if (!flags['Track order']) r'  showTrackOrder: false,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartPaymentFailedDialog',
    about: 'A payment that was declined. This one is mocked.',
    group: 'Checkout',
    build: (flags) => const SmartPaymentFailedDialog(
      failure: SmartPaymentDeclined(
        message: 'Mock result: the card was declined.',
        code: 'MOCK-DECLINED',
      ),
    ),
    code: (flags) => [
      r'const SmartPaymentFailedDialog(',
      r'  failure: SmartPaymentDeclined(',
      r'''    message: 'Mock result: the card was declined.',''',
      r'''    code: 'MOCK-DECLINED',''',
      r'  ),',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartLoginRequiredDialog',
    about: 'Explains why an account is needed.',
    group: 'Checkout',
    build: (flags) => const SmartLoginRequiredDialog(
      message: 'Sign in to keep your wishlist on every device.',
    ),
    code: (flags) => [
      r'const SmartLoginRequiredDialog(',
      r'''  message: 'Sign in to keep your wishlist on every device.',''',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartOrderConfirmationDialog',
    about: 'The order has been placed.',
    group: 'Orders',
    build: (flags) => SmartOrderConfirmationDialog(
      orderNumber: 'DEMO-1001',
      estimatedDelivery: delivery,
    ),
    code: (flags) => [
      r'SmartOrderConfirmationDialog(',
      r'''  orderNumber: 'DEMO-1001',''',
      r'  estimatedDelivery: delivery,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartOrderCancelDialog',
    about: 'Asks for the reason of a cancellation.',
    group: 'Orders',
    flags: const {'Asynchronous confirm': true},
    build: (flags) => SmartOrderCancelDialog(
      reasons: const ['Ordered by mistake', 'Found it elsewhere', 'Too slow'],
      onCancelOrder: flags['Asynchronous confirm'] ? save : null,
    ),
    code: (flags) => [
      r'SmartOrderCancelDialog(',
      r'''  reasons: const ['Ordered by mistake', 'Found it elsewhere', 'Too slow'],''',
      if (flags['Asynchronous confirm']) r'  onCancelOrder: save,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartOrderTrackingDialog',
    about: 'Where the order is. Follows a ValueListenable.',
    group: 'Orders',
    build: (flags) => SmartOrderTrackingDialog(
      orderNumber: 'DEMO-1001',
      estimatedDelivery: delivery,
      steps: steps,
    ),
    code: (flags) => [
      r'SmartOrderTrackingDialog(',
      r'''  orderNumber: 'DEMO-1001',''',
      r'  estimatedDelivery: delivery,',
      r'  steps: steps,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartReviewDialog',
    about: 'Stars and a text.',
    group: 'Orders',
    flags: const {'Asynchronous confirm': true},
    build: (flags) => SmartReviewDialog(
      productName: 'Halo Table Lamp',
      onSubmit: flags['Asynchronous confirm'] ? save : null,
    ),
    code: (flags) => [
      r'SmartReviewDialog(',
      r'''  productName: 'Halo Table Lamp',''',
      if (flags['Asynchronous confirm']) r'  onSubmit: save,',
      r')',
    ].join('\n'),
  ),
  Demo(
    name: 'SmartRatingDialog',
    about: 'Stars only.',
    group: 'Orders',
    build: (flags) => const SmartRatingDialog(title: 'How was the delivery?'),
    code: (flags) => [
      r'const SmartRatingDialog(',
      r'''  title: 'How was the delivery?',''',
      r')',
    ].join('\n'),
  ),
];
