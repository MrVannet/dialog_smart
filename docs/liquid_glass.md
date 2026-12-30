# Liquid Glass

A style inspired by recent system interfaces: blur, tint, a bright rim and a soft
reflection. It is drawn by Flutter and looks the same on every platform. It is not
Apple's native material and does not refract what is behind it.

```dart
SmartDialog.show(
  context,
  title: 'Add to cart',
  message: 'Would you like to add this product?',
  style: SmartPopupStyle.liquidGlass,
);
```

| | |
| :---: | :---: |
| <img src="../screenshots/glass_product_sheet.png" width="250" alt="Light glass"> | <img src="../screenshots/glass_cart_dark.png" width="250" alt="Dark glass"> |

## Adjust it

```dart
const SmartPopupTheme(
  style: SmartPopupStyle.liquidGlass,
  glass: SmartGlassTheme(
    intensity: 0.7,
    blur: 20,
    tint: Color(0xFFEEF2FF),
    borderOpacity: 0.8,
    reflection: 0.3,
  ),
);
```

`intensity` goes from 0, nearly opaque, to 1. Up to the default of 0.5, text in the
default colours has a contrast of at least 4.5:1 over any page. Above 0.5, or with
your own tint, it depends on the page: over dark pages, secondary text in light
glass can become hard to read. Check it on your pages.

## Glass in pages

```dart
const SmartGlass(
  padding: EdgeInsets.all(20),
  child: Text('Any widget'),
);
```

Glass inside glass does not blur a second time.

## Opaque fallback

Glass turns opaque

- in high contrast mode,
- with `SmartGlassTheme(reduceTransparency: true)`,
- with `SmartGlassTheme(enabled: false)`.

Flutter does not tell apps about the "Reduce transparency" setting of iOS and
macOS. Read it with a plugin or a platform channel, or offer a switch, and pass it
on. For slow devices, set `enabled` to false.
