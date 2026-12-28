import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/item_icons.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/memory_app_preferences.dart';

// Source: G19 and G20 in lib/core/widgets/CRITERIA.md (#967, changed
// 2026-12-28). The gate is one place: the names that the features hand to
// `ItemIcons`. The rows of the G19 table that need no page of their own are
// driven here at that level (the page flows are in g19_pages_test.dart, the
// app root in g20_g21_g22_app_root_test.dart). Contract of the builder:
// `ItemIcons.allowAsking({required bool allowed})`; without a call the gate
// stays open.

Future<void> _settle() async {
  for (var i = 0; i < 6; i++) {
    await pumpEventQueue(times: 30);
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

ProviderContainer _open(FakeItemIconServer server) {
  final container = ProviderContainer(
    overrides: [
      itemIconHttpClientProvider.overrideWithValue(server.client),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

ItemIconCandidate _candidate(String name, {ItemIcon? icon, String? id}) =>
    (id: id ?? 'id-$name', name: name, icon: icon, mayAsk: true);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The rows of the G19 table at the level of the names handed in. Every
  // name of every row is a name that the app would ask with the switch on
  // (the fake server answers `milch` for all of them).
  const rows = <String, List<String>>{
    'a list is imported as text: "Brot, Eier"': ['Brot', 'Eier'],
    'the catalog hit "Skyr" goes to the household list': ['Skyr'],
    'the Vorrat product "Halloumi" is created by hand': ['Halloumi'],
    'the barcode of "Skyr" is scanned, no product picture': ['Skyr'],
    'a receipt line is saved as the catalog product "Rispentomaten"': [
      'Rispentomaten',
    ],
    'the recipe line "2 EL Olivenöl" (the food "Olivenöl")': ['Olivenöl'],
    'the food "GURKEN" of a Vorlage': ['GURKEN'],
    'I pick "Skyr" in the search and eat it into the diary': ['Skyr'],
    'items from before this version without an icon, at the start': [
      'Haferflocken',
      'Honig',
    ],
    '"Pandanblatt" got "later" before; the app starts again': ['Pandanblatt'],
    'an older app dropped the icon of "Milch"; nothing else is named "Milch"': [
      'Milch',
    ],
  };

  group('G19: with the switch off no name is handed on', () {
    for (final MapEntry(key: row, value: names) in rows.entries) {
      test('G19: $row: none goes out, the letter stays', () async {
        final server = FakeItemIconServer(answerForOthers: 'milch');
        final container = _open(server);
        container.read(itemIconsProvider.notifier).allowAsking(allowed: false);

        final found = container.read(itemIconsProvider.notifier).resolve([
          for (final name in names) _candidate(name),
        ]);
        await _settle();

        expect(server.askedNames, isEmpty, reason: 'no name leaves the phone');
        expect(server.posts, isEmpty);
        expect(found, isEmpty, reason: 'nothing is stored: the letters show');
      });
    }

    test('G19: a name handed in again and again is never sent', () async {
      final server = FakeItemIconServer(answerForOthers: 'milch');
      final container = _open(server);
      final icons = container.read(itemIconsProvider.notifier)
        ..allowAsking(allowed: false);

      for (var i = 0; i < 3; i++) {
        icons.resolve([_candidate('Hafermilch'), _candidate('Brot')]);
        await _settle();
      }

      expect(server.askedNames, isEmpty);
    });

    test('G19: "Milch" with a same-named Vorrat item `butter` shows '
        '`butter`, nothing is asked', () async {
      final server = FakeItemIconServer(answerForOthers: 'joghurt');
      final container = _open(server);
      final icons = container.read(itemIconsProvider.notifier)
        ..allowAsking(allowed: false)
        ..report('inventory', const [
          (
            itemId: 'v1',
            name: 'Milch',
            icon: ItemIcon(name: 'butter', generation: 1),
          ),
        ]);

      final found = icons.resolve([_candidate('Milch', id: 'l1')]);
      await _settle();

      expect(found['l1']?.icon.name, 'butter');
      expect(server.askedNames, isEmpty);
    });

    test('G19: a stored icon stays and is not asked again', () async {
      final server = FakeItemIconServer(answerForOthers: 'joghurt');
      final container = _open(server);
      final icons = container.read(itemIconsProvider.notifier)
        ..allowAsking(allowed: false);

      final found = icons.resolve([
        _candidate(
          'Milch',
          id: 'l1',
          icon: const ItemIcon(name: 'milch', generation: 1),
        ),
      ]);
      await _settle();

      expect(found, isEmpty, reason: 'nothing changes at the entry');
      expect(server.askedNames, isEmpty);
    });

    test('G19: an item that takes along the icon `milch` of its list '
        'entry shows it, nothing is asked', () async {
      final server = FakeItemIconServer(answerForOthers: 'joghurt');
      final container = _open(server);
      final icons = container.read(itemIconsProvider.notifier)
        ..allowAsking(allowed: false);

      final found = icons.resolve(
        [_candidate('Milch', id: 'v1')],
        taken: const {'v1': ItemIcon(name: 'milch', generation: 1)},
      );
      await _settle();

      expect(found['v1']?.icon.name, 'milch');
      expect(server.askedNames, isEmpty);
    });

    test(
      'G19: the plain food "Banane" keeps the icon the list gives it',
      () async {
        final server = FakeItemIconServer(answerForOthers: 'joghurt');
        final container = _open(server);
        final icons = container.read(itemIconsProvider.notifier)
          ..allowAsking(allowed: false);

        final found = icons.resolve(
          [_candidate('Banane', id: 'v1')],
          taken: const {'v1': ItemIcon(name: 'banane', generation: 1)},
        );
        await _settle();

        expect(found['v1']?.icon.name, 'banane');
        expect(server.askedNames, isEmpty);
      },
    );
  });

  group('G20: turning the switch off counts at once', () {
    test('G20: names collected and not yet sent are not sent', () async {
      final server = FakeItemIconServer(answerForOthers: 'milch');
      final container = _open(server);
      final icons = container.read(itemIconsProvider.notifier)
        ..holdAsking('test-hold')
        ..resolve([
          for (var i = 0; i < 30; i++) _candidate('Name $i'),
          _candidate('Hafermilch'),
          _candidate('Halloumi'),
        ]);
      await _settle();
      expect(server.askedNames, isEmpty, reason: 'they wait for the hold');

      icons
        ..allowAsking(allowed: false)
        ..releaseAsking('test-hold');
      await _settle();

      expect(server.askedNames, isEmpty, reason: 'none of the 32 is sent');
    });

    test('G20: right after, "Brot" added is not asked', () async {
      final server = FakeItemIconServer(answerForOthers: 'milch');
      final container = _open(server);
      final icons = container.read(itemIconsProvider.notifier)
        ..resolve([_candidate('Hafermilch')]);
      await _settle();

      icons.allowAsking(allowed: false);
      final found = icons.resolve([_candidate('Brot')]);
      await _settle();

      expect(server.askedNames, isNot(contains('Brot')));
      expect(found, isEmpty);
    });

    test('G20: the items keep what they show; nothing is taken away', () async {
      final server = FakeItemIconServer(answerForOthers: 'milch');
      final container = _open(server);
      final icons = container.read(itemIconsProvider.notifier)
        ..report('inventory', const [
          (
            itemId: 'v1',
            name: 'Butter',
            icon: ItemIcon(name: 'butter', generation: 1),
          ),
        ])
        ..allowAsking(allowed: false);

      expect(icons.ofItem('v1')?.name, 'butter');
    });
  });
}
