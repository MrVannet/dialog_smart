# Themes

A `SmartPopupTheme` is a Material `ThemeExtension`. It applies to every popup and
component of the app:

```dart
ThemeData(
  colorSchemeSeed: Colors.teal,
  extensions: const [
    SmartPopupTheme(
      style: SmartPopupStyle.material3Expressive,
      radius: SmartRadiusTokens(popup: 24, button: 12),
      typography: SmartTypographyTokens(fontFamily: 'Inter'),
      backdrop: SmartBackdrop(opacity: 0.3, blur: 4),
      dialog: SmartDialogTheme(maxWidth: 480),
      bottomSheet: SmartBottomSheetTheme(panelWidth: 480),
    ),
  ],
);
```

Colours come from your `ColorScheme`. To set them separately, pass
`SmartColorTokens`:

```dart
SmartPopupTheme(
  colors: SmartColorTokens.fromScheme(
    ColorScheme.fromSeed(seedColor: Colors.orange),
  ),
);
```

## Styles

| Style | Look |
| --- | --- |
| `adaptive` | Liquid Glass on iOS and macOS, Material 3 elsewhere |
| `material3` | Tonal surface and large corners |
| `material3Expressive` | Stronger colour and larger corners |
| `liquidGlass` | Blurred glass with a bright rim. See [Liquid Glass](liquid_glass.md) |
| `glassmorphism` | Frosted glass, more opaque |
| `minimal` | Plain surface, thin border |
| `premiumDark` | Always dark |
| `floating` | Keeps a distance to the edges |
| `edgeToEdge` | Uses the full width |

## Your own style

The resolver gets the theme and returns a surface:

```dart
final paper = SmartPopupStyle.custom(
  'paper',
  surface: (context, theme) => SmartSurfaceSpec(
    color: const Color(0xFFFFFBEB),
    radius: 4,
    border: BorderSide(color: theme.colors.outline),
  ),
  brightness: Brightness.light,
);

SmartDialog.show(context, title: 'Receipt', style: paper);
```

## Part of the app

`SmartPopupScope` changes the theme below it. Popups that are opened from there
keep it:

```dart
SmartPopupScope(
  style: SmartPopupStyle.premiumDark,
  child: const ProductDetailsWidget(product: product),
);
```

## In your own widgets

```dart
Container(
  padding: EdgeInsets.all(context.smartTheme.spacing.lg),
  color: context.smartTheme.colors.fill,
  child: Text('Notes', style: context.smartTheme.title),
);
```
