# Validation report

Version 0.0.1, checked on 30 December 2026 with Flutter 3.47.5, Dart 3.13.4 and
Xcode 27.2 on an Apple silicon Mac (M4).

| Check | Result |
| --- | --- |
| `dart format .` | No changes needed |
| `flutter analyze`, package and example | No issues |
| `flutter test`, package | 1071 passed: 138 unit and widget, 896 matrix, 37 golden |
| `flutter test`, example | 221 passed |
| Line coverage of the package | 94.2% (4741 of 5035 lines), golden tests included |
| Dart code in the README and guides | 48 blocks compile |
| Code shown in the galleries | 124 variants compile |
| BLoC, Firestore and Supabase examples | Compile against the current packages. Not run: no backend |
| `flutter pub publish --dry-run` | 0 warnings |

The matrix tests open every dialog and sheet in many window sizes, styles,
languages and text sizes, and check contrast, labels and target sizes. The contrast
of the drawn text is only measured on macOS.

## Platforms

"Journeys" are the three integration tests: buying a product with a mock payment,
dragging a sheet away, and changing style, brightness and language.

| Platform | Build | Run |
| --- | --- | --- |
| Android | Debug APK | 3 of 3 journeys passed on a Pixel 9a emulator. The app starts on a Galaxy S23 Ultra (Android 17), where only the home screen was checked |
| iOS | Simulator, debug | 3 of 3 journeys passed on an iPad mini simulator (iOS 27.0). Not run on an iPhone: the iPhone 17 simulator did not get past its start screen |
| Web | Release | The home screen loads in headless Chrome. Journeys not run |
| macOS | Debug and profile | 3 of 3 journeys passed |
| Windows, Linux | Release, on GitHub Actions | Not run |

## Performance

Measured in profile mode on macOS (M4, 60 Hz display), while a product sheet and a
dialog open and close six times over the product catalogue. Times in milliseconds.

| | Material 3 | Liquid Glass |
| --- | --- | --- |
| Frames | 849 | 851 |
| Build, median / 99th percentile / worst | 0.26 / 3.47 / 7.53 | 0.28 / 3.51 / 6.57 |
| Raster, median / 99th percentile / worst | 1.57 / 2.52 / 3.03 | 2.06 / 3.41 / 3.69 |
| Frames over 16.7 ms (60 Hz) | 0 | 0 |
| Frames over 8.3 ms (120 Hz) | 0 | 0 |

The iOS style, which was added later and is now the default, has not been measured. It
draws its glass the same way as Liquid Glass.

An earlier run, while other programs kept the processor busy, had 1 of 850 frames
over 16.7 ms with Material 3 and 2 of 842 with Liquid Glass.

These numbers come from a fast computer. They say nothing about phones, where glass
costs more.

## Not checked

- Physical devices, apart from starting the app on one phone, and performance on
  phones.
- The app on Windows and Linux, where it was only built.
- The iOS style on an iPhone or iPad, and side by side with Apple's own controls.
- Memory use. Tests only check that controllers, streams and subscriptions are
  released.
- Manual use with VoiceOver, TalkBack or other assistive technology. The automated
  checks do not prove conformance with WCAG 2.2 AA.
- Glass above the default intensity of 0.5: over dark pages, secondary text can
  fall below a contrast of 4.5:1.
- Review of the Khmer texts by a native speaker.
- Flutter versions other than 3.47.5.
