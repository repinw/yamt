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

import '../../../../helpers/fake_item_icon_server.dart';
import '../../../../helpers/memory_app_preferences.dart';

// The Vorrat sweep of #967: which names it asks the server. A receipt line
// without a product name is called as it is printed, and the printed line
// never leaves the phone (core widgets G3, scanner I2).

const _household = 'household-1';

class _History implements InventoryActivityEventRepository {
  @override
  Stream<List<InventoryActivityEvent>> watchRecent({int limit = 50}) =>
      Stream.value(const []);

  @override
  Future<bool> appendAll(List<InventoryActivityEvent> events) async => true;
}

InventoryItem _item(String id, String name, {String? ocrName}) =>
    InventoryItem.create(
      id: id,
      name: name,
      ocrName: ocrName,
      entryDate: DateTime(2026, 11, 20),
      storeName: 'REWE',
      quantity: 1,
    );

Future<List<String>> _asked(
  List<InventoryItem> items,
  FakeItemIconServer server,
) async {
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
  for (var i = 0; i < 6; i++) {
    await pumpEventQueue(times: 30);
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  return server.askedNames;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an item whose name is its printed line is never asked', () async {
    final asked = await _asked([
      _item('a', 'HAEHN.BRUST 400G', ocrName: 'HAEHN.BRUST 400G'),
    ], FakeItemIconServer());

    expect(asked, isEmpty);
  });

  test('an item with a product name that differs from its printed line is '
      'asked with the product name only', () async {
    final server = FakeItemIconServer(answers: {'Hähnchenbrust': 'haehnchen'});

    final asked = await _asked([
      _item('b', 'Hähnchenbrust', ocrName: 'HAEHN.BRUST 400G'),
    ], server);

    expect(asked, ['Hähnchenbrust']);
  });

  test('an item without a printed line is asked', () async {
    final asked = await _asked([_item('c', 'Milch')], FakeItemIconServer());

    expect(asked, ['Milch']);
  });

  test(
    'all three together: only the printed-line item stays at home',
    () async {
      final asked = await _asked([
        _item('a', 'HAEHN.BRUST 400G', ocrName: 'HAEHN.BRUST 400G'),
        _item('b', 'Hähnchenbrust', ocrName: 'HAEHN.BRUST 400G'),
        _item('c', 'Milch'),
      ], FakeItemIconServer());

      expect(asked, unorderedEquals(['Hähnchenbrust', 'Milch']));
    },
  );
}
