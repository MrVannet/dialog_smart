// Compiles every piece of source code that the galleries show.
// Run: flutter test tool/check_snippets_test.dart
import 'dart:io';

import 'package:example/data/component_demos.dart';
import 'package:example/data/demo.dart';
import 'package:example/data/dialog_demos.dart';
import 'package:example/data/sheet_demos.dart';
import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the shown source code compiles', (tester) async {
    final functions = <String>[];
    for (final demo in [...dialogDemos, ...sheetDemos, ...componentDemos]) {
      for (final on in {true, demo.flags.isEmpty}) {
        final code = demo.source(
          DemoFlags({for (final name in demo.flags.keys) name: on}),
          style: SmartPopupStyle.minimal,
          animation: SmartAnimation.fade,
          animationName: 'fade',
        );
        final name = 'f${functions.length}';
        functions.add(
          code.startsWith('final result')
              ? 'Future<void> $name(BuildContext context) async {\n'
                    '$code\n}'
              : 'Widget $name(BuildContext context) => $code;',
        );
      }
    }
    final file = File('lib/data/snippets_check.dart')
      ..writeAsStringSync('''
import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'catalog.dart';
import 'component_demos.dart';
import 'samples.dart';
${functions.join('\n')}
''');
    try {
      final result = Process.runSync('dart', [
        'analyze',
        '--no-fatal-warnings',
        file.path,
      ]);
      final errors = '${result.stdout}'
          .split('\n')
          .where((line) => line.contains('error -'))
          .toList();
      expect(errors, isEmpty);
      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      printOnFailure('${functions.length} snippets');
    } finally {
      file.deleteSync();
    }
    // ignore: avoid_print
    print('${functions.length} snippets compile');
  });
}
