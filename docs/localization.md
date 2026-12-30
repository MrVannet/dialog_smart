# Localization

English and Khmer are built in.

```dart
MaterialApp(
  localizationsDelegates: const [
    SmartDialogLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: const [Locale('en'), Locale('km')],
  home: const HomePage(),
);
```

`GlobalMaterialLocalizations` comes from `flutter_localizations`, which is part of
the Flutter SDK. Other languages show the English texts until you add them.

## Add a language or change a text

Extend `SmartDialogLocalizations`, or `SmartDialogLocalizationsKm`, and override
what you need:

```dart
class ShopTexts extends SmartDialogLocalizations {
  const ShopTexts();

  @override
  String get addToCart => 'Put in basket';
}

const delegate = SmartDialogLocalizationsDelegate(
  translations: {'en': ShopTexts()},
);
```

Texts of a single popup, such as `title` and `confirmText`, can be passed directly.

## Numbers, prices and dates

They follow the locale of the app. A price needs a `currencyCode`; without one,
only the number is shown.

```dart
Text(context.smartFormat.price(59, 'KHR'));
```

## Khmer font

Some platforms have no good Khmer font. Bundle one, such as Noto Sans Khmer, and
add it as a fallback:

```dart
ThemeData(fontFamilyFallback: const ['NotoSansKhmer']);
```

## Right to left

Layouts, the side panel and `slideEnd` are mirrored in right-to-left languages.

The Khmer texts have not been reviewed by a native speaker yet. Corrections are
welcome.
