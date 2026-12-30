# Performance

- **Glass is the most expensive part.** Every glass surface blurs what is behind
  it. Use one at a time over moving content, lower `blur`, or set
  `SmartGlassTheme(enabled: false)` on slow devices.
- `SmartBackdrop(blur: …)` blurs the whole screen. It is off by default.
- **Load pictures in a sensible size.** `SmartImage` decodes them at the size in
  which they are shown. A smaller file still saves data and time.
- **Use `ListView.builder`** or `SmartPagedListView` for long lists in sheets. A
  `Column` builds every row.
- Listen as deep in the tree as possible. `SmartDataBuilder` and
  `ListenableBuilder` rebuild only what is below them.
- Dispose controllers that you create. The ones inside popups are disposed for
  you.

## Measure

Use profile mode on a real device. Debug builds and simulators say little about
speed.

```bash
cd example
flutter drive --profile -d <device> \
  --driver=test_driver/performance_driver.dart \
  --target=integration_test/performance_test.dart
```

The result is in `example/build/integration_response_data.json`. What has been
measured so far is in the [validation report](validation_report.md).
