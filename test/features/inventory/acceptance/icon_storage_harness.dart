import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_page.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/'
    'shopping_shelf_choice_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/hooked_fake_firestore.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart' show acceptanceNow;
import 'unified_look_harness.dart' as look;

export '../../../helpers/item_icon_finders.dart'
    show
        anyIconIn,
        iconIn,
        iconOnScreen,
        iconServerOverride,
        letterIn,
        withStoredIcon;
export 'unified_look_harness.dart' show food, rowOf, settle;

const _household = 'household-1';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// What a test looks at after the Vorrat page opened over the real
/// repository on a hooked fake Firestore.
class StorageVorrat {
  /// Holds the fakes.
  const new _({
    required this.firestore,
    required this.store,
    required this.server,
    required this.container,
  });

  /// The fake Firestore with hooks.
  final HookedFakeFirestore firestore;

  /// The store another member's phone reads and writes.
  final FirestoreInventoryItemStore store;

  /// The fake icon server, the only server of the app.
  final FakeItemIconServer server;

  /// The providers of the app.
  final ProviderContainer container;
}

/// Opens the Vorrat page with [items] in German on a phone, with only the data
/// layer and the icon [server] faked. It is the page of `pumpVorratPage`
/// (unified look harness) with the one extra override of #967.
Future<StorageVorrat> pumpVorratOnFirestore(
  WidgetTester tester, {
  required List<InventoryItem> items,
  required FakeItemIconServer server,
}) async {
  // The picture of a food is cached on disk; the cache wants a folder.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => Directory.systemTemp.path,
      );
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        ),
  );
  const ratio = 3.0;
  tester.view
    ..devicePixelRatio = ratio
    ..physicalSize = const Size(look.phoneWidth * ratio, 900 * ratio)
    ..padding = const FakeViewPadding(top: look.statusBarHeight * ratio)
    ..viewPadding = const FakeViewPadding(top: look.statusBarHeight * ratio);
  addTearDown(tester.view.reset);
  final firestore = HookedFakeFirestore();
  final key = await tester.runAsync(PayloadCipher.newDataKey);
  final store = FirestoreInventoryItemStore(
    firestore: firestore,
    cipher: PayloadCipher(key!),
  );
  for (final item in items) {
    await tester.runAsync(
      () =>
          store.save(householdId: _household, id: item.id, data: item.toJson()),
    );
  }
  firestore.resetCounts();
  final vorrat = FirestoreInventoryItemRepository(
    household: (householdId: _household, store: store),
    sessionShutdownSignal: SessionShutdownSignal(),
  );
  final shopping = FakeShoppingListRepository();
  final shelves = FakeShoppingShelfChoiceRepository();
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final container = ProviderContainer(
    overrides: [
      iconServerOverride(server),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      ...householdMembersOverrides(memberCount: 1),
      firebaseAuthProvider.overrideWithValue(auth),
      inventoryItemRepositoryProvider.overrideWithValue(vorrat),
      shoppingListRepositoryProvider.overrideWithValue(shopping),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(),
      ),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => acceptanceNow),
    ],
  )..listen(inventoryItemsControllerProvider, (_, _) {});
  addTearDown(container.dispose);
  addTearDown(shelves.dispose);
  addTearDown(shopping.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: const Scaffold(body: InventoryPage(includeHomeShellChrome: true)),
      ),
    ),
  );
  await look.settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    // The image cache schedules a 10 s clean-up when a picture loads, and a
    // fake "no answer in time" ends.
    await tester.pump(const Duration(minutes: 11));
  });
  return StorageVorrat._(
    firestore: firestore,
    store: store,
    server: server,
    container: container,
  );
}

/// The stored items, as another member's phone reads them.
Future<List<InventoryItem>> storedItems(
  WidgetTester tester,
  StorageVorrat app,
) async {
  final documents = await tester.runAsync(
    () => app.store.readAll(householdId: _household),
  );
  return [
    for (final document in documents!)
      InventoryItem.fromJson({...document.data, 'id': document.id}),
  ];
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
