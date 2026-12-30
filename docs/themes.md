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

The `ios` style has the colours of iOS. The other styles take them from your
`ColorScheme`. To set them yourself, pass `SmartColorTokens`:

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
| `ios` | The default. The look of iOS on every platform: glass, system colours, capsule buttons and iOS controls |
| `adaptive` | Liquid Glass on iOS and macOS, Material 3 elsewhere |
| `material3` | Tonal surface and large corners |
| `material3Expressive` | Stronger colour and larger corners |
| `liquidGlass` | Blurred glass with a bright rim. See [Liquid Glass](liquid_glass.md) |
| `glassmorphism` | Frosted glass, more opaque |
| `minimal` | Plain surface, thin border |
| `premiumDark` | Always dark |
| `floating` | Keeps a distance to the edges |
| `edgeToEdge` | Uses the full width |

## iOS

The `ios` style also changes what is inside a popup: buttons, fields, chips,
sliders, spinners and marks look like those of iOS, and nothing ripples. It is drawn
by Flutter, so it is close to iOS but not Apple's own controls. The font stays that
of your app: San Francisco may only be used on Apple systems, where Flutter picks it
by itself.

Use your brand colour instead of the blue:

```dart
SmartPopupTheme(
  colors: SmartColorTokens.ios(Brightness.light, tint: Colors.deepPurple),
);
```

In an app with a dark theme, give each `ThemeData` the tokens of its brightness.

A custom style gets the same controls with `usesIosControls: true`.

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
