// G3 table "Vorrat item saved from a receipt line" (E70) and the receipt row
// of G15: which names the Vorrat sweep sends to the server. Driven through the
// sweep of the Vorrat with the fake icon server; the test reads the names that
// reach the server, nothing else.
//
// "Called like its printed line" is the same text, apart from spaces at the
// start and end; upper and lower case count. A known product points at a
// product of the shared catalog (a global food id that is not `pending-...`)
// or has a barcode.
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_icons_controller.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';

const _household = 'household-1';
const _barcode = '4000417025005';
const _picture = 'https://example.test/photo.jpg';

class _History implements InventoryActivityEventRepository {
  @override
  Stream<List<InventoryActivityEvent>> watchRecent({int limit = 50}) =>
      Stream.value(const []);

  @override
  Future<bool> appendAll(List<InventoryActivityEvent> events) async => true;
}

/// A Vorrat item saved from the receipt line [printed]. [catalog] makes it a
/// product of the shared catalog, [barcode] gives it a barcode, [picture] a
/// product picture, [byAi] an estimate of the AI.
InventoryItem _saved(
  String name, {
  required String printed,
  bool catalog = false,
  bool barcode = false,
  bool picture = false,
  bool byAi = false,
}) => InventoryItem.create(
  id: 'item-$name-$printed',
  name: name,
  ocrName: printed,
  entryDate: DateTime(2026, 11, 20),
  storeName: 'REWE',
  quantity: 1,
  barcode: barcode ? _barcode : null,
  imageUrl: picture ? _picture : null,
  aiEstimated: byAi,
  globalFoodItemId: catalog ? 'catalog-1' : null,
);

