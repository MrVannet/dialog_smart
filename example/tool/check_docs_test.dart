// Compiles the Dart code in the README and in the guides.
// Run: flutter test tool/check_docs_test.dart
//
// Blocks after an HTML comment "compiled with" or "not compiled" need another
// package and are skipped.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the code in the guides compiles', () {
    final prelude = File('tool/docs_prelude.txt').readAsStringSync();
    final imports = prelude.split('\n').where((l) => l.startsWith('import'));
    final folder = Directory('test/docs_check')..createSync();
    var count = 0;
    final skipped = <String>[];
    try {
      File('${folder.path}/prelude.dart').writeAsStringSync(prelude);
      final guides = [
        File('../README.md'),
        for (final file in Directory('../docs').listSync())
          if (file.path.endsWith('.md') &&
              !file.path.endsWith('/dialogs.md') &&
              !file.path.endsWith('/bottom_sheets.md'))
            File(file.path),
      ];
      for (final guide in guides) {
        final name = guide.uri.pathSegments.last;
        final blocks = RegExp(
          r'(<!--[^>]*-->\n)?```dart\n(.*?)```',
          dotAll: true,
        ).allMatches(guide.readAsStringSync());
        for (final block in blocks) {
          if (block[1] != null) {
            skipped.add('$name: ${block[1]!.trim()}');
            continue;
          }
          final code = block[2]!;
          // A name of the prelude that a block declares itself is hidden.
          final declared = [
            for (final match in RegExp(
              r'^(?:SmartProductData|class|final|const) (\w+)\b.*(?:=|\{)',
              multiLine: true,
            ).allMatches(code))
              match[1]!,
          ];
          final isTopLevel = RegExp(
            r'^(import|class|void main|SmartProductData \w+\()',
            multiLine: true,
          ).hasMatch(code);
          final hide = declared.isEmpty || !isTopLevel
              ? ''
              : ' hide ${declared.join(', ')}';
          File('${folder.path}/block_${count++}.dart').writeAsStringSync('''
// $name
${imports.join('\n')}
import 'prelude.dart'$hide;
${isTopLevel ? code.replaceAll(RegExp('^import.*\n', multiLine: true), '') : 'Future<void> block(BuildContext context) async {\n$code\n}'}
''');
        }
      }
      final result = Process.runSync('dart', ['analyze', folder.path]);
      final errors = [
        for (final line in '${result.stdout}'.split('\n'))
          if (line.contains('error -')) '$line\n${_origin(folder, line)}',
      ];
      expect(errors, isEmpty);
      expect('${result.stdout}', contains('Analyzing'));
    } finally {
      folder.deleteSync(recursive: true);
    }
    // ignore: avoid_print
    print('$count blocks compile. Skipped:\n${skipped.join('\n')}');
  });
}

String _origin(Directory folder, String line) {
  final name = RegExp(r'block_\d+\.dart').stringMatch(line);
  return name == null
      ? ''
      : File('${folder.path}/$name').readAsLinesSync().first;
}
