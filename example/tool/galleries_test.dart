// Writes ../docs/dialogs.md, ../docs/bottom_sheets.md and the pictures in
// ../README.md.
// Run: flutter test tool/galleries_test.dart
import 'dart:io';

import 'package:dialog_smart/dialog_smart.dart';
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
`error`, `warning`, `info`, `badge`, `header`, `floating`, `input`, `loading`,
`whileLoading`, `progress`, `showData`, `async`, `stream`, `listenable` and `paymentResult`.

For your own content, use `SmartDialog.show(context, content: ...)`.

`SmartDialogOptions(layout: ...)` shows any dialog at the side, for large windows, or
over the whole screen.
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

  test('write the pictures of the README', () {
    const columns = 4;
    // A table with a picture and a caption per cell.
    String table(List<(String image, String alt, String caption)> cells) {
      final text = StringBuffer()
        ..writeln('|${' |' * columns}')
        ..writeln('|${' :---: |' * columns}');
      for (var i = 0; i < cells.length; i += columns) {
        final row = cells.skip(i).take(columns);
        final rest = ' |' * (columns - row.length);
        text
          ..writeln(
            '|${[for (final (image, alt, _) in row) ' <img src="screenshots/$image.png" width="190" alt="$alt"> |'].join()}$rest',
          )
          ..writeln(
            '|${[for (final (_, _, caption) in row) ' $caption |'].join()}$rest',
          );
      }
      return '$text';
    }

    String components(String file, String folder, List<Demo> demos) => [
      for (final group in {for (final demo in demos) demo.group})
        '#### $group\n\n${table([for (final demo in demos)
          if (demo.group == group) ('$folder/${demo.name}', demo.name, '<sub>[`${demo.name}`](docs/$file#${demo.name.toLowerCase()})</sub>')])}',
    ].join('\n');

    const styles = {
      SmartPopupStyle.ios: 'iOS',
      SmartPopupStyle.liquidGlass: 'Liquid Glass',
      SmartPopupStyle.glassmorphism: 'Glassmorphism',
      SmartPopupStyle.premiumDark: 'Premium dark',
      SmartPopupStyle.floating: 'Floating',
      SmartPopupStyle.material3: 'Material 3',
      SmartPopupStyle.material3Expressive: 'Material 3 Expressive',
      SmartPopupStyle.minimal: 'Minimal',
      SmartPopupStyle.edgeToEdge: 'Edge-to-edge',
    };
    final sections = {
      'styles': table([
        for (final MapEntry(key: style, value: name) in styles.entries)
          for (final kind in ['dialog', 'sheet'])
            ('styles/${style.name}_$kind', '$name $kind', '$name $kind'),
      ]),
      'dialogs': components('dialogs.md', 'dialogs', dialogDemos),
      'sheets': components('bottom_sheets.md', 'sheets', sheetDemos),
    };

    final readme = File('../README.md');
    var text = readme.readAsStringSync();
    for (final MapEntry(key: name, value: content) in sections.entries) {
      final start =
          '<!-- $name: written by example/tool/galleries_test.dart -->';
      final end = '<!-- end of $name -->';
      expect(text, allOf(contains(start), contains(end)));
      text = text.replaceRange(
        text.indexOf(start) + start.length,
        text.indexOf(end),
        '\n\n$content\n',
      );
    }
    readme.writeAsStringSync(text);
  });
}
