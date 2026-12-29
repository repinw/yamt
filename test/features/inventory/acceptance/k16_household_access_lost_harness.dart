import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/app.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/device/device_force.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_repository.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/auth/data/user_profile_dto.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/household/data/household_data_repository.dart';
import 'package:yamt/features/household/data/household_key_repository.dart';
import 'package:yamt/features/household/data/household_member_repository.dart';
import 'package:yamt/features/household/data/household_repository.dart';
import 'package:yamt/features/household/presentation/controllers/household_membership_controller.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/scanner/presentation/shared/shared_receipt_service.dart';

import '../../../helpers/fake_firebase_storage.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_key_backup.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../calories/support/fake_calories_repositories.dart';

/// The shared household whose Vorrat is shown at the start.
const sharedHouseholdId = 'shared';

/// The household of the user.
const ownHouseholdId = 'own';

/// The signed-in user.
const k16UserId = 'me';

/// What Firestore throws for a household the user may not read.
FirebaseException permissionDenied() =>
    FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');

/// What Firestore throws without a network.
FirebaseException noNetwork() =>
    FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');

/// "Skyr" in the own Vorrat, nearly used up when [almostEmpty].
InventoryItem skyr({bool almostEmpty = false}) => InventoryItem.create(
  id: 'own-skyr',
  name: 'Skyr',
  // The suggestions rule reads the real clock, so the pack is bought lately.
  entryDate: DateTime.now().subtract(const Duration(days: 2)),
  storeName: 'Aldi',
  quantity: 1,
  weight: '450 g',
  initialAmount: 450,
  currentAmount: almostEmpty ? 50 : 450,
  amountUnit: InventoryAmountUnit.gram,
);

/// "Hafermilch" in the shared household, nearly used up when [almostEmpty].
InventoryItem hafermilch({bool almostEmpty = false}) => InventoryItem.create(
  id: 'shared-hafermilch',
  name: 'Hafermilch',
  entryDate: DateTime.now().subtract(const Duration(days: 2)),
  storeName: 'Aldi',
  quantity: 1,
  weight: '1 l',
  initialAmount: 1000,
  currentAmount: almostEmpty ? 50 : 1000,
  amountUnit: InventoryAmountUnit.milliliter,
);

/// "Linsensuppe" in the own Vorrat, still in the pot when [inPot].
PreparedMeal linsensuppe({bool inPot = false}) => preparedMealTestData(
  id: 'own-meal',
  name: 'Linsensuppe',
).copyWith(inPot: inPot);

class _Items extends FakeInventoryItemRepository {
  new(super.items, {this.error});

  final Object? error;

  @override
  Stream<List<InventoryItem>> watchAll() =>
      error == null ? super.watchAll() : Stream.error(error!);
}

class _Meals extends FakePreparedMealRepository {
  new({super.meals, this.error});

  final Object? error;

  @override
  Stream<List<PreparedMeal>> watchAll() =>
      error == null ? super.watchAll() : Stream.error(error!);
}

/// The real member repository over the fake Firestore. With
/// [onlyOfflineCopy] its membership signal stays silent, as the real one
/// does while the missing entry comes from the device's offline copy.
class _Members extends HouseholdMemberRepository {
  new({
    required super.firestore,
    required super.keys,
    required super.currentUserId,
  });

  /// Whether the missing entry is seen only in the offline copy.
  bool onlyOfflineCopy = false;

  @override
  Stream<void> watchMembershipEnded(String householdId) => onlyOfflineCopy
      ? const Stream<void>.empty().asBroadcastStream()
      : super.watchMembershipEnded(householdId);
}

class _NoShareService extends SharedReceiptService {
  @override
  Future<void> build() async {}
}

/// What the Vorrat of the shared household does in a test.
enum SharedVorrat {
  /// It loads and shows "Hafermilch".
  loads,

  /// Every load fails like without a network.
  unavailable,

  /// Every load is refused for lack of access.
  denied,
}

/// The whole app (`YAMT`) with the household data over `fake_cloud_firestore`:
/// the user's profile names [sharedHouseholdId] as the shown household, the
/// member entry of the user exists there, and the Vorrat repositories of the
/// shared and the own household are in memory.
///
/// The membership ends for the server when [endMembership] deletes the
/// member entry, which the real `watchMembershipEnded` reports. The harness
/// keeps `householdKeySessionProvider` alive, the one that watches the
/// membership today.
class K16App {
  new _(this.container, this.router, this.firestore);

