# Getting started

## Install

```bash
flutter pub add dialog_smart
```

Needs Flutter 3.47 or later.

## Set up

The package works without any setup: popups look like iOS on every platform, in
light and dark mode. Two additions are worth making.

**A theme** sets the style of all popups:

```dart
ThemeData(
  colorSchemeSeed: Colors.indigo,
  extensions: const [SmartPopupTheme(style: SmartPopupStyle.material3)],
);
```

**A delegate** keeps the texts in step with the language of the app. See
[Localization](localization.md).

## Two ways to open a popup

**Functions** for common cases:

```dart
await SmartDialog.success(
  context,
  title: 'Successfully added',
  message: 'Your product has been added to the cart.',
  confirmText: 'Continue shopping',
);
```

**Widgets** for everything else. Each has `open`, which returns the result, and
`present`, which returns a controller:

```dart
final rating = await const SmartRatingDialog(
  title: 'How was the delivery?',
).open(context);

final loading = const SmartLoadingDialog(message: 'Saving').present(context);
await repository.save();
loading.close();
```

To embed a popup in a page, use it like any widget. `SmartPopupHost` receives
its result:

```dart
SmartPopupHost(
  onClose: (result) => debugPrint('$result'),
  child: const SmartConfirmDialog(title: 'Ready?'),
);
```

## Results

`open` returns null when the popup is dismissed. `SmartDialog.confirm` returns
false instead.

Close a popup from its content with a result:

```dart
SmartDialog.show<int>(
  context,
  title: 'Pick a number',
  content: Builder(
    builder: (context) => TextButton(
      onPressed: () => SmartPopup.close(context, 7),
      child: const Text('Seven'),
    ),
  ),
);
```

## Buttons

A `SmartPopupAction` closes the popup with its `value`. With `onPressed`, it
first waits. The button shows a spinner, further taps are ignored, and the popup
stays open when the callback returns false or throws:

```dart
SmartDialog.show<String>(
  context,
  title: 'Send the report?',
  actions: [
    const SmartPopupAction(
      label: 'Cancel',
      kind: SmartActionKind.outlined,
    ),
    SmartPopupAction(
      label: 'Send',
      value: 'sent',
      onPressed: () async {
        await repository.save();
        return true;
      },
    ),
  ],
);
```

## Options

`SmartDialogOptions` and `SmartSheetOptions` change one popup. An `id` prevents
the same popup from opening twice:

```dart
const SmartInfoDialog(message: 'You are offline').open(
  context,
  const SmartDialogOptions(
    id: 'offline',
    style: SmartPopupStyle.premiumDark,
    barrierDismissible: false,
  ),
);
```
