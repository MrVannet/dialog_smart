import 'dart:async';

import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

Widget rows(BuildContext context) => ListView.builder(
  itemCount: 60,
  itemExtent: 50,
  itemBuilder: (_, i) => Text('Row $i'),
);

double top(WidgetTester tester) =>
    tester.getTopLeft(find.byType(SmartSheetFrame<void>)).dy;

void main() {
  Future<(Future<void>,)> openSnapping(
    WidgetTester tester, {
    SmartSheetController? controller,
    bool? isDismissible,
  }) async {
    setSize(tester, const Size(400, 1000));
    final context = await pumpHost(tester);
    final result = SmartBottomSheet.show<void>(
      context,
      title: 'Sheet',
      snapPoints: SmartSnapPoints.standard,
      isDismissible: isDismissible,
      options: SmartSheetOptions(controller: controller),
      builder: rows,
    );
    await settle(tester);
    return (result,);
  }

  testWidgets('dragging the content expands, then scrolls', (tester) async {
    await openSnapping(tester);
    expect(top(tester), closeTo(400, 1));
    await tester.drag(find.text('Row 2'), const Offset(0, -300));
    await settle(tester);
    expect(top(tester), closeTo(50, 1));
    expect(find.text('Row 0'), findsOneWidget);
    await tester.drag(find.text('Row 5'), const Offset(0, -400));
    await settle(tester);
    expect(top(tester), closeTo(50, 1));
    expect(find.text('Row 0').hitTestable(), findsNothing);
  });

  testWidgets('dragging down collapses, then dismisses', (tester) async {
    final (result,) = await openSnapping(tester);
    var closed = false;
    unawaited(result.then((_) => closed = true));
    await tester.timedDrag(
      find.text('Row 2'),
      const Offset(0, 220),
      const Duration(seconds: 1),
    );
    await settle(tester);
    expect(top(tester), closeTo(650, 1));
    await tester.fling(find.text('Sheet'), const Offset(0, 200), 2000);
    await settle(tester);
    expect(closed, isTrue);
  });

  testWidgets('cannot be dragged away when not dismissible', (tester) async {
    await openSnapping(tester, isDismissible: false);
    await tester.fling(find.text('Sheet'), const Offset(0, 500), 3000);
    await settle(tester);
    expect(top(tester), closeTo(650, 1));
    await tester.tapAt(const Offset(200, 20));
    await settle(tester);
    expect(find.text('Sheet'), findsOneWidget);
  });

  testWidgets('a controller moves and closes it', (tester) async {
    final controller = SmartSheetController();
    addTearDown(controller.dispose);
    final (result,) = await openSnapping(tester, controller: controller);
    expect(controller.snapIndex, 1);
    unawaited(controller.expand());
    await settle(tester);
    expect(controller.isExpanded, isTrue);
    expect(top(tester), closeTo(50, 1));
    unawaited(controller.collapse());
    await settle(tester);
    expect(top(tester), closeTo(650, 1));
    controller.close();
    await settle(tester);
    await result;
    expect(controller.isAttached, isFalse);
  });

  testWidgets('the handle works with a tap and for screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openSnapping(tester);
    await tester.tap(find.bySemanticsLabel('Drag handle'));
    await settle(tester);
    expect(top(tester), closeTo(50, 1));
    await tester.tap(find.bySemanticsLabel('Drag handle'));
    await settle(tester);
    expect(top(tester), closeTo(650, 1));
    semantics.dispose();
  });

  testWidgets('is as tall as its content and follows it', (tester) async {
    setSize(tester, const Size(400, 1000));
    final context = await pumpHost(tester);
    final height = ValueNotifier<double>(100);
    addTearDown(height.dispose);
    unawaited(
      SmartBottomSheet.show<void>(
        context,
        showHandle: false,
        padding: EdgeInsets.zero,
        builder: (_) => ValueListenableBuilder(
          valueListenable: height,
          builder: (_, value, _) => SizedBox(height: value),
        ),
      ),
    );
    await settle(tester);
    expect(top(tester), closeTo(1000 - 116, 1));
    height.value = 300;
    await settle(tester);
    expect(top(tester), closeTo(1000 - 316, 1));
    await tester.timedDrag(
      find.byType(SmartSheetFrame<void>),
      const Offset(0, 60),
      const Duration(seconds: 1),
    );
    await settle(tester);
    expect(top(tester), closeTo(1000 - 316, 1));
    await tester.timedDrag(
      find.byType(SmartSheetFrame<void>),
      const Offset(0, 200),
      const Duration(seconds: 1),
    );
    await settle(tester);
    expect(find.byType(SmartSheetFrame<void>), findsNothing);
  });

  testWidgets('stays above the keyboard and safe area', (tester) async {
    setSize(tester, const Size(400, 800));
    tester.view.viewPadding = const FakeViewPadding(top: 50, bottom: 30);
    tester.view.padding = const FakeViewPadding(top: 50, bottom: 30);
    final context = await pumpHost(tester);
    unawaited(
      SmartBottomSheet.show<void>(
        context,
        showHandle: false,
        actions: const [SmartPopupAction(label: 'Save')],
        builder: (_) => const TextField(),
      ),
    );
    await settle(tester);
    expect(
      tester.getBottomLeft(find.byType(SmartActionButton)).dy,
      lessThanOrEqualTo(800 - 30),
    );
    expect(
      tester.getBottomLeft(find.byType(SmartSurface).last).dy,
      closeTo(800, 1),
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await settle(tester);
    expect(
      tester.getBottomLeft(find.byType(SmartActionButton)).dy,
      lessThanOrEqualTo(500),
    );
  });

  testWidgets('a running action cannot be dragged away', (tester) async {
    setSize(tester, const Size(400, 800));
    final context = await pumpHost(tester);
    final answer = Completer<bool>();
    unawaited(
      SmartBottomSheet.show<void>(
        context,
        title: 'Saving',
        actions: [
          SmartPopupAction(label: 'Save', onPressed: () => answer.future),
        ],
        builder: (_) => const SizedBox(height: 200),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.fling(find.text('Saving'), const Offset(0, 300), 3000);
    await settle(tester);
    expect(find.text('Saving'), findsOneWidget);
    answer.complete(true);
    await settle(tester);
    expect(find.text('Saving'), findsNothing);
  });

  testWidgets('adapts to the window, also while open', (tester) async {
    setSize(tester, const Size(400, 800));
    final context = await pumpHost(tester);
    unawaited(
      SmartAdaptiveSheet<void>(
        title: 'Adaptive',
        builder: (_) => const SizedBox(height: 100),
      ).open(context),
    );
    await settle(tester);
    Rect rect() => tester.getRect(find.byType(SmartSurface).last);
    expect(rect().bottom, closeTo(800, 1));
    expect(rect().width, 400);
    tester.view.physicalSize = const Size(700, 900);
    await settle(tester);
    expect(rect().center.dy, closeTo(450, 1));
    tester.view.physicalSize = const Size(1280, 800);
    await settle(tester);
    expect(rect().right, closeTo(1280, 1));
    expect(rect().height, closeTo(800, 1));
    expect(find.byTooltip('Close'), findsOneWidget);
  });

  testWidgets('floating sheets keep a margin', (tester) async {
    setSize(tester, const Size(400, 800));
    final context = await pumpHost(tester);
    unawaited(
      SmartBottomSheet.show<void>(
        context,
        isFloating: true,
        builder: (_) => const SizedBox(height: 100),
      ),
    );
    await settle(tester);
    final rect = tester.getRect(find.byType(SmartSurface).last);
    expect(rect.left, 12);
    expect(rect.bottom, 788);
  });

  group('selection', () {
    testWidgets('returns the tapped item', (tester) async {
      final context = await pumpHost(tester);
      final result = SmartBottomSheet.select<SmartPaymentMethod>(
        context,
        items: payments,
        itemLabel: (item) => item.label,
        itemEnabled: (item) => item.isEnabled,
      );
      await settle(tester);
      await tester.tap(find.text('Wallet'));
      await settle(tester);
      expect(find.text('Wallet'), findsOneWidget);
      await tester.tap(find.text('Card'));
      await settle(tester);
      expect((await result)!.id, 'card');
    });

    testWidgets('searches on the device', (tester) async {
      final context = await pumpHost(tester);
      unawaited(
        SmartBottomSheet.select<String>(
          context,
          items: ['Lamp', 'Chair', 'Table'],
          searchable: true,
          itemLabel: (item) => item,
        ),
      );
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'ch');
      await settle(tester);
      expect(find.text('Chair'), findsOneWidget);
      expect(find.text('Lamp'), findsNothing);
      await tester.enterText(find.byType(TextField), 'zzz');
      await settle(tester);
      expect(find.text('No results found'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await settle(tester);
      expect(find.text('Lamp'), findsOneWidget);
    });

    testWidgets('returns several items, within the limit', (tester) async {
      final context = await pumpHost(tester);
      final result = SmartBottomSheet.multiSelect<String>(
        context,
        items: ['A', 'B', 'C'],
        selected: ['A'],
        maxSelected: 2,
        itemLabel: (item) => item,
      );
      await settle(tester);
      await tester.tap(find.text('B'));
      await tester.pump();
      await tester.tap(find.text('C'));
      await tester.pump();
      expect(find.text('2 selected'), findsOneWidget);
      await tester.tap(find.text('A'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await settle(tester);
      expect(await result, ['B']);
    });

    testWidgets('filters return a selection', (tester) async {
      setSize(tester, const Size(400, 900));
      final context = await pumpHost(tester);
      final result = (allSheets()['SmartFilterSheet']! as SmartFilterSheet)
          .open(context);
      await settle(tester);
      await tester.tap(find.text('Kiri'));
      await tester.pump();
      await tester.tap(find.text('Apply (1)'));
      await settle(tester);
      expect((await result)!.contains('brand', 'k'), isTrue);
    });
  });

  testWidgets('paged list loads while scrolling and refreshes', (tester) async {
    setSize(tester, const Size(400, 600));
    var fetches = 0;
    final controller = SmartPaginationController<int>(
      fetchPage: (request) async {
        fetches++;
        final start = request.key as int? ?? 0;
        return SmartPage([
          for (var i = start; i < start + 20; i++) i,
        ], nextKey: start >= 40 ? null : start + 20);
      },
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      testApp(
        SmartPagedListView<int>(
          controller: controller,
          itemBuilder: (_, item, _) =>
              SizedBox(height: 60, child: Text('Item $item')),
        ),
      ),
    );
    await settle(tester);
    expect(fetches, 1);
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await settle(tester);
    }
    expect(controller.items, hasLength(60));
    expect(find.text('Item 59'), findsOneWidget);
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, 600));
      await settle(tester);
    }
    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await settle(tester);
    expect(controller.items, hasLength(20));
  });
}