  /// Pumps the app with [page] as its only screen. With
  /// [endSeenOnlyInOfflineCopy] the membership signal sees an ended
  /// membership only in the device's offline copy. With [sealedMeals] the
  /// meals come through the real household key chain over the fake
  /// Firestore instead of the in-memory fakes. [more] come last.
  static Future<K16App> pump(
    WidgetTester tester,
    Widget page, {
    SharedVorrat shared = SharedVorrat.loads,
    bool mealInPot = false,
    bool skyrAlmostEmpty = false,
    bool endSeenOnlyInOfflineCopy = false,
    bool sealedMeals = false,
    AppPreferences? preferences,
    List<Override> more = const [],
    Widget Function(BuildContext)? otherScreen,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 1600);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    FlutterSecureStorage.setMockInitialValues(<String, String>{});

    final firestore = FakeFirebaseFirestore();
    final keys = HouseholdKeyRepository(firestore: firestore);
    final dataCipher = (
      uid: k16UserId,
      cipher: PayloadCipher(await PayloadCipher.newDataKey()),
    );
    final members = _Members(
      firestore: firestore,
      keys: keys,
      currentUserId: k16UserId,
    )..onlyOfflineCopy = endSeenOnlyInOfflineCopy;
    await firestore.doc('users/$k16UserId').set(<String, dynamic>{
      'uid': k16UserId,
      'householdId': sharedHouseholdId,
      'ownHouseholdId': ownHouseholdId,
    });
    for (final (household, uid) in [
      (sharedHouseholdId, 'admin'),
      (sharedHouseholdId, k16UserId),
      (ownHouseholdId, k16UserId),
    ]) {
      await firestore.doc('households/$household/members/$uid').set(
        <String, dynamic>{
          'uid': uid,
          'role': uid == 'admin' || household == ownHouseholdId
              ? 'admin'
              : 'member',
          'joined_at': Timestamp.fromDate(DateTime(2026)),
        },
      );
    }
    final key = await PayloadCipher.newDataKey();
    for (final household in [sharedHouseholdId, ownHouseholdId]) {
      await keys.saveKey(
        householdId: household,
        memberUid: k16UserId,
        householdKey: key,
        dataCipher: dataCipher.cipher,
      );
    }

    final error = switch (shared) {
      SharedVorrat.loads => null,
      SharedVorrat.unavailable => noNetwork(),
      SharedVorrat.denied => permissionDenied(),
    };
    final sharedItems = _Items([
      hafermilch(almostEmpty: skyrAlmostEmpty),
    ], error: error);
    final sharedMeals = _Meals(error: error);
    final ownItems = _Items([skyr(almostEmpty: skyrAlmostEmpty)]);
    final ownMeals = _Meals(meals: [linsensuppe(inPot: mealInPot)]);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(body: page),
        ),
        GoRoute(
          path: '/other',
          builder: (context, state) =>
              otherScreen?.call(context) ??
              const Scaffold(body: Text('Andere Seite')),
        ),
      ],
    );
    addTearDown(router.dispose);
    final settings = FakeCalorieSettingsRepository();
    addTearDown(settings.dispose);

    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        appRouterProvider.overrideWithValue(router),
        // Tests have no motion sensor.
        deviceForceProvider.overrideWithValue(const Stream.empty()),
        // The platform plugins of the app root have no test side.
        deviceOfflineProvider.overrideWith((ref) => Stream.value(false)),
        sharedReceiptServiceProvider.overrideWith(_NoShareService.new),
        appPreferencesProvider.overrideWithValue(
          preferences ?? MemoryAppPreferences(),
        ),
        calorieSettingsRepositoryProvider.overrideWithValue(settings),
        userProfileProvider.overrideWith(
          (ref) => firestore
              .doc('users/$k16UserId')
              .snapshots()
              .map(
                (snapshot) => decodeUserProfileDocument(
                  snapshot.data() ?? const <String, dynamic>{},
                  snapshot.id,
                ),
              ),
        ),
        householdDataOwnerUserIdProvider.overrideWith(
          (ref) => ref.watch(userProfileProvider).value?.householdId,
        ),
        ownHouseholdIdProvider.overrideWith(
          (ref) => ref.watch(userProfileProvider).value?.ownHouseholdId,
        ),
        userDataCipherProvider.overrideWithValue(dataCipher),
        householdKeyRepositoryProvider.overrideWithValue(keys),
        householdMemberRepositoryProvider.overrideWithValue(members),
        householdDataRepositoryProvider.overrideWithValue(
          HouseholdDataRepository(
            firestore: firestore,
            storage: FakeFirebaseStorage(),
          ),
        ),
        householdRepositoryProvider.overrideWithValue(
          HouseholdRepository(
            firestore: firestore,
            keys: keys,
            members: members,
            currentUserId: k16UserId,
            dataCipher: dataCipher,
          ),
        ),
        userDataKeyRepositoryProvider.overrideWithValue(
          UserDataKeyRepository(
            storage: const FlutterSecureStorage(),
            firestore: firestore,
            keyBackup: FakeKeyBackup(),
            files: null,
          ),
        ),
        // Only the data layer is faked: the app decides which household's
        // data the screens read.
        inventoryItemRepositoryProvider.overrideWith(
          (ref) => ref.watch(activeHouseholdIdProvider) == ownHouseholdId
              ? ownItems
              : sharedItems,
        ),
        if (sealedMeals)
          // The production meals repository, from the household key to the
          // data: only its data source is the fake Firestore.
          firebaseFirestoreProvider.overrideWithValue(firestore)
        else
          preparedMealRepositoryProvider.overrideWith(
            (ref) => ref.watch(activeHouseholdIdProvider) == ownHouseholdId
                ? ownMeals
                : sharedMeals,
          ),
        ...more,
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      householdKeySessionProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const YAMT()),
    );
    final app = K16App._(container, router, firestore);
    await app.settle(tester);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
    return app;
  }

  /// The container of the app.
  final ProviderContainer container;

  /// The router of the app.
  final GoRouter router;

  /// The fake Firestore with the households.
  final FakeFirebaseFirestore firestore;

  /// The household whose data the screens read now.
  String? get shownHousehold => container.read(activeHouseholdIdProvider);

  /// Lets the fake Firestore and the app work.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// The server ends my membership in the shared household, for example
  /// because the admin removed me.
  Future<void> endMembership(WidgetTester tester) async {
    await tester.runAsync(
      () => firestore
          .doc('households/$sharedHouseholdId/members/$k16UserId')
          .delete(),
    );
    await settle(tester);
  }

  /// I leave the shared household myself on this device.
  Future<void> leaveMyself(WidgetTester tester) async {
    await tester.runAsync(
      () => container
          .read(householdMembershipControllerProvider.notifier)
          .leaveHousehold(),
    );
    await settle(tester);
  }
}
