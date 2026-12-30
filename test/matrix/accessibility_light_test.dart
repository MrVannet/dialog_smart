import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';
import 'matrix.dart';

/// Tap target sizes, labels and text contrast of every popup.
void main() {
  for (final name in popupNames) {
    testWidgets(name, (tester) async {
      // Tall enough that no text is cut off, which would confuse the contrast
      // check.
      setSize(tester, const Size(420, 1600));
      final semantics = tester.ensureSemantics();
      final context = await pumpHost(tester, brightness: Brightness.light);
      await openByName(tester, context, name);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // The check compares the two most common colours, which fails on the
      // gradient of glass. See the glass contrast test instead.
      if (!name.contains('Glass')) {
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      await tester.pumpWidget(const SizedBox());
      semantics.dispose();
    });
  }
}
