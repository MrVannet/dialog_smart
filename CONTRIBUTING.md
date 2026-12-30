# Contributing

## Set up

```bash
flutter pub get
cd example && flutter pub get
```

Use Flutter 3.47.5. Golden images differ slightly between Flutter versions.

## Before you propose a change

```bash
dart format .
flutter analyze
flutter test
cd example
flutter analyze
flutter test
flutter test tool/check_docs_test.dart tool/check_snippets_test.dart
```

- Add a test for new behaviour, and one that fails without the fix for a bug.
- Document every public member.
- Take colours, distances, corners and motion from `SmartPopupTheme.of(context)`,
  not from constants.
- Add the English and the Khmer text for any new string.
- New popups go into `allDialogs()` or `allSheets()` in `test/helpers.dart`. The
  matrix tests then check them in every size, style and language.
- If a visual change is intended, run
  `flutter test test/golden --update-goldens` on macOS and look at each changed
  image.

## Decisions to keep

- A payment success needs a `SmartPaymentConfirmed`. Do not add a shortcut.
- The package never calculates totals, discounts or taxes. Apps pass the lines.
- No currency symbol is hardcoded.
- Do not describe the glass style as Apple's native material.
- Runtime dependencies stay at `intl`.
