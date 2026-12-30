// Writes ../docs/dialogs.md and ../docs/bottom_sheets.md.
// Run: flutter test tool/galleries_test.dart
import 'dart:io';

import 'package:example/data/demo.dart';
import 'package:example/data/dialog_demos.dart';
import 'package:example/data/sheet_demos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void write(String file, String folder, String intro, List<Demo> demos) {
    final text = StringBuffer(intro);
    for (final group in {for (final demo in demos) demo.group}) {
      text.write('\n## $group\n');
      for (final demo in demos.where((demo) => demo.group == group)) {
        final code = demo.source(DemoFlags(demo.flags));
        text.write('''

### ${demo.name}

${demo.about}

<img src="../screenshots/$folder/${demo.name}.png" width="260" alt="${demo.name}">

```dart
$code
```
''');
      }
    }
    File('../docs/$file').writeAsStringSync('$text');
  }

  test('write the galleries', () {
    write('dialogs.md', 'dialogs', '''
# Dialogs

Every dialog of the package, rendered from the real widgets. The code uses data
such as `product` and `save`, which is in `example/lib/data`. Payments in the
pictures are mocked.

`SmartDialog` has functions for the common ones: `show`, `confirm`, `success`,
`error`, `warning`, `info`, `input`, `loading`, `whileLoading`, `progress`,
`custom`, `fullscreen`, `showData`, `async`, `stream`, `listenable` and
`paymentResult`.

On large windows, `SmartDialogOptions(layout: SmartDialogLayout.sidePanel)` shows
a dialog at the side.
''', dialogDemos);
    write('bottom_sheets.md', 'sheets', '''
# Bottom sheets

Every bottom sheet of the package, rendered from the real widgets. The code uses
data such as `product` and `save`, which is in `example/lib/data`.

`SmartBottomSheet` has functions for the common ones: `show`, `showData`, `async`,
`stream`, `listenable`, `select` and `multiSelect`.

## Options

| Option | Effect |
| --- | --- |
| `snapPoints` | Heights at which the sheet rests, as shares of the window |
| `isDraggable`, `isDismissible` | Whether it can be dragged and closed |
| `isFloating` | Keeps a distance to the edges |
| `showHandle` | Shows the drag handle |
| `minHeight`, `maxHeight`, `maxWidth` | Limits in logical pixels |
| `layout` | Bottom, centred, side panel, or adaptive to the window |
| `controller` | Moves the sheet between its snap points from code |
| `id` | Prevents the sheet from opening twice |

Set them in `SmartSheetOptions`.
''', sheetDemos);
  });
}
