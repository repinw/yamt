import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/hooked_fake_firestore.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';
import 'acceptance_harness.dart';

// The shopping list page over the real `ShoppingListRepository` on a fake
// Firestore that a test can hook (G16, #967): the tests look at what is
// stored, not at how the app writes it.

/// The household of the page and of "another member".
class StorageShopping {
  /// Holds the fakes.
  new _({
    required this.firestore,
    required this.mine,
    required this.other,
    required this.server,
  });

  /// The fake Firestore with hooks.
  final HookedFakeFirestore firestore;

  /// The repository of this phone.
  final ShoppingListRepository mine;

  /// The repository of another member's phone, on the same Firestore.
  final ShoppingListRepository other;

  /// The fake icon server.
  final FakeItemIconServer server;

  /// The list as another member reads it now.
  Future<List<ShoppingListItem>> stored(WidgetTester tester) async =>
      (await tester.runAsync(other.readAll))!;

  /// The entry [id] as another member reads it now, or null.
  Future<ShoppingListItem?> storedEntry(WidgetTester tester, String id) async {
    final all = await stored(tester);
    return all.where((item) => item.id == id).firstOrNull;
  }

  /// The raw stored document of the entry [id] (encrypted, with its nonce).
  Future<Map<String, dynamic>?> rawDocument(
    WidgetTester tester,
    String id,
  ) async {
    final snapshot = await tester.runAsync(
      () => firestore
          .collection('households')
          .doc('household-1')
          .collection('shopping_list_items')
          .doc(id)
          .get(),
    );
    return snapshot!.data();
  }

  /// Another member replaces the list by [items].
  Future<void> otherSaves(
    WidgetTester tester,
    List<ShoppingListItem> items,
  ) async {
    await tester.runAsync(() => other.saveAll(items));
  }
}

/// Opens the shopping list page with [items] stored, and
/// the fake [server] as the only icon server.
Future<StorageShopping> pumpShoppingOnFirestore(
  WidgetTester tester, {
  required FakeItemIconServer server,
  required List<ShoppingListItem> items,
}) async {
  useTallScreen(tester);
  final firestore = HookedFakeFirestore();
  final key = await tester.runAsync(PayloadCipher.newDataKey);
  final cipher = (
    householdId: 'household-1',
    key: key!,
    cipher: PayloadCipher(key),
  );
  final mine = ShoppingListRepository(
    firestore: firestore,
    householdCipher: cipher,
  );
  final other = ShoppingListRepository(
    firestore: firestore,
    householdCipher: cipher,
  );
  await tester.runAsync(() => other.saveAll(items));
  firestore.resetCounts();
  final shelves = FakeShoppingShelfChoiceRepository();
  addTearDown(shelves.dispose);
  final container = ProviderContainer(
    overrides: [
      iconServerOverride(server),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      shoppingListRepositoryProvider.overrideWithValue(mine),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      inventoryItemRepositoryProvider.overrideWithValue(
        FakeInventoryItemRepository(const []),
      ),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => acceptanceNow),
      ...householdMembersOverrides(memberCount: 1),
    ],
  )..listen(inventoryItemsControllerProvider, (_, _) {});
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ShoppingListPage(),
      ),
    ),
  );
  await realSettle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 11));
  });
  return StorageShopping._(
    firestore: firestore,
    mine: mine,
    other: other,
    server: server,
  );
}

/// Lets the fake Firestore (which answers after a real moment), the streams
/// and the animations finish.
Future<void> realSettle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Settles until [done] is true, at most about five seconds.
Future<bool> realUntil(
  WidgetTester tester,
  Future<bool> Function() done,
) async {
  for (var i = 0; i < 40; i++) {
    if (await done()) return true;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  return await done();
}