/// Lets the Vorrat sweep run over [items] and returns the server it asked.
Future<FakeItemIconServer> _sweep(
  List<InventoryItem> items, {
  List<InventoryItem> later = const [],
}) async {
  final server = FakeItemIconServer();
  final inner = FirestoreInventoryItemStore(
    firestore: FakeFirebaseFirestore(),
    cipher: PayloadCipher(await PayloadCipher.newDataKey()),
  );
  for (final item in items) {
    await inner.save(householdId: _household, id: item.id, data: item.toJson());
  }
  final container = ProviderContainer(
    overrides: [
      itemIconHttpClientProvider.overrideWithValue(server.client),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      inventoryItemRepositoryProvider.overrideWithValue(
        FirestoreInventoryItemRepository(
          household: (householdId: _household, store: inner),
          sessionShutdownSignal: SessionShutdownSignal(),
        ),
      ),
      inventoryActivityEventRepositoryProvider.overrideWithValue(_History()),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
    ],
  );
  addTearDown(container.dispose);
  container
    ..listen(inventoryItemsProvider, (_, _) {})
    ..listen(inventoryItemIconsControllerProvider, (_, _) {});
  await container.read(inventoryItemsProvider.future);
  for (var i = 0; i < 8; i++) {
    await pumpEventQueue(times: 30);
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  if (later.isNotEmpty) {
    // The names asked so far stay in `server.askedNames`; the test reads the
    // difference.
    for (final item in later) {
      await inner.save(
        householdId: _household,
        id: item.id,
        data: item.toJson(),
      );
    }
    for (var i = 0; i < 8; i++) {
      await pumpEventQueue(times: 30);
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }
  return server;
}

/// The names that went out, without spaces at the ends.
Future<List<String>> _asked(List<InventoryItem> items) async => [
  for (final name in (await _sweep(items)).askedNames) name.trim(),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('E70: called like the printed line', () {
    test(
      'E70: a catalog product, no picture: "Rispentomaten" goes out',
      () async {
        expect(
          await _asked([
            _saved('Rispentomaten', printed: 'Rispentomaten', catalog: true),
          ]),
          ['Rispentomaten'],
        );
      },
    );

    test('E70: a product with a barcode, no picture: "Rispentomaten" goes '
        'out, never the barcode', () async {
      final server = await _sweep([
        _saved('Rispentomaten', printed: 'Rispentomaten', barcode: true),
      ]);

      expect(server.askedNames.map((n) => n.trim()), ['Rispentomaten']);
      expectOnlyNamesGoOut(server);
      for (final request in server.requests) {
        expect(request.body.contains(_barcode), isFalse);
        expect(request.url.toString().contains(_barcode), isFalse);
      }
    });

    test(
      'E70: my own product, no catalog, no barcode: nothing goes out',
      () async {
        expect(
          await _asked([_saved('Rispentomaten', printed: 'Rispentomaten')]),
          isEmpty,
        );
      },
    );

    test(
      'E70: a catalog product with a product picture: nothing goes out',
      () async {
        expect(
          await _asked([
            _saved(
              'Rispentomaten',
              printed: 'Rispentomaten',
              catalog: true,
              picture: true,
            ),
          ]),
          isEmpty,
        );
      },
    );

    test('E70: an item the AI estimated, called like its printed line, also '
        'with a barcode: nothing goes out', () async {
      expect(
        await _asked([
          _saved(
            'Rispentomaten',
            printed: 'Rispentomaten',
            barcode: true,
            byAi: true,
          ),
          _saved(
            'Gurken',
            printed: 'Gurken',
            catalog: true,
            barcode: true,
            byAi: true,
          ),
        ]),
        isEmpty,
      );
    });
  });

  group('E70: another case or another text than the printed line', () {
    test('E70: printed "RISPENTOMATEN", my own product "Rispentomaten": '
        'upper and lower case count, so it goes out', () async {
      expect(
        await _asked([_saved('Rispentomaten', printed: 'RISPENTOMATEN')]),
        ['Rispentomaten'],
      );
    });

    test('E70: printed "rispentomaten", my own product "Rispentomaten": '
        'it goes out', () async {
      expect(
        await _asked([_saved('Rispentomaten', printed: 'rispentomaten')]),
        ['Rispentomaten'],
      );
    });

    for (final name in [
      'Rispentomaten ',
      ' Rispentomaten',
      ' Rispentomaten ',
    ]) {
      test('E70: my own product "$name" (spaces at the ends) and the printed '
          '"Rispentomaten" are the same text: nothing goes out', () async {
        expect(await _asked([_saved(name, printed: 'Rispentomaten')]), isEmpty);
      });
    }

    test('E70: a catalog product "Rispentomaten " (a space at the end) and '
        'the printed "Rispentomaten": it is known, so it goes out', () async {
      expect(
        await _asked([
          _saved('Rispentomaten ', printed: 'Rispentomaten', catalog: true),
        ]),
        ['Rispentomaten'],
      );
    });

    test('E70: printed "HAEHN.BRUST 400G", saved as the catalog product '
        '"Hähnchenbrust": the product name goes out, never the printed '
        'line', () async {
      final server = await _sweep([
        _saved('Hähnchenbrust', printed: 'HAEHN.BRUST 400G', catalog: true),
      ]);

      expect(server.askedNames, ['Hähnchenbrust']);
      expect(
        server.requests.any((r) => r.body.contains('HAEHN')),
        isFalse,
        reason: 'The printed line never leaves the phone.',
      );
    });

    test('E70: printed "HAEHN.BRUST 400G", saved as my own product '
        '"Hähnchenbrust": the product name goes out, never the printed '
        'line', () async {
      final server = await _sweep([
        _saved('Hähnchenbrust', printed: 'HAEHN.BRUST 400G'),
      ]);

      expect(server.askedNames, ['Hähnchenbrust']);
      expect(
        server.requests.any((r) => r.body.contains('HAEHN')),
        isFalse,
        reason: 'The printed line never leaves the phone.',
      );
    });
  });

  group('E70: "Produkt wechseln" of a receipt item', () {
    final own = _saved('Rispentomaten', printed: 'Rispentomaten');

    test('E70: to a catalog product named like the printed line: its name '
        'goes out', () async {
      expect(await _asked([own]), isEmpty, reason: 'setup: before');
      final server = await _sweep(
        [own],
        later: [own.copyWith(globalFoodItemId: 'catalog-1')],
      );

      expect(server.askedNames.map((n) => n.trim()), ['Rispentomaten']);
    });

    test('E70: to a product with a barcode named like the printed line: its '
        'name goes out, never the barcode', () async {
      final server = await _sweep(
        [own],
        later: [own.copyWith(barcode: _barcode)],
      );

      expect(server.askedNames.map((n) => n.trim()), ['Rispentomaten']);
      expect(server.requests.any((r) => r.body.contains(_barcode)), isFalse);
    });
  });

  test(
    'G15 receipt row: known product and own product side by side: only '
    'the known one is asked with its name; the printed text is never sent',
    () async {
      final server = await _sweep([
        _saved('Rispentomaten', printed: 'Rispentomaten', catalog: true),
        _saved('Gurken', printed: 'Gurken'),
        _saved('Hähnchenbrust', printed: 'HAEHN.BRUST 400G'),
      ]);

      expect(
        server.askedNames.map((n) => n.trim()),
        unorderedEquals(['Rispentomaten', 'Hähnchenbrust']),
      );
    },
  );
}
