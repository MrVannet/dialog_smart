# Testing

```bash
flutter test                    # everything
flutter test --exclude-tags golden
flutter test test/golden --update-goldens
```

| Folder | Checks |
| --- | --- |
| `test/unit` | States, controllers, paging, products, themes, languages, the documented API |
| `test/widget` | Opening, closing, results, dragging, focus, shop components |
| `test/matrix` | Every popup in many sizes, styles, languages, text sizes, and against the accessibility guidelines |
| `test/golden` | Pictures of the styles and some popups |
| `example/test` | The app, and every preview with every switch |
| `example/integration_test` | Buying a product, on a device |

The golden images were made on macOS. Text is drawn slightly differently elsewhere,
so small differences on edges are ignored. The contrast checks of `test/matrix` run
only on macOS for the same reason.

Tools in `example/tool`:

```bash
flutter test tool/check_docs_test.dart       # compiles the code in the guides
flutter test tool/check_snippets_test.dart   # compiles the code in the galleries
flutter test tool/screenshots_test.dart      # renders the screenshots
flutter test tool/component_screenshots_test.dart
flutter test tool/style_screenshots_test.dart
flutter test tool/badge_gif_test.dart        # draws the GIF of the badge dialog
flutter test tool/galleries_test.dart        # writes the gallery guides and README pictures
```

## In your app

Popups are found like any widget. Skeletons and spinners never stop, so
`pumpAndSettle` can time out while something loads. Pump a duration instead:

```dart
void main() {
  testWidgets('asks before deleting', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SmartConfirmDialog), findsOneWidget);
  });
}
```
