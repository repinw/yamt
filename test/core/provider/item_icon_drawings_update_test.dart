import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/item_icon_drawings_update.dart';

import '../../helpers/fake_item_icon_server.dart';
import '../../helpers/memory_app_preferences.dart';

// ItemIconDrawingsUpdate (#967, G9): new drawings are fetched when an answer
// names another state, and once per start for an icon without a drawing.

Future<void> _settle() async {
  for (var i = 0; i < 6; i++) {
    await pumpEventQueue(times: 30);
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

({ProviderContainer container, ItemIconDrawingsUpdate update}) _open(
  FakeItemIconServer server, {
  MemoryAppPreferences? preferences,
}) {
  final container = ProviderContainer(
    overrides: [
      itemIconHttpClientProvider.overrideWithValue(server.client),
      appPreferencesProvider.overrideWithValue(
        preferences ?? MemoryAppPreferences(),
      ),
    ],
  );
  addTearDown(container.dispose);
  return (
    container: container,
    update: container.read(itemIconDrawingsUpdateProvider.notifier),
  );
}

Future<Map<String, String>> _drawings(ProviderContainer container) =>
    container.read(itemIconDrawingsProvider.future);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('an answer names a state of the drawings', () {
    test('the same state as on the device fetches nothing', () async {
      final server = FakeItemIconServer();
      _open(server).update.named(FakeItemIconServer.bundledPictures);
      await _settle();

      expect(server.gets, isEmpty);
    });

    test('another state is fetched once, and then the new drawings are '
        'there', () async {
      final server = FakeItemIconServer(pictures: 'state-b')
        ..drawAll(['milch', 'halloumi']);
      final env = _open(server);
      expect(await _drawings(env.container), isNot(contains('halloumi')));

      env.update.named('state-b');
      await _settle();
      env.update.named('state-b');
      await _settle();

      expect(server.gets, hasLength(1));
      expect(await _drawings(env.container), contains('halloumi'));
    });

    test('two answers at once fetch once', () async {
      final server = FakeItemIconServer(pictures: 'state-b')
        ..drawAll(['halloumi']);
      final env = _open(server)
        ..update.named('state-b')
        ..update.named('state-b');
      await _settle();

      expect(server.gets, hasLength(1));
      expect(env.container, isNotNull);
    });

    test(
      'a failure changes nothing, and the next answer tries again',
      () async {
        final server = FakeItemIconServer(pictures: 'state-b')
          ..drawAll(['halloumi'])
          ..getFault = IconServerFault.errorStatus;
        final env = _open(server);
        final before = await _drawings(env.container);

        env.update.named('state-b');
        await _settle();
        expect(await _drawings(env.container), before);
        expect(server.gets, hasLength(1));

        server.getFault = null;
        env.update.named('state-b');
        await _settle();

        expect(server.gets, hasLength(2));
        expect(await _drawings(env.container), contains('halloumi'));
      },
    );

    test('an unreadable body changes nothing', () async {
      final server = FakeItemIconServer(pictures: 'state-b')
        ..getFault = IconServerFault.unreadableBody;
      final env = _open(server);
      final before = await _drawings(env.container);

      env.update.named('state-b');
      await _settle();

      expect(await _drawings(env.container), before);
    });

    test(
      'a state saved on the device counts as the state of the device',
      () async {
        final server = FakeItemIconServer(pictures: 'state-b')
          ..drawAll(['halloumi']);
        final preferences = MemoryAppPreferences();
        _open(server, preferences: preferences).update.named('state-b');
        await _settle();
        expect(server.gets, hasLength(1));

        final next = FakeItemIconServer(pictures: 'state-b')
          ..drawAll(['halloumi']);
        _open(next, preferences: preferences).update.named('state-b');
        await _settle();

        expect(next.gets, isEmpty, reason: 'this start has "B" already');
      },
    );
  });

  group('an item shows an icon', () {
    test('that a drawing covers fetches nothing', () async {
      final server = FakeItemIconServer();
      _open(server).update.shows({'milch', 'apfel'});
      await _settle();

      expect(server.gets, isEmpty);
    });

    test('that no drawing covers fetches once per start', () async {
      final server = FakeItemIconServer(pictures: 'state-b')
        ..drawAll(['halloumi']);
      final env = _open(server)..update.shows({'halloumi'});
      await _settle();
      env.update
        ..shows({'halloumi'})
        ..shows({'halloumi', 'another-one'});
      await _settle();

      expect(server.gets, hasLength(1));
      expect(await _drawings(env.container), contains('halloumi'));
    });

    test('a failure is silent; the next start tries again', () async {
      final server = FakeItemIconServer(pictures: 'state-b')
        ..drawAll(['halloumi'])
        ..getFault = IconServerFault.unreachable;
      final preferences = MemoryAppPreferences();
      _open(server, preferences: preferences).update.shows({'halloumi'});
      await _settle();
      expect(server.gets, hasLength(1));

      server.getFault = null;
      final env = _open(server, preferences: preferences)
        ..update.shows({'halloumi'});
      await _settle();

      expect(server.gets, hasLength(2));
      expect(await _drawings(env.container), contains('halloumi'));
    });
  });
}
