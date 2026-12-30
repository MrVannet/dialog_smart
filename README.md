# Dialog Smart

**Modern, adaptive and data-driven dialog experiences for Flutter.**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Pub points](https://img.shields.io/pub/points/dialog_smart)](https://pub.dev/packages/dialog_smart/score)
![Version 0.0.1](https://img.shields.io/badge/version-0.0.1-4F46E5.svg)
![Flutter 3.47+](https://img.shields.io/badge/Flutter-3.47%2B-02569B.svg?logo=flutter)
![Platforms](https://img.shields.io/badge/platforms-android%20%7C%20ios%20%7C%20web%20%7C%20macos%20%7C%20windows%20%7C%20linux-555.svg)

Dialogs, bottom sheets and shop components that look like iOS on every
platform, with nine more styles from Material 3 to Liquid Glass. They load your data, return typed results and adapt to phones,
tablets and desktops.

| | | |
| :---: | :---: | :---: |
| <img src="screenshots/demo.gif" width="250" alt="A sheet, a success dialog and a dark dialog open one after another"> | <img src="screenshots/ios_product_sheet.png" width="250" alt="Options of a product in an iOS sheet"> | <img src="screenshots/ios_cart_dark.png" width="250" alt="A cart in a dark iOS sheet"> |
| Animated demo | iOS style | Dark mode |

Every image is rendered from the real widgets.

## Features

- **37 dialogs and 24 bottom sheets**: alerts, confirmation, input, progress,
  selection, search, filters, and everything from a product to order tracking.
- **iOS style by default**, on Android, web and desktop too: glass, system colours,
  capsule buttons and iOS controls, in light and dark mode.
- **Nine more styles**: adaptive, Material 3, Material 3 Expressive, Liquid Glass,
  glassmorphism, minimal, premium dark, floating and edge-to-edge. Or your own.
- **Your data**: from an object, a `Future`, a `Stream` or a `Listenable`, with
  loading, empty, error, retry, refresh, paging and search built in.
- **Your models**: a small adapter turns your product class into what the
  components show.
- **Typed results**: `await` returns the product, address or choice.
- **Adaptive**: a sheet on phones can be a dialog on tablets and a side panel on
  desktops.
- **English and Khmer**, right-to-left layouts, and texts you can replace.
- **Accessible**: screen reader labels, keyboard and focus handling, large text,
  reduced motion, high contrast.
- **No state management required**, and no dependency besides `intl`.

## Install

```bash
flutter pub add dialog_smart
```

```dart
import 'package:dialog_smart/dialog_smart.dart';
```

## Quick start

Popups look like iOS without any setup. Add a theme to change that, and the delegate
for texts in the language of your app.

```dart
MaterialApp(
  theme: ThemeData(
    colorSchemeSeed: const Color(0xFF4F46E5),
    extensions: const [SmartPopupTheme(style: SmartPopupStyle.ios)],
  ),
  localizationsDelegates: const [
    SmartDialogLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: const [Locale('en'), Locale('km')],
  home: const HomePage(),
);
```

Ask, and get an answer:

```dart
final delete = await SmartDialog.confirm(
  context,
  title: 'Delete this list?',
  message: 'This cannot be undone.',
  isDestructive: true,
);
```

Load a product and handle every state:

```dart
SmartDialog.async<Product>(
  context,
  fetch: () => repository.getProduct(productId),
  builder: (context, product) => ProductDetailsWidget(product: product),
);
```

Let people pick from your own objects:

```dart
final product = await SmartBottomSheet.select<Product>(
  context,
  items: products,
  searchable: true,
  itemLabel: (product) => product.name,
);
```

Every component is also a widget. Open it, or put it in a page:

```dart
final selection = await SmartProductVariantSheet(
  product: toView(product),
).open(context);
if (selection != null) {
  cart.add(selection.variant?.id, selection.quantity);
}
```

## Gallery

[Dialogs](#dialogs) · [Bottom sheets](#bottom-sheets) · [Styles](#styles) ·
[More](#dark-mode-khmer-and-desktops)

### Dialogs

All 37, in the iOS style. Select a name for its code.
Payments in the pictures are mocked.

#### Badge dialogs

A bright badge on the top edge and round, coloured buttons. It has five tones and
works in every style.

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/badge/warning.png" width="190" alt="Warning badge dialog"> | <img src="screenshots/badge/error.png" width="190" alt="Error badge dialog"> | <img src="screenshots/badge/success.png" width="190" alt="Success badge dialog"> | <img src="screenshots/badge/info.png" width="190" alt="Information badge dialog"> |
| `SmartTone.warning` | `SmartTone.error` | `SmartTone.success` | `SmartTone.info` |

```dart
final confirmed = await SmartDialog.badge(
  context,
  tone: SmartTone.warning,
  title: 'Warning',
  message: 'Dialog description here',
  cancelText: 'Cancel',
);
```

The `icon` can be any widget, such as an animated GIF. This one fills the badge:

<img src="screenshots/badge/gif.gif" width="190" alt="Badge dialog with a ringing bell">

```dart
SmartDialog.badge(
  context,
  icon: ClipOval(child: Image.asset('assets/animations/bell.gif')),
  title: 'New message',
  message: 'Do you want to read it now?',
);
```

Add the file to the assets of your app. Flutter shows only the first frame to people
who prefer less motion.

#### Header dialogs

A coloured header with an animated icon, a plain cancel button and a round confirm
button. It has five tones too, or use your own `headerColor` and `icon`.

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/header/success.png" width="190" alt="Success header dialog"> | <img src="screenshots/header/warning.png" width="190" alt="Warning header dialog"> | <img src="screenshots/header/error.png" width="190" alt="Error header dialog"> | <img src="screenshots/header/info.png" width="190" alt="Information header dialog"> |
| `SmartTone.success` | `SmartTone.warning` | `SmartTone.error` | `SmartTone.info` |

```dart
final leave = await SmartDialog.header(
  context,
  title: 'Are you sure?',
  message: 'Do you want to log out?',
  confirmText: 'Yes',
  cancelText: 'No',
);
```

#### Floating dialogs

A message that floats over the page, with a coloured icon and glow. It closes itself
after four seconds, and the page stays usable meanwhile. People can close it, or swipe
it away. Up to three show at a time.

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/floating/tones.png" width="190" alt="Three floating dialogs"> | <img src="screenshots/floating/swipe.png" width="190" alt="A floating dialog that is swiped away"> | <img src="screenshots/floating/glass.png" width="190" alt="Floating dialogs in Liquid Glass"> | <img src="screenshots/floating/dark.png" width="190" alt="Floating dialogs in the premium dark style"> |
| iOS | Swiping one away | Liquid Glass | Premium dark |

```dart
SmartDialog.floating(
  context,
  tone: SmartTone.success,
  title: 'Order placed',
  message: 'We will tell you when it ships',
);
```

| Option | Effect |
| --- | --- |
| `tone`, `color`, `icon` | Five tones, or your own colour and icon |
| `duration` | Time until it closes, or `null` to keep it open. The time stops while it is hovered or touched, and does not run while a screen reader is on |
| `position` | `SmartFloatingPosition.top` or `bottom` |
| `onTap` | Runs when the message is tapped, which also closes it |
| `showClose` | Whether to show the close button |

<!-- dialogs: written by example/tool/galleries_test.dart -->

#### General

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/dialogs/SmartAlertDialog.png" width="190" alt="SmartAlertDialog"> | <img src="screenshots/dialogs/SmartConfirmDialog.png" width="190" alt="SmartConfirmDialog"> | <img src="screenshots/dialogs/SmartInputDialog.png" width="190" alt="SmartInputDialog"> | <img src="screenshots/dialogs/SmartPermissionDialog.png" width="190" alt="SmartPermissionDialog"> |
| <sub>[`SmartAlertDialog`](docs/dialogs.md#smartalertdialog)</sub> | <sub>[`SmartConfirmDialog`](docs/dialogs.md#smartconfirmdialog)</sub> | <sub>[`SmartInputDialog`](docs/dialogs.md#smartinputdialog)</sub> | <sub>[`SmartPermissionDialog`](docs/dialogs.md#smartpermissiondialog)</sub> |

#### Feedback

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/dialogs/SmartSuccessDialog.png" width="190" alt="SmartSuccessDialog"> | <img src="screenshots/dialogs/SmartErrorDialog.png" width="190" alt="SmartErrorDialog"> | <img src="screenshots/dialogs/SmartWarningDialog.png" width="190" alt="SmartWarningDialog"> | <img src="screenshots/dialogs/SmartInfoDialog.png" width="190" alt="SmartInfoDialog"> |
| <sub>[`SmartSuccessDialog`](docs/dialogs.md#smartsuccessdialog)</sub> | <sub>[`SmartErrorDialog`](docs/dialogs.md#smarterrordialog)</sub> | <sub>[`SmartWarningDialog`](docs/dialogs.md#smartwarningdialog)</sub> | <sub>[`SmartInfoDialog`](docs/dialogs.md#smartinfodialog)</sub> |
| <img src="screenshots/dialogs/SmartBadgeDialog.png" width="190" alt="SmartBadgeDialog"> | <img src="screenshots/dialogs/SmartHeaderDialog.png" width="190" alt="SmartHeaderDialog"> | <img src="screenshots/dialogs/SmartFloatingDialog.png" width="190" alt="SmartFloatingDialog"> | <img src="screenshots/dialogs/SmartLoadingDialog.png" width="190" alt="SmartLoadingDialog"> |
| <sub>[`SmartBadgeDialog`](docs/dialogs.md#smartbadgedialog)</sub> | <sub>[`SmartHeaderDialog`](docs/dialogs.md#smartheaderdialog)</sub> | <sub>[`SmartFloatingDialog`](docs/dialogs.md#smartfloatingdialog)</sub> | <sub>[`SmartLoadingDialog`](docs/dialogs.md#smartloadingdialog)</sub> |
| <img src="screenshots/dialogs/SmartProgressDialog.png" width="190" alt="SmartProgressDialog"> | | | |
| <sub>[`SmartProgressDialog`](docs/dialogs.md#smartprogressdialog)</sub> | | | |

#### Products

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/dialogs/SmartProductDialog.png" width="190" alt="SmartProductDialog"> | <img src="screenshots/dialogs/SmartProductQuickViewDialog.png" width="190" alt="SmartProductQuickViewDialog"> | <img src="screenshots/dialogs/SmartProductVariantDialog.png" width="190" alt="SmartProductVariantDialog"> | <img src="screenshots/dialogs/SmartAddToCartDialog.png" width="190" alt="SmartAddToCartDialog"> |
| <sub>[`SmartProductDialog`](docs/dialogs.md#smartproductdialog)</sub> | <sub>[`SmartProductQuickViewDialog`](docs/dialogs.md#smartproductquickviewdialog)</sub> | <sub>[`SmartProductVariantDialog`](docs/dialogs.md#smartproductvariantdialog)</sub> | <sub>[`SmartAddToCartDialog`](docs/dialogs.md#smartaddtocartdialog)</sub> |
| <img src="screenshots/dialogs/SmartRemoveCartDialog.png" width="190" alt="SmartRemoveCartDialog"> | <img src="screenshots/dialogs/SmartQuantityDialog.png" width="190" alt="SmartQuantityDialog"> | <img src="screenshots/dialogs/SmartWishlistDialog.png" width="190" alt="SmartWishlistDialog"> | <img src="screenshots/dialogs/SmartDiscountDialog.png" width="190" alt="SmartDiscountDialog"> |
| <sub>[`SmartRemoveCartDialog`](docs/dialogs.md#smartremovecartdialog)</sub> | <sub>[`SmartQuantityDialog`](docs/dialogs.md#smartquantitydialog)</sub> | <sub>[`SmartWishlistDialog`](docs/dialogs.md#smartwishlistdialog)</sub> | <sub>[`SmartDiscountDialog`](docs/dialogs.md#smartdiscountdialog)</sub> |
| <img src="screenshots/dialogs/SmartFlashSaleDialog.png" width="190" alt="SmartFlashSaleDialog"> | <img src="screenshots/dialogs/SmartStockStatusDialog.png" width="190" alt="SmartStockStatusDialog"> | <img src="screenshots/dialogs/SmartPriceChangeDialog.png" width="190" alt="SmartPriceChangeDialog"> | |
| <sub>[`SmartFlashSaleDialog`](docs/dialogs.md#smartflashsaledialog)</sub> | <sub>[`SmartStockStatusDialog`](docs/dialogs.md#smartstockstatusdialog)</sub> | <sub>[`SmartPriceChangeDialog`](docs/dialogs.md#smartpricechangedialog)</sub> | |

#### Checkout

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/dialogs/SmartCouponDialog.png" width="190" alt="SmartCouponDialog"> | <img src="screenshots/dialogs/SmartCheckoutDialog.png" width="190" alt="SmartCheckoutDialog"> | <img src="screenshots/dialogs/SmartPaymentDialog.png" width="190" alt="SmartPaymentDialog"> | <img src="screenshots/dialogs/SmartShippingDialog.png" width="190" alt="SmartShippingDialog"> |
| <sub>[`SmartCouponDialog`](docs/dialogs.md#smartcoupondialog)</sub> | <sub>[`SmartCheckoutDialog`](docs/dialogs.md#smartcheckoutdialog)</sub> | <sub>[`SmartPaymentDialog`](docs/dialogs.md#smartpaymentdialog)</sub> | <sub>[`SmartShippingDialog`](docs/dialogs.md#smartshippingdialog)</sub> |
| <img src="screenshots/dialogs/SmartAddressDialog.png" width="190" alt="SmartAddressDialog"> | <img src="screenshots/dialogs/SmartPaymentSuccessDialog.png" width="190" alt="SmartPaymentSuccessDialog"> | <img src="screenshots/dialogs/SmartPaymentFailedDialog.png" width="190" alt="SmartPaymentFailedDialog"> | <img src="screenshots/dialogs/SmartLoginRequiredDialog.png" width="190" alt="SmartLoginRequiredDialog"> |
| <sub>[`SmartAddressDialog`](docs/dialogs.md#smartaddressdialog)</sub> | <sub>[`SmartPaymentSuccessDialog`](docs/dialogs.md#smartpaymentsuccessdialog)</sub> | <sub>[`SmartPaymentFailedDialog`](docs/dialogs.md#smartpaymentfaileddialog)</sub> | <sub>[`SmartLoginRequiredDialog`](docs/dialogs.md#smartloginrequireddialog)</sub> |

#### Orders

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/dialogs/SmartOrderConfirmationDialog.png" width="190" alt="SmartOrderConfirmationDialog"> | <img src="screenshots/dialogs/SmartOrderCancelDialog.png" width="190" alt="SmartOrderCancelDialog"> | <img src="screenshots/dialogs/SmartOrderTrackingDialog.png" width="190" alt="SmartOrderTrackingDialog"> | <img src="screenshots/dialogs/SmartReviewDialog.png" width="190" alt="SmartReviewDialog"> |
| <sub>[`SmartOrderConfirmationDialog`](docs/dialogs.md#smartorderconfirmationdialog)</sub> | <sub>[`SmartOrderCancelDialog`](docs/dialogs.md#smartordercanceldialog)</sub> | <sub>[`SmartOrderTrackingDialog`](docs/dialogs.md#smartordertrackingdialog)</sub> | <sub>[`SmartReviewDialog`](docs/dialogs.md#smartreviewdialog)</sub> |
| <img src="screenshots/dialogs/SmartRatingDialog.png" width="190" alt="SmartRatingDialog"> | | | |
| <sub>[`SmartRatingDialog`](docs/dialogs.md#smartratingdialog)</sub> | | | |

<!-- end of dialogs -->

### Bottom sheets

All 24, in the iOS style. Select a name for its code.

<!-- sheets: written by example/tool/galleries_test.dart -->

#### Checkout

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/sheets/SmartCouponSheet.png" width="190" alt="SmartCouponSheet"> | <img src="screenshots/sheets/SmartCheckoutSheet.png" width="190" alt="SmartCheckoutSheet"> | <img src="screenshots/sheets/SmartPaymentMethodSheet.png" width="190" alt="SmartPaymentMethodSheet"> | <img src="screenshots/sheets/SmartShippingMethodSheet.png" width="190" alt="SmartShippingMethodSheet"> |
| <sub>[`SmartCouponSheet`](docs/bottom_sheets.md#smartcouponsheet)</sub> | <sub>[`SmartCheckoutSheet`](docs/bottom_sheets.md#smartcheckoutsheet)</sub> | <sub>[`SmartPaymentMethodSheet`](docs/bottom_sheets.md#smartpaymentmethodsheet)</sub> | <sub>[`SmartShippingMethodSheet`](docs/bottom_sheets.md#smartshippingmethodsheet)</sub> |
| <img src="screenshots/sheets/SmartAddressSheet.png" width="190" alt="SmartAddressSheet"> | <img src="screenshots/sheets/SmartCartSheet.png" width="190" alt="SmartCartSheet"> | | |
| <sub>[`SmartAddressSheet`](docs/bottom_sheets.md#smartaddresssheet)</sub> | <sub>[`SmartCartSheet`](docs/bottom_sheets.md#smartcartsheet)</sub> | | |

#### Orders

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/sheets/SmartOrderTrackingSheet.png" width="190" alt="SmartOrderTrackingSheet"> | <img src="screenshots/sheets/SmartReviewSheet.png" width="190" alt="SmartReviewSheet"> | | |
| <sub>[`SmartOrderTrackingSheet`](docs/bottom_sheets.md#smartordertrackingsheet)</sub> | <sub>[`SmartReviewSheet`](docs/bottom_sheets.md#smartreviewsheet)</sub> | | |

#### General

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/sheets/SmartBottomSheet.png" width="190" alt="SmartBottomSheet"> | <img src="screenshots/sheets/SmartFloatingSheet.png" width="190" alt="SmartFloatingSheet"> | <img src="screenshots/sheets/SmartGlassSheet.png" width="190" alt="SmartGlassSheet"> | <img src="screenshots/sheets/SmartDraggableSheet.png" width="190" alt="SmartDraggableSheet"> |
| <sub>[`SmartBottomSheet`](docs/bottom_sheets.md#smartbottomsheet)</sub> | <sub>[`SmartFloatingSheet`](docs/bottom_sheets.md#smartfloatingsheet)</sub> | <sub>[`SmartGlassSheet`](docs/bottom_sheets.md#smartglasssheet)</sub> | <sub>[`SmartDraggableSheet`](docs/bottom_sheets.md#smartdraggablesheet)</sub> |
| <img src="screenshots/sheets/SmartExpandableSheet.png" width="190" alt="SmartExpandableSheet"> | <img src="screenshots/sheets/SmartFullscreenSheet.png" width="190" alt="SmartFullscreenSheet"> | <img src="screenshots/sheets/SmartAdaptiveSheet.png" width="190" alt="SmartAdaptiveSheet"> | <img src="screenshots/sheets/SmartActionSheet.png" width="190" alt="SmartActionSheet"> |
| <sub>[`SmartExpandableSheet`](docs/bottom_sheets.md#smartexpandablesheet)</sub> | <sub>[`SmartFullscreenSheet`](docs/bottom_sheets.md#smartfullscreensheet)</sub> | <sub>[`SmartAdaptiveSheet`](docs/bottom_sheets.md#smartadaptivesheet)</sub> | <sub>[`SmartActionSheet`](docs/bottom_sheets.md#smartactionsheet)</sub> |

#### Selection

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/sheets/SmartSelectionSheet.png" width="190" alt="SmartSelectionSheet"> | <img src="screenshots/sheets/SmartMultiSelectionSheet.png" width="190" alt="SmartMultiSelectionSheet"> | <img src="screenshots/sheets/SmartSearchSheet.png" width="190" alt="SmartSearchSheet"> | <img src="screenshots/sheets/SmartFilterSheet.png" width="190" alt="SmartFilterSheet"> |
| <sub>[`SmartSelectionSheet`](docs/bottom_sheets.md#smartselectionsheet)</sub> | <sub>[`SmartMultiSelectionSheet`](docs/bottom_sheets.md#smartmultiselectionsheet)</sub> | <sub>[`SmartSearchSheet`](docs/bottom_sheets.md#smartsearchsheet)</sub> | <sub>[`SmartFilterSheet`](docs/bottom_sheets.md#smartfiltersheet)</sub> |
| <img src="screenshots/sheets/SmartSortSheet.png" width="190" alt="SmartSortSheet"> | | | |
| <sub>[`SmartSortSheet`](docs/bottom_sheets.md#smartsortsheet)</sub> | | | |

#### Products

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/sheets/SmartProductSheet.png" width="190" alt="SmartProductSheet"> | <img src="screenshots/sheets/SmartProductVariantSheet.png" width="190" alt="SmartProductVariantSheet"> | | |
| <sub>[`SmartProductSheet`](docs/bottom_sheets.md#smartproductsheet)</sub> | <sub>[`SmartProductVariantSheet`](docs/bottom_sheets.md#smartproductvariantsheet)</sub> | | |

#### Data

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/sheets/SmartDataSheet.png" width="190" alt="SmartDataSheet"> | | | |
| <sub>[`SmartDataSheet`](docs/bottom_sheets.md#smartdatasheet)</sub> | | | |

<!-- end of sheets -->

### Styles

One line changes the look of everything:
`SmartPopupTheme(style: SmartPopupStyle.liquidGlass)`. `SmartPopupStyle.ios` is the
default. The tenth style, `adaptive`, is Liquid Glass on iOS and macOS and Material 3 elsewhere.

<!-- styles: written by example/tool/galleries_test.dart -->

| | | | |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/styles/ios_dialog.png" width="190" alt="iOS dialog"> | <img src="screenshots/styles/ios_sheet.png" width="190" alt="iOS sheet"> | <img src="screenshots/styles/liquidGlass_dialog.png" width="190" alt="Liquid Glass dialog"> | <img src="screenshots/styles/liquidGlass_sheet.png" width="190" alt="Liquid Glass sheet"> |
| iOS dialog | iOS sheet | Liquid Glass dialog | Liquid Glass sheet |
| <img src="screenshots/styles/glassmorphism_dialog.png" width="190" alt="Glassmorphism dialog"> | <img src="screenshots/styles/glassmorphism_sheet.png" width="190" alt="Glassmorphism sheet"> | <img src="screenshots/styles/premiumDark_dialog.png" width="190" alt="Premium dark dialog"> | <img src="screenshots/styles/premiumDark_sheet.png" width="190" alt="Premium dark sheet"> |
| Glassmorphism dialog | Glassmorphism sheet | Premium dark dialog | Premium dark sheet |
| <img src="screenshots/styles/floating_dialog.png" width="190" alt="Floating dialog"> | <img src="screenshots/styles/floating_sheet.png" width="190" alt="Floating sheet"> | <img src="screenshots/styles/material3_dialog.png" width="190" alt="Material 3 dialog"> | <img src="screenshots/styles/material3_sheet.png" width="190" alt="Material 3 sheet"> |
| Floating dialog | Floating sheet | Material 3 dialog | Material 3 sheet |
| <img src="screenshots/styles/material3Expressive_dialog.png" width="190" alt="Material 3 Expressive dialog"> | <img src="screenshots/styles/material3Expressive_sheet.png" width="190" alt="Material 3 Expressive sheet"> | <img src="screenshots/styles/minimal_dialog.png" width="190" alt="Minimal dialog"> | <img src="screenshots/styles/minimal_sheet.png" width="190" alt="Minimal sheet"> |
| Material 3 Expressive dialog | Material 3 Expressive sheet | Minimal dialog | Minimal sheet |
| <img src="screenshots/styles/edgeToEdge_dialog.png" width="190" alt="Edge-to-edge dialog"> | <img src="screenshots/styles/edgeToEdge_sheet.png" width="190" alt="Edge-to-edge sheet"> | | |
| Edge-to-edge dialog | Edge-to-edge sheet | | |

<!-- end of styles -->

### Dark mode, Khmer and desktops

| | |
| :---: | :---: |
| <img src="screenshots/ios_cart_dark.png" width="250" alt="A cart in a dark iOS sheet"> | <img src="screenshots/khmer.png" width="250" alt="Khmer"> |
| Dark mode | Khmer |

<img src="screenshots/side_panel_desktop.png" width="760" alt="A cart as a side panel on a desktop">

## Payments

The package shows results. It does not process payments. A success can only be
shown with a `SmartPaymentConfirmed`, which your app creates after your server
has confirmed the payment. See [E-commerce](docs/ecommerce.md).

## Guides

- [Getting started](docs/getting_started.md)
- [Dialogs](docs/dialogs.md) and [bottom sheets](docs/bottom_sheets.md)
- [E-commerce](docs/ecommerce.md)
- [Dynamic data](docs/dynamic_data.md)
- [Themes](docs/themes.md), [Liquid Glass](docs/liquid_glass.md) and
  [animations](docs/animations.md)
- [State management](docs/state_management.md): BLoC, Cubit and others
- [Firebase and Supabase](docs/backends.md)
- [Localization](docs/localization.md)
- [Accessibility](docs/accessibility.md)
- [Performance](docs/performance.md)
- [Troubleshooting](docs/troubleshooting.md)
- [API reference](docs/api_reference.md)
- [Architecture](docs/architecture.md) and [testing](docs/testing.md)
- [Contributing](CONTRIBUTING.md) and [publishing](docs/publishing.md)
- [Validation report](docs/validation_report.md): what has been checked, and
  what has not

## Example app

[`example/`](example/) is a shop with fictional products and mocked payments. It
has a live preview, options and source code for every component.

```bash
cd example
flutter run
```

## License

MIT. Copyright 2026 Vannet. See [LICENSE](LICENSE).
