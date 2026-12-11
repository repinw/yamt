import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/household/application/household_scoped_list_feed.dart';

final _source = StreamController<List<int>>.broadcast();

class _Controller extends AsyncNotifier<List<int>> {
  late final feed = HouseholdScopedListFeed<int>(
    ref: () => ref,
    watch: () => _source.stream,
    setState: (next) => state = next,
  );

  @override
  Future<List<int>> build() {
    ref.onDispose(() => unawaited(feed.close()));
    return feed.start();
  }
}

final _provider = AsyncNotifierProvider<_Controller, List<int>>(
  _Controller.new,
);

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer()..listen(_provider, (_, _) {});
  });

  tearDown(() => container.dispose());

  Future<void> emit(List<int> items) async {
    _source.add(items);
    await pumpEventQueue();
  }

  test('the first list builds the state and later lists follow', () async {
    await emit(<int>[1]);
    expect(await container.read(_provider.future), <int>[1]);

    await emit(<int>[1, 2]);

    expect(container.read(_provider).value, <int>[1, 2]);
    expect(container.read(_provider.notifier).feed.items, <int>[1, 2]);
  });

  test('an error after the first list shows as the state', () async {
    await emit(<int>[1]);
    await container.read(_provider.future);

    _source.addError(StateError('watch failed'));
    await pumpEventQueue();

    expect(container.read(_provider).error, isA<StateError>());
  });

  test('a refresh starts a new generation with a new first list', () async {
    await emit(<int>[1]);
    await container.read(_provider.future);
    final feed = container.read(_provider.notifier).feed;
    final before = feed.generation;

    final refreshed = feed.refresh();
    await pumpEventQueue();
    await emit(<int>[3]);
    await refreshed;

    expect(feed.generation, before + 1);
    expect(container.read(_provider).value, <int>[3]);
  });

  test('publish shows a list the controller wrote', () async {
    await emit(<int>[1]);
    await container.read(_provider.future);

    container.read(_provider.notifier).feed.publish(<int>[1, 4]);

    expect(container.read(_provider).value, <int>[1, 4]);
  });

  group('restarts while a first list is pending', () {
    late ProviderContainer scoped;
    late List<StreamController<List<int>>> watches;

    // Each watch is a stream of its own, and cancelling one never finishes,
    // as a slow stream may do.
    HouseholdScopedListFeed<int> feedOf() =>
        scoped.read(_switchingProvider.notifier).feed;

    setUp(() {
      watches = [];
      scoped = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          _watchesProvider.overrideWithValue(() {
            final watch = StreamController<List<int>>(
              onCancel: () => Completer<void>().future,
            );
            watches.add(watch);
            return watch.stream;
          }),
        ],
      )..listen(_switchingProvider, (_, _) {});
      addTearDown(scoped.dispose);
    });

    FirebaseException denied() =>
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');

    test('a start replaced before its first list completes with the newer '
        'list', () async {
      final first = scoped.read(_switchingProvider.future);
      final second = feedOf().start();
      await pumpEventQueue();

      watches[1].add(<int>[7]);

      expect(await first, <int>[7]);
      expect(await second, <int>[7]);
    });

    test('a denied read before the first list fails the start and starts '
        'no new watch', () async {
      final first = scoped.read(_switchingProvider.future);
      watches[0].addError(denied());

      await expectLater(first, throwsA(isA<FirebaseException>()));
      await pumpEventQueue();

      expect(watches, hasLength(1));
    });

    test('a denied read after the first list is an error state and starts '
        'no new watch', () async {
      final first = scoped.read(_switchingProvider.future);
      watches[0].add(<int>[1]);
      expect(await first, <int>[1]);

      watches[0].addError(denied());
      await pumpEventQueue();

      expect(
        scoped.read(_switchingProvider).error,
        isA<FirebaseException>().having(
          (error) => error.code,
          'code',
          'permission-denied',
        ),
      );
      expect(watches, hasLength(1));
    });

    test('lists and errors of the old watch are ignored', () async {
      final first = scoped.read(_switchingProvider.future);
      watches[0].add(<int>[1]);
      expect(await first, <int>[1]);

      final restarted = feedOf().start();
      await pumpEventQueue();
      watches[0]
        ..add(<int>[9])
        ..addError(StateError('old watch failed'));
      watches[1].add(<int>[2]);

      expect(await restarted, <int>[2]);
      await pumpEventQueue();
      expect(feedOf().items, <int>[2]);
      expect(scoped.read(_switchingProvider).hasError, isFalse);
    });
  });
}

final _watchesProvider = Provider<Stream<List<int>> Function()>(
  (ref) => throw UnimplementedError(),
);

class _Switching extends AsyncNotifier<List<int>> {
  late final feed = HouseholdScopedListFeed<int>(
    ref: () => ref,
    watch: () => ref.read(_watchesProvider)(),
    setState: (next) => state = next,
  );

  @override
  Future<List<int>> build() {
    ref.onDispose(() => unawaited(feed.close()));
    return feed.start();
  }
}

final _switchingProvider = AsyncNotifierProvider<_Switching, List<int>>(
  _Switching.new,
);
