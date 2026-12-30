# Architecture

```text
lib/
  dialog_smart.dart     Public API
  src/
    core/               Opening and closing popups, enums, small helpers
    design_tokens/      Colours, distances, corners, shadows, text
    themes/             SmartPopupTheme and its parts
    styles/             Surfaces: iOS, Material, minimal, glass
    animations/         Transitions and effects
    dialogs/            General, feedback, dynamic, e-commerce
    bottom_sheets/      General, selection, dynamic, e-commerce
    dynamic_data/       States, controllers, builders, pages
    ecommerce/          Product, cart, checkout, payment, shipping, order
    widgets/            Buttons, tiles, fields, state views
    localization/ accessibility/ responsive/
```

Everything under `src` that `dialog_smart.dart` does not export is private.

## Decisions

- **Popups are widgets.** `SmartDialogWidget<T>` and `SmartSheetWidget<T>` add
  `open` and `present`. The static functions create these widgets. That is why
  every popup can be embedded, themed and tested like any widget.
- **`open`, not `show`.** Dart does not allow a static and an inherited member with
  the same name, and `SmartBottomSheet.show` is static.
- **One route class** handles the barrier, themes, reduced motion, duplicates and
  results.
- **Own sheet engine.** Snap points, dragging from scrolling content and adaptive
  layouts go beyond `showModalBottomSheet`.
- **View models.** Classes such as `SmartProductData` describe what is displayed.
  They have no JSON methods and no rules, because those belong to the app.
- **`SmartPopupStyle` is a class, not an enum,** so that apps can add styles.
- **Glass fades itself.** A backdrop filter under an `Opacity` cannot see the page,
  so surfaces animate their own tint and blur.
