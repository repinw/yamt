import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/preferences/app_preferences.dart';

import '../../helpers/fake_item_icon_server.dart';
import '../../helpers/memory_app_preferences.dart';

ItemIconRepository _repository(
  http.Client client, {
  MemoryAppPreferences? preferences,
}) => ItemIconRepository(
  client: client,
  preferences: preferences ?? MemoryAppPreferences(),
  assets: rootBundle,
);

http.Client _answering(String body, {int status = 200}) =>
    MockClient((_) async => http.Response(body, status));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('loadIcons', () {
    test('sends only the names, as a POST to the one address', () async {
      final server = FakeItemIconServer(answers: {'Milch': 'milch'});

      final answer = await _repository(server.client).loadIcons(['Milch']);

      expect(server.requests, hasLength(1));
      final request = server.requests.single;
      expect(request.method, 'POST');
      expect(request.url, FakeItemIconServer.address);
      expect(jsonDecode(request.body), {
        'names': ['Milch'],
      });
      expect(answer.icons, {'Milch': 'milch'});
      expect(answer.generation, 1);
      expect(answer.pictures, FakeItemIconServer.bundledPictures);
    });

    test('keeps "nothing fits" as null and leaves "later" out', () async {
      final server = FakeItemIconServer(later: {'Zaubertrank'});

      final answer = await _repository(server.client)
          .loadIcons(['Pandanblatt', 'Zaubertrank']);

      expect(answer.icons, {'Pandanblatt': null});
    });

    test('a status other than 200 throws', () async {
      final repository = _repository(_answering('{"ok":false}', status: 500));

      await expectLater(
        repository.loadIcons(['Milch']),
        throwsA(isA<http.ClientException>()),
      );
    });

    for (final (label, body) in <(String, String)>[
      ('a body that is no JSON', 'not json at all, Milch'),
      ('ok false', '{"ok":false}'),
      (
        'icons with a number',
        '{"ok":true,"generation":1,"pictures":"p","icons":{"Milch":3},'
            '"later":[]}',
      ),
      (
        'generation as text',
        '{"ok":true,"generation":"1","pictures":"p","icons":{},"later":[]}',
      ),
      ('a list', '[]'),
    ]) {
      test('an unreadable answer throws a FormatException, without the '
          'names: $label', () async {
        final repository = _repository(_answering(body));

        Object? thrown;
        try {
          await repository.loadIcons(['Milch']);
        } on Object catch (error) {
          thrown = error;
        }

        expect(thrown, isA<FormatException>());
        expect('$thrown', isNot(contains('Milch')));
      });
    }

    for (final (label, names) in <(String, List<String>)>[
      ('no name', <String>[]),
      ('51 names', [for (var i = 0; i < 51; i++) 'Name $i']),
      ('an empty name', ['Milch', '']),
      ('a blank name', ['Milch', '   ']),
      ('a name of 101 characters', ['a' * 101]),
    ]) {
      test('a request the server would refuse is not sent: $label', () async {
        final server = FakeItemIconServer();

        await expectLater(
          _repository(server.client).loadIcons(names),
          throwsArgumentError,
        );

        expect(server.requests, isEmpty);
      });
    }

    test('50 names and a name of 100 characters are sent', () async {
      final server = FakeItemIconServer();
      final names = [for (var i = 0; i < 49; i++) 'Name $i', 'a' * 100];

      await _repository(server.client).loadIcons(names);

      expect(server.askedNames, names);
      expect(server.refusedPosts, isEmpty);
    });

    test('canAsk: blank and over 100 characters are refused', () {
      expect(ItemIconRepository.canAsk('Milch'), isTrue);
      expect(ItemIconRepository.canAsk(''), isFalse);
      expect(ItemIconRepository.canAsk('  '), isFalse);
      expect(ItemIconRepository.canAsk('a' * 100), isTrue);
      expect(ItemIconRepository.canAsk('a' * 101), isFalse);
    });
  });

  group('the drawings', () {
    test(
      'the bundled set is the answer of the server, with drawings',
      () async {
        final set = await _repository(FakeItemIconServer().client)
            .loadBundledIconSet();

        expect(set.pictures, FakeItemIconServer.bundledPictures);
        expect(set.drawings, contains('milch'));
        expect(set.drawings['milch'], startsWith('<svg'));
      },
    );

    test('nothing is saved before a fetch', () async {
      final saved = await _repository(FakeItemIconServer().client)
          .loadSavedIconSet();

      expect(saved, isNull);
    });

    test('a fetched set is saved, and loading it gives the same set', () async {
      final server = FakeItemIconServer(pictures: 'state-b')
        ..drawAll(['milch', 'halloumi']);
      final preferences = MemoryAppPreferences();

      final fetched = await _repository(
        server.client,
        preferences: preferences,
      ).updateSavedIconSet();
      final loaded = await _repository(
        FakeItemIconServer().client,
        preferences: preferences,
      ).loadSavedIconSet();

      expect(fetched.pictures, 'state-b');
      expect(server.gets, hasLength(1));
      expect(loaded?.pictures, 'state-b');
      expect(loaded?.drawings, fetched.drawings);
      expect(loaded?.drawings.keys, ['milch', 'halloumi']);
    });

    test(
      'a fetch with a bad status or body throws and saves nothing',
      () async {
        for (final client in [
          _answering('{"ok":false}', status: 503),
          _answering('garbage'),
          _answering('{"ok":true,"pictures":"p","icons":{"a":{"nosvg":1}}}'),
        ]) {
          final preferences = MemoryAppPreferences();
          final repository = _repository(client, preferences: preferences);

          await expectLater(repository.updateSavedIconSet(), throwsA(anything));

          expect(await repository.loadSavedIconSet(), isNull);
        }
      },
    );

    test('a broken saved set throws on loading', () async {
      final repository = _repository(
        FakeItemIconServer().client,
        preferences: MemoryAppPreferences(
          initialStrings: {'item_icon_set': 'garbage'},
        ),
      );

      await expectLater(repository.loadSavedIconSet(), throwsFormatException);
    });

    test('the drawings fall back to the bundled set when the saved one is '
        'broken', () async {
      final container = ProviderContainer(
        overrides: [
          itemIconHttpClientProvider.overrideWithValue(
            FakeItemIconServer().client,
          ),
          appPreferencesProvider.overrideWithValue(
            MemoryAppPreferences(initialStrings: {'item_icon_set': '{"x":1}'}),
          ),
        ],
      );
      addTearDown(container.dispose);

      final drawings = await container.read(itemIconDrawingsProvider.future);
      final bundled = await container
          .read(itemIconRepositoryProvider)
          .loadBundledIconSet();

      expect(drawings, bundled.drawings);
    });

    test(
      'delivered drawings go over the bundled ones, the rest stays',
      () async {
        final server = FakeItemIconServer(pictures: 'state-b')
          ..drawings['milch'] = '<svg id="new"/>'
          ..drawings['halloumi'] = '<svg id="halloumi"/>';
        final preferences = MemoryAppPreferences();
        await _repository(
          server.client,
          preferences: preferences,
        ).updateSavedIconSet();
        final container = ProviderContainer(
          overrides: [
            itemIconHttpClientProvider.overrideWithValue(server.client),
            appPreferencesProvider.overrideWithValue(preferences),
          ],
        );
        addTearDown(container.dispose);

        final drawings = await container.read(itemIconDrawingsProvider.future);

        expect(drawings['milch'], '<svg id="new"/>');
        expect(drawings['halloumi'], '<svg id="halloumi"/>');
        expect(drawings, contains('apfel'), reason: 'a carried drawing stays');
      },
    );
  });

  test('the default client reaches nothing', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final client = container.read(itemIconHttpClientProvider);

    await expectLater(
      client.post(Uri.parse('https://api.yamt.de/icons'), body: '{}'),
      throwsA(isA<http.ClientException>()),
    );
    await expectLater(
      client.get(Uri.parse('https://api.yamt.de/icons')),
      throwsA(isA<http.ClientException>()),
    );
  });
}
