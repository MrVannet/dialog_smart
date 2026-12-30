# Dialog Smart

**Modern, adaptive and data-driven dialog experiences for Flutter.**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Version 0.0.1](https://img.shields.io/badge/version-0.0.1-4F46E5.svg)
![Flutter 3.47+](https://img.shields.io/badge/Flutter-3.47%2B-02569B.svg?logo=flutter)
![Platforms](https://img.shields.io/badge/platforms-android%20%7C%20ios%20%7C%20web%20%7C%20macos%20%7C%20windows%20%7C%20linux-555.svg)

Dialogs, bottom sheets and shop components in nine styles, from Material 3 to
Liquid Glass. They load your data, return typed results and adapt to phones,
tablets and desktops.

| | | |
| :---: | :---: | :---: |
| <img src="screenshots/demo.gif" width="250" alt="A sheet, a success dialog and a dark dialog open one after another"> | <img src="screenshots/glass_product_sheet.png" width="250" alt="Options of a product in a glass sheet"> | <img src="screenshots/glass_cart_dark.png" width="250" alt="A cart in a dark glass sheet"> |
| Animated demo | Liquid Glass | Dark mode |

Every image is rendered from the real widgets.

## Features

- **38 dialogs and 24 bottom sheets**: alerts, confirmation, input, progress,
  selection, search, filters, and everything from a product to order tracking.
- **Nine styles**: adaptive, Material 3, Material 3 Expressive, Liquid Glass,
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

Add a theme once. Without it, the package follows your Material theme.

```dart
MaterialApp(
  theme: ThemeData(
    colorSchemeSeed: const Color(0xFF4F46E5),
    extensions: const [SmartPopupTheme(style: SmartPopupStyle.liquidGlass)],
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

| | | |
| :---: | :---: | :---: |
| <img src="screenshots/material_product_dialog.png" width="250" alt="Product dialog"> | <img src="screenshots/payment_success_mock.png" width="250" alt="Payment result, mocked"> | <img src="screenshots/khmer.png" width="250" alt="Khmer"> |
| `SmartProductDialog` | `SmartPaymentSuccessDialog` | Khmer |

<img src="screenshots/side_panel_desktop.png" width="760" alt="A cart as a side panel on a desktop">

All components with pictures and code: [dialogs](docs/dialogs.md),
[bottom sheets](docs/bottom_sheets.md).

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
