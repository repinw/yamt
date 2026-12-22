import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/item_icon_choice_repository.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/item_icon_sweep.dart';
import 'package:yamt/core/provider/item_icons.dart';

import '../../helpers/fake_item_icon_server.dart';
import '../../helpers/memory_app_preferences.dart';

// ItemIcons (#967): each name once per run, at most 50 per request, nothing
// while a feature loads, silent failures.

ItemIconCandidate _item(
  String name, {
  ItemIcon? icon,
  bool mayAsk = true,
  String? id,
}) => (id: id ?? name, name: name, icon: icon, mayAsk: mayAsk);

Future<void> _settle() async {
  for (var i = 0; i < 6; i++) {
    await pumpEventQueue(times: 30);
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

({ProviderContainer container, ItemIcons icons}) _open(
  FakeItemIconServer server,
) {
  final container = ProviderContainer(
    overrides: [
      itemIconHttpClientProvider.overrideWithValue(server.client),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
    ],
  );
  addTearDown(container.dispose);
  return (
    container: container,
    icons: container.read(itemIconsProvider.notifier),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('own choices and asking (G12)', () {
    test('reading the choices is denied: no choices, asking goes on', () async {
      final server = FakeItemIconServer();
      final open = _open(server);
      open.icons.useChoices(
        _ChoiceReads(
          household: Stream.error(
            FirebaseException(
              plugin: 'cloud_firestore',
              code: 'permission-denied',
            ),
          ),
          private: Stream.error(
            FirebaseException(
              plugin: 'cloud_firestore',
              code: 'permission-denied',
            ),
          ),
        ),
      );
      open.icons.resolve([_item('Milch')]);
      await _settle();

      expect(server.askedNames, ['Milch']);
      expect(open.container.read(itemIconsProvider).choices, isEmpty);
    });

    test('a name that gets a choice while it waits is not sent', () async {
      final server = FakeItemIconServer();
      final household = StreamController<Map<String, String>>();
      addTearDown(household.close);
      final open = _open(server);
      open.icons.useChoices(
        _ChoiceReads(household: household.stream, private: Stream.value({})),
      );
      open.icons.resolve([_item('Milch'), _item('Brot')]);
      await _settle();
      expect(
        server.askedNames,
        isEmpty,
        reason: 'Nothing goes while it loads.',
      );

      household.add({KnownItemIcons.keyOf('Milch'): 'oel'});
      await _settle();

      expect(server.askedNames, ['Brot']);
    });
  });

  group('what is sent', () {
    test('51 names make two requests, 50 stay one', () async {
      final fifty = FakeItemIconServer();
      _open(fifty).icons
          .resolve([for (var i = 0; i < 50; i++) _item('Name $i')]);
      await _settle();
      expect(fifty.askedBatches.map((b) => b.length), [50]);

      final fiftyOne = FakeItemIconServer();
      _open(fiftyOne).icons
          .resolve([for (var i = 0; i < 51; i++) _item('Name $i')]);
      await _settle();
      expect(fiftyOne.askedBatches.map((b) => b.length), [50, 1]);
      expect(fiftyOne.askedNames.toSet(), hasLength(51));
    });

    test('names of one turn go in one request', () async {
      final server = FakeItemIconServer();
      final icons = _open(server).icons
        ..resolve([_item('Milch')])
        ..resolve([_item('Brot')]);
      await _settle();

      expect(server.askedBatches, [
        ['Milch', 'Brot'],
      ]);
      expect(icons, isNotNull);
    });

    test('each name once per run, also when resolved again', () async {
      final server = FakeItemIconServer(answers: {'Milch': 'milch'});
      final icons = _open(server).icons..resolve([_item('Milch')]);
      await _settle();
      icons
        ..resolve([_item('Milch')])
        ..resolve([_item('Milch', id: 'other-item')]);
      await _settle();

      expect(server.askedNames, ['Milch']);
    });

    test('"Milch" and " milch " are one name', () async {
      final server = FakeItemIconServer();
      _open(server).icons.resolve([
        _item('Milch'),
        _item(' milch ', id: 'second'),
        _item('MILCH', id: 'third'),
      ]);
      await _settle();

      expect(server.askedNames, ['Milch']);
    });

    test('a name is sent trimmed', () async {
      final server = FakeItemIconServer();
      _open(server).icons.resolve([_item('  Brot ')]);
      await _settle();

      expect(server.askedNames, ['Brot']);
    });

    test('an empty name and one of 101 characters are not sent and do not '
        'spoil the request', () async {
      final server = FakeItemIconServer();
      _open(server).icons.resolve([
        _item(''),
        _item('   ', id: 'blank'),
        _item('a' * 101),
        _item('Brot'),
        _item('b' * 100),
      ]);
      await _settle();

      expect(server.askedNames, ['Brot', 'b' * 100]);
      expect(server.refusedPosts, isEmpty);
    });

    test('an item that may not ask is never sent', () async {
      final server = FakeItemIconServer();
      _open(server).icons.resolve([_item('Lasagne', mayAsk: false)]);
      await _settle();

      expect(server.requests, isEmpty);
    });

    test('an item with a named icon, or "nothing fits" of this state, is not '
        'sent', () async {
      final server = FakeItemIconServer(answers: {'Brot': null});
      final icons = _open(server).icons..resolve([_item('Brot')]);
      await _settle();
      server.requests.clear();

      icons.resolve([
        _item('Milch', icon: const ItemIcon(name: 'milch', generation: 1)),
        _item('Pandanblatt', icon: const ItemIcon(name: null, generation: 1)),
        _item('Brot', icon: const ItemIcon(name: null, generation: 1)),
      ]);
      await _settle();

      expect(server.requests, isEmpty);
    });

    test(
      '"nothing fits" of an older generation is asked again, once',
      () async {
        final server = FakeItemIconServer(answers: {'Pandanblatt': null});
        final icons = _open(server).icons..resolve([_item('Pandanblatt')]);
        await _settle();
        expect(icons.state.generation, 1);

        server
          ..generation = 2
          ..answers['Pandanblatt'] = 'gewuerz'
          ..answers['Quark'] = 'ei';
        icons.resolve([_item('Quark')]);
        await _settle();
        expect(icons.state.generation, 2);
        const stale = ItemIcon(name: null, generation: 1);
        icons
          ..resolve([_item('Pandanblatt', icon: stale)])
          ..resolve([_item('Pandanblatt', icon: stale)]);
        await _settle();

        expect(
          server.askedNames.where((n) => n == 'Pandanblatt'),
          hasLength(2),
        );
        expect(icons.state.ofName('Pandanblatt')?.name, 'gewuerz');
      },
    );
  });

  group('a stored "nothing fits" of another phone\'s generation', () {
    Future<ItemIcons> knowingGeneration4(FakeItemIconServer server) async {
      server.generation = 4;
      final icons = _open(server).icons..resolve([_item('Quark')]);
      await _settle();
      expect(icons.state.generation, 4);
      server.requests.clear();
      return icons;
    }

    test(
      'of a newer generation is neither asked again nor overwritten',
      () async {
        final server = FakeItemIconServer(answers: {'Pandanblatt': 'gewuerz'});
        final icons = await knowingGeneration4(server);

        final found = icons.resolve([
          _item('Pandanblatt', icon: const ItemIcon(name: null, generation: 5)),
        ]);
        await _settle();

        expect(server.askedNames, isEmpty);
        expect(found, isEmpty);
      },
    );

    test('of an older generation is asked again', () async {
      final server = FakeItemIconServer(answers: {'Pandanblatt': 'gewuerz'});
      final icons = await knowingGeneration4(server);

      icons.resolve([
        _item('Pandanblatt', icon: const ItemIcon(name: null, generation: 3)),
      ]);
      await _settle();

      expect(server.askedNames, ['Pandanblatt']);
    });
  });

  group('what comes back', () {
    test(
      'an answer is known by name and resolves into an icon to store',
      () async {
        final server = FakeItemIconServer(answers: {'Milch': 'milch'});
        final icons = _open(server).icons..resolve([_item('Milch')]);
        await _settle();

        final found = icons.resolve([_item('Milch', id: 'm1')]);

        expect(found['m1']?.name, 'Milch');
        expect(found['m1']?.icon, const ItemIcon(name: 'milch', generation: 1));
      },
    );

    test('a same-named item of the household is used and the server is '
        'not asked', () async {
      final server = FakeItemIconServer(answers: {'Milch': 'joghurt'});
      final icons = _open(server).icons
        ..report('vorrat', [
          (
            itemId: 'v1',
            name: 'Milch',
            icon: const ItemIcon(name: 'butter', generation: 1),
          ),
        ]);

      final found = icons.resolve([_item('milch', id: 's1')]);
      await _settle();

      expect(found['s1']?.icon.name, 'butter');
      expect(server.requests, isEmpty);
    });

    test(
      'a name that the household answers while it waits is not sent',
      () async {
        final server = FakeItemIconServer();
        _open(server).icons
          ..holdAsking('vorrat')
          ..resolve([_item('Milch')])
          ..report('vorrat', [
            (
              itemId: 'v1',
              name: 'milch',
              icon: const ItemIcon(name: 'butter', generation: 1),
            ),
          ])
          ..releaseAsking('vorrat');
        await _settle();

        expect(server.askedNames, isEmpty);
      },
    );

    test('"later" is not asked again in this run', () async {
      final server = FakeItemIconServer(later: {'Pandanblatt'});
      final icons = _open(server).icons..resolve([_item('Pandanblatt')]);
      await _settle();
      icons.resolve([_item('Pandanblatt')]);
      await _settle();

      expect(server.askedNames, ['Pandanblatt']);
      expect(icons.state.ofName('Pandanblatt'), isNull);
    });

    for (final fault in IconServerFault.values) {
      if (fault == IconServerFault.silent) continue;
      test('a failed request ($fault) is not asked again in this run and '
          'throws nothing', () async {
        final server = FakeItemIconServer()..postFault = fault;
        final icons = _open(server).icons..resolve([_item('Brot')]);
        await _settle();
        server.postFault = null;
        icons.resolve([_item('Brot')]);
        await _settle();

        expect(server.askedNames, ['Brot']);
        expect(icons.state.ofName('Brot'), isNull);
      });
    }

    test('a failed request does not stop the names that come later', () async {
      final server = FakeItemIconServer(answers: {'Milch': 'milch'})
        ..postFault = IconServerFault.errorStatus;
      final icons = _open(server).icons..resolve([_item('Brot')]);
      await _settle();
      server.postFault = null;
      icons.resolve([_item('Milch')]);
      await _settle();

      expect(server.askedNames, ['Brot', 'Milch']);
      expect(icons.state.ofName('Milch')?.name, 'milch');
    });
  });

  group('while a feature loads its items', () {
    test('nothing is sent until the hold ends', () async {
      final server = FakeItemIconServer();
      final icons = _open(server).icons
        ..holdAsking('shopping')
        ..resolve([_item('Milch')]);
      await _settle();
      expect(server.requests, isEmpty);

      icons.releaseAsking('shopping');
      await _settle();
      expect(server.askedNames, ['Milch']);
    });

    test('with two features, it waits for both', () async {
      final server = FakeItemIconServer();
      final icons = _open(server).icons
        ..holdAsking('shopping')
        ..holdAsking('vorrat')
        ..resolve([_item('Milch')])
        ..releaseAsking('shopping');
      await _settle();
      expect(server.requests, isEmpty);

      icons.releaseAsking('vorrat');
      await _settle();
      expect(server.askedNames, ['Milch']);
    });

    test('holding twice keeps the one hold', () async {
      final server = FakeItemIconServer();
      _open(server).icons
        ..holdAsking('shopping')
        ..holdAsking('shopping')
        ..resolve([_item('Milch')])
        ..releaseAsking('shopping');
      await _settle();

      expect(server.askedNames, ['Milch']);
    });
  });

  group('reportItemIcons', () {
    final controller = StreamController<List<String>>.broadcast();
    final loading = StreamNotifierProvider.autoDispose<_Feature, List<String>>(
      () => _Feature(controller.stream),
    );

    test('nothing is sent while the first list loads, and it is sent when '
        'the list arrives', () async {
      final server = FakeItemIconServer();
      final env = _open(server);
      final subscription = env.container.listen(loading, (_, _) {});
      env.icons.resolve([_item('Milch')]);
      await _settle();
      expect(server.requests, isEmpty);

      controller.add(['Butter']);
      await _settle();
      expect(server.askedNames, ['Milch']);
      expect(env.icons.ofItem('Butter')?.name, 'milch');
      subscription.close();
    });

    test('it is sent when nobody watches that list any more', () async {
      final server = FakeItemIconServer();
      final env = _open(server);
      final subscription = env.container.listen(loading, (_, _) {});
      env.icons.resolve([_item('Milch')]);
      await _settle();
      expect(server.requests, isEmpty);

      subscription.close();
      await _settle();
      expect(server.askedNames, ['Milch']);
    });
  });
}

/// Icon choices that read from the given streams and own nothing else.
class _ChoiceReads extends ItemIconChoiceRepository {
  new({required this.household, required this.private})
    : super(firestore: null);

  final Stream<Map<String, String>> household;
  final Stream<Map<String, String>> private;

  @override
  Stream<Map<String, String>> watchChoices({required bool isPrivate}) =>
      isPrivate ? private : household;
}

/// A feature's list of items that loads from [_source], as the real ones do.
class _Feature extends StreamNotifier<List<String>> {
  new(this._source);

  final Stream<List<String>> _source;

  @override
  Stream<List<String>> build() {
    listenSelf(
      reportItemIcons<List<String>>(
        ref,
        'feature',
        (items) => [
          for (final name in items)
            (
              itemId: name,
              name: name,
              icon: const ItemIcon(name: 'milch', generation: 1),
            ),
        ],
      ),
    );
    return _source;
  }
}
