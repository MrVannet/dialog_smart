import 'dart:async';

import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SmartDataController.future', () {
    test('goes from initial to loading to success', () async {
      final controller = SmartDataController<int>(fetch: () async => 1);
      final states = <SmartDataState<int>>[];
      controller.addListener(() => states.add(controller.value));
      expect(controller.value, isA<SmartDataInitial<int>>());
      await controller.load();
      expect(states, [
        isA<SmartDataLoading<int>>(),
        isA<SmartDataSuccess<int>>(),
      ]);
      expect(controller.data, 1);
      controller.dispose();
    });

    test('keeps the data while refreshing and after a failure', () async {
      var fails = false;
      final controller = SmartDataController<int>(
        fetch: () async => fails ? throw StateError('offline') : 1,
      );
      await controller.load();
      fails = true;
      final loading = controller.refresh();
      expect(controller.value, isA<SmartDataRefreshing<int>>());
      await loading;
      expect(controller.value, isA<SmartDataFailure<int>>());
      expect(controller.data, 1);
      fails = false;
      await controller.retry();
      expect(controller.value, isA<SmartDataSuccess<int>>());
      controller.dispose();
    });

    test('reports empty data', () async {
      final controller = SmartDataController<List<int>>(fetch: () async => []);
      await controller.load();
      expect(controller.value, isA<SmartDataEmpty<List<int>>>());
      controller.dispose();
    });

    test('ignores the answer of an outdated request', () async {
      final answers = [Completer<String>(), Completer<String>()];
      var call = 0;
      final controller = SmartDataController<String>(
        fetch: () => answers[call++].future,
      );
      final first = controller.load();
      final second = controller.load();
      answers[1].complete('new');
      await second;
      answers[0].complete('old');
      await first;
      expect(controller.data, 'new');
      controller.dispose();
    });

    test('does nothing after dispose', () async {
      final answer = Completer<int>();
      final controller = SmartDataController<int>(fetch: () => answer.future);
      final load = controller.load();
      controller.dispose();
      answer.complete(1);
      await load;
      expect(controller.data, isNull);
    });

    test('setData wins over a running request', () async {
      final answer = Completer<int>();
      final controller = SmartDataController<int>(fetch: () => answer.future);
      final load = controller.load();
      controller.setData(5);
      answer.complete(1);
      await load;
      expect(controller.data, 5);
      controller.dispose();
    });
  });

  group('submit', () {
    test('sends once, however often it is called', () async {
      final answer = Completer<int>();
      var calls = 0;
      final controller = SmartDataController<int>(
        fetch: () async => 0,
        initialData: 1,
      );
      Future<int> send(int? current) {
        calls++;
        return answer.future;
      }

      final first = controller.submit(send);
      expect(controller.value, isA<SmartDataSubmitting<int>>());
      expect(await controller.submit(send), isFalse);
      answer.complete(2);
      expect(await first, isTrue);
      expect(calls, 1);
      expect(controller.value, isA<SmartDataSubmitSuccess<int>>());
      expect(controller.data, 2);
      controller.dispose();
    });

    test('keeps the data when it fails', () async {
      final controller = SmartDataController<int>(
        fetch: () async => 0,
        initialData: 1,
      );
      expect(await controller.submit((_) async => throw 'no'), isFalse);
      expect(controller.value, isA<SmartDataSubmitFailure<int>>());
      expect(controller.data, 1);
      expect(await controller.submit((_) async => 3), isTrue);
      controller.dispose();
    });
  });

  group('SmartDataController.stream', () {
    test('follows the stream and cancels on dispose', () async {
      final source = StreamController<int>();
      final controller = SmartDataController<int>.stream(() => source.stream);
      await controller.load();
      source.add(1);
      await pumpEventQueue();
      expect(controller.data, 1);
      source.addError('broken');
      await pumpEventQueue();
      expect(controller.value, isA<SmartDataFailure<int>>());
      source.add(2);
      await pumpEventQueue();
      expect(controller.value, isA<SmartDataSuccess<int>>());
      expect(source.hasListener, isTrue);
      controller.dispose();
      expect(source.hasListener, isFalse);
      await source.close();
    });

    test('still follows the stream after setData', () async {
      final source = StreamController<int>();
      final controller = SmartDataController<int>.stream(() => source.stream);
      await controller.load();
      controller.setData(10);
      source.add(11);
      await pumpEventQueue();
      expect(controller.data, 11);
      controller.dispose();
      await source.close();
    });

    test('retry listens to a new stream', () async {
      final sources = <StreamController<int>>[];
      final controller = SmartDataController<int>.stream(() {
        sources.add(StreamController<int>());
        return sources.last.stream;
      });
      await controller.load();
      await controller.retry();
      expect(sources, hasLength(2));
      expect(sources.first.hasListener, isFalse);
      expect(sources.last.hasListener, isTrue);
      controller.dispose();
    });
  });

  test('follows a ValueNotifier and stops listening', () async {
    final source = _CountingNotifier(1);
    final controller = SmartDataController<int>.listenable(
      source,
      () => source.value,
    );
    await controller.load();
    source.value = 2;
    expect(controller.data, 2);
    expect(source.hasAny, isTrue);
    controller.dispose();
    expect(source.hasAny, isFalse);
  });

  group('SmartPaginationController', () {
    SmartPaginationController<int> pages({
      Future<void> Function(SmartPageRequest)? before,
    }) => SmartPaginationController<int>(
      searchDebounce: Duration.zero,
      fetchPage: (request) async {
        await before?.call(request);
        final start = request.key as int? ?? 0;
        if (request.query == 'none') return const SmartPage([]);
        return SmartPage([
          start,
          start + 1,
        ], nextKey: start >= 4 ? null : start + 2);
      },
    );

    test('loads page after page until the end', () async {
      final controller = pages();
      await controller.refresh();
      expect(controller.items, [0, 1]);
      await controller.loadMore();
      await controller.loadMore();
      expect(controller.items, [0, 1, 2, 3, 4, 5]);
      expect(controller.hasMore, isFalse);
      await controller.loadMore();
      expect(controller.items, hasLength(6));
      controller.dispose();
    });

    test('does not load the same page twice', () async {
      final controller = pages();
      await controller.refresh();
      await Future.wait([controller.loadMore(), controller.loadMore()]);
      expect(controller.items, [0, 1, 2, 3]);
      controller.dispose();
    });

    test('keeps the items when a page fails, and can try again', () async {
      var fails = true;
      final controller = pages(
        before: (request) async {
          if (request.key != null && fails) throw 'offline';
        },
      );
      await controller.refresh();
      await controller.loadMore();
      expect(controller.items, [0, 1]);
      expect(controller.loadMoreError, 'offline');
      fails = false;
      await controller.loadMore();
      expect(controller.items, [0, 1, 2, 3]);
      expect(controller.loadMoreError, isNull);
      controller.dispose();
    });

    test('a refresh drops the page that is still loading', () async {
      final slow = Completer<void>();
      final controller = pages(
        before: (request) => request.key == null ? Future.value() : slow.future,
      );
      await controller.refresh();
      final more = controller.loadMore();
      await controller.refresh();
      slow.complete();
      await more;
      expect(controller.items, [0, 1]);
      controller.dispose();
    });

    test('searches and filters', () async {
      SmartPageRequest? last;
      final controller = pages(before: (request) async => last = request);
      controller.search('none');
      await pumpEventQueue();
      expect(controller.value, isA<SmartDataEmpty<List<int>>>());
      await controller.filter('red');
      expect(last!.filter, 'red');
      expect(last!.query, 'none');
      controller.dispose();
    });
  });

  group('SmartSearchController', () {
    test('filters on the device', () {
      final controller = SmartSearchController<String>.local(
        items: ['Lamp', 'Chair'],
        matches: (item, query) => item.toLowerCase().contains(query),
      )..query = ' LA ';
      expect(controller.value.dataOrNull, ['Lamp']);
      controller.query = 'x';
      expect(controller.value, isA<SmartDataEmpty<List<String>>>());
      controller.dispose();
    });

    testWidgets('waits for the typing to pause', (tester) async {
      final queries = <String>[];
      final controller = SmartSearchController<String>.remote((query) async {
        queries.add(query);
        return [query];
      });
      await tester.pump();
      controller.query = 'a';
      await tester.pump(const Duration(milliseconds: 100));
      controller.query = 'ab';
      await tester.pump(const Duration(milliseconds: 299));
      expect(queries, ['']);
      await tester.pump(const Duration(milliseconds: 1));
      expect(queries, ['', 'ab']);
      controller.dispose();
    });

    testWidgets('ignores an answer to an older query', (tester) async {
      final answers = <String, Completer<List<String>>>{};
      final controller = SmartSearchController<String>.remote(
        (query) => (answers[query] = Completer()).future,
        debounce: Duration.zero,
      );
      controller
        ..query = 'a'
        ..query = 'ab';
      answers['ab']!.complete(['new']);
      await tester.pump();
      answers['a']!.complete(['old']);
      await tester.pump();
      expect(controller.value.dataOrNull, ['new']);
      controller.dispose();
    });
  });
}

class _CountingNotifier extends ValueNotifier<int> {
  _CountingNotifier(super.value);

  bool get hasAny => hasListeners;
}
