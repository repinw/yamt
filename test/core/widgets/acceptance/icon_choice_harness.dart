// Shared setup of the tests of "Icon ändern" (core widgets G11, G12, G8, #967).
//
// One household on one fake Firestore with the REAL repositories on top of it
// (the app's providers read the household key and Firestore as in the real
// app; only the data layer below and the icon server are faked). A phone is a
// `ProviderContainer` plus the real route tree; a second member is a second
// phone over the same Firestore and the same household key. The tests look at
// what the user sees, never at how the choice is stored.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:cloud_firestore/cloud_firestore.dart'
    show FirebaseFirestore, Timestamp;
import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/item_icon_choice_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/provider/firebase_storage_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/router/app_route_definitions.dart';
import 'package:yamt/core/router/app_route_observer.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_repository.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/household/data/household_key_repository.dart';
import 'package:yamt/features/household/data/item_icon_choice_repository_provider.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/auth_user_data_key_session.dart';
import '../../../helpers/fake_firebase_storage.dart';
import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/fake_key_backup.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../helpers/hooked_fake_firestore.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../../helpers/memory_app_preferences.dart';

export '../../../helpers/fake_item_icon_server.dart';
export '../../../helpers/hooked_fake_firestore.dart';
export '../../../helpers/item_icon_finders.dart';

/// The key repository that answers late while the world holds the key.
class _SlowKeys extends HouseholdKeyRepository {
  new(FirebaseFirestore firestore, this._gate) : super(firestore: firestore);

  final Future<void>? Function() _gate;

  @override
  Future<SecretKey?> loadKeyFromServer({
    required String householdId,
    required String memberUid,
    required PayloadCipher dataCipher,
  }) async {
    await _gate();
    return await super.loadKeyFromServer(
      householdId: householdId,
      memberUid: memberUid,
      dataCipher: dataCipher,
    );
  }
}

/// The fixed "now" of these tests.
final DateTime iconNow = DateTime.utc(2026, 12, 22, 12);

const _householdId = 'household-1';

/// The household: the fake Firestore, the key and the icon server, shared by
/// every phone.
class IconWorld {
  new _(this.firestore, this.key, this.server);

  /// Opens a household. Every test calls it first.
  static Future<IconWorld> open(
    WidgetTester tester, {
    FakeItemIconServer? server,
  }) async {
    final key = await _real(
      tester,
      'create the household key',
      PayloadCipher.newDataKey,
    );
    final world = IconWorld._(
      HookedFakeFirestore(),
      key,
      server ?? FakeItemIconServer(),
    );
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    // The page shows both lists (a shared household starts on its own list).
    await world.preferences.setString('shopping_list_scope_v1', 'both');
    await _real(tester, 'write the household members', () async {
      await world.firestore.doc('households/$_householdId').set({
        'created_at': Timestamp.fromDate(DateTime(2026)),
      });
      final keys = HouseholdKeyRepository(firestore: world.firestore);
      for (final uid in ['user-1', 'user-2']) {
        await world.firestore.doc('users/$uid').set({
          'uid': uid,
          'householdId': _householdId,
          'ownHouseholdId': _householdId,
        });
        // The household key, wrapped with the data key of the member, as the
        // real key session finds it.
        await keys.saveKey(
          householdId: _householdId,
          memberUid: uid,
          householdKey: key,
          dataCipher: testUserDataCipher.cipher,
        );
        await world.firestore.doc('households/$_householdId/members/$uid').set({
          'uid': uid,
          'role': uid == 'user-1' ? 'admin' : 'member',
          'joined_at': Timestamp.fromDate(DateTime(2026)),
        });
      }
    });
    return world;
  }

  /// The fake Firestore, with hooks for offline and counting.
  final HookedFakeFirestore firestore;

  /// The household key.
  final SecretKey key;

  /// The icon server; the only one any phone reaches.
  final FakeItemIconServer server;

  /// The settings of the phones (a restart keeps them).
  final MemoryAppPreferences preferences = MemoryAppPreferences();

  /// Lets the diary show its food list in the view [mode] (`bars` is
  /// "Balken", `list` is "Liste"); call it before [start].
  Future<void> showFoodListAs(String mode) => preferences.setString(
    'diary_dashboard_layout_v1:user-1',
    jsonEncode(
      DiaryDashboardLayout(
        tiles: [
          DiaryTilePlacement(
            id: DiaryTileIds.entries,
            size: DiaryTileSize.wide,
            mode: mode,
          ),
        ],
        hidden: const [],
      ).toJson(),
    ),
  );

  /// While set, no phone gets its household key: the key session waits.
  Completer<void>? keyGate;

  /// From now on a phone that starts waits for the household key until
  /// [releaseKey]; the data layer answers late, as on a slow network.
  void holdKey() => keyGate = Completer<void>();

  /// Lets the phones that wait get the household key.
  void releaseKey() {
    keyGate?.complete();
    keyGate = null;
  }

  /// The navigator of the phone on screen.
  late GlobalKey<NavigatorState> navigatorKey;

  /// The container of the phone on screen.
  late ProviderContainer container;

  /// The router of the phone on screen.
  late GoRouter router;

  /// The overrides of the phone of the member [uid], for a test that builds
  /// its own app around this household (the real app root).
  List<Override> overridesFor(String uid, {bool withAuth = true}) =>
      _overrides(uid, withAuth: withAuth);

  List<Override> _overrides(String uid, {bool withAuth = true}) => [
    firebaseFirestoreProvider.overrideWith((ref) => firestore),
    firebaseStorageProvider.overrideWith((ref) => FakeFirebaseStorage()),
    householdKeyRepositoryProvider.overrideWithValue(
      _SlowKeys(firestore, () => keyGate?.future),
    ),
    userDataKeyRepositoryProvider.overrideWithValue(
      UserDataKeyRepository(
        storage: const FlutterSecureStorage(),
        firestore: firestore,
        keyBackup: FakeKeyBackup(),
        files: null,
      ),
    ),
    if (withAuth) ...[
      authStateChangesProvider.overrideWith(
        (ref) => Stream.value(FakeSignedInUser(uid)),
      ),
      firebaseAuthProvider.overrideWithValue(
        FakeSignedInAuth(FakeSignedInUser(uid)),
      ),
    ],
    userDataKeySessionProvider.overrideWith(AuthUserDataKeySession.new),
    iconServerOverride(server),
    appUpdateStatusProvider.overrideWith(
      (ref) => Stream.value(const AppUpToDate()),
    ),
    appPreferencesProvider.overrideWithValue(preferences),
    clockProvider.overrideWithValue(() => iconNow),
  ];

  /// Puts data into the household through the real repositories.
  Future<void> seed(
    WidgetTester tester, {
    List<ShoppingListItem> shopping = const [],
    List<InventoryItem> vorrat = const [],
    List<PreparedMeal> recipes = const [],
    List<CalorieEntry> diary = const [],
  }) async {
    // The container is made in real time, too: one made in the test's fake
    // time never gets the microtasks that its providers wait for.
    final temp = await _real(
      tester,
      'open the seeding container',
      () async => ProviderContainer(overrides: _overrides('user-1')),
    );
    await _real(
      tester,
      'read the signed-in user',
      () => temp.listen(authStateChangesProvider.future, (_, _) {}).read(),
    );
    await _real(
      tester,
      'read the household key',
      () => temp.listen(householdKeySessionProvider.future, (_, _) {}).read(),
    );
    await _real(
      tester,
      'read the data key session',
      () => temp.listen(userDataKeySessionProvider.future, (_, _) {}).read(),
    );
    final cipher = temp.listen(householdCipherProvider, (_, _) {});
    await _real(tester, 'wait for the household key', () async {
      for (var i = 0; i < 60 && cipher.read() == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (cipher.read() == null) {
        throw TestFailure(
          'The household key never became ready (the key session says '
          '"${temp.read(householdKeySessionProvider)}"; profile '
          '${temp.read(userProfileProvider)}; data key '
          '${temp.read(userDataCipherProvider)?.uid}), so the household '
          'repositories cannot be used.',
        );
      }
    });
    if (shopping.isNotEmpty) {
      await _real(
        tester,
        'save the shopping list',
        () => temp.read(shoppingListRepositoryProvider).saveAll(shopping),
      );
    }
    if (vorrat.isNotEmpty) {
      await _real(
        tester,
        'append the Vorrat',
        () => temp.read(inventoryItemRepositoryProvider).appendAll(vorrat),
      );
    }
    for (final recipe in recipes) {
      await _real(
        tester,
        'save the recipe',
        () => temp.read(preparedMealTemplateRepositoryProvider).save(recipe),
      );
    }
    for (final entry in diary) {
      await _real(
        tester,
        'save the diary entry',
        () => temp.read(calorieLogRepositoryProvider).saveEntry(entry),
      );
    }
    temp.dispose();
  }

  /// Starts a phone of the member [uid] at [location]. Starting again is a
  /// restart of the app, or another member's phone.
  Future<void> start(
    WidgetTester tester, {
    String location = AppRoutes.homeShopping,
    String uid = 'user-1',
    List<Override> extraOverrides = const [],
  }) async {
    tester.view
      ..physicalSize = const Size(1200, 2600)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.path,
    );
    navigatorKey = GlobalKey<NavigatorState>();
    final observer = RouteObserver<ModalRoute<void>>();
    container = ProviderContainer(
      overrides: [
        ..._overrides(uid),
        ...extraOverrides,
        navigatorKeyProvider.overrideWithValue(navigatorKey),
        appRouteObserverProvider.overrideWithValue(observer),
        appRouterProvider.overrideWith(
          (ref) => GoRouter(
            navigatorKey: navigatorKey,
            observers: [observer],
            initialLocation: location,
            routes: buildAppRoutes(ref),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    // As lib/app.dart does: the app hands the choices of the household and
    // the user to the icons before the first list is read.
    container.listen<ItemIconChoiceRepository>(
      itemIconChoiceRepositoryProvider,
      (_, repository) =>
          container.read(itemIconsProvider.notifier).useChoices(repository),
      fireImmediately: true,
    );
    router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        key: UniqueKey(),
        container: container,
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await settle(tester);
  }

  /// Stores the household choice (or, with [isPrivate], the private one of
  /// `user-1`) of [icon] for [name] before any phone starts.
  Future<void> seedChoice(
    WidgetTester tester,
    String name,
    String icon, {
    bool isPrivate = false,
  }) => _real(
    tester,
    'save the choice',
    () => ItemIconChoiceRepository(
      firestore: firestore,
      household: (id: _householdId, cipher: PayloadCipher(key)),
      user: (id: 'user-1', cipher: testUserDataCipher.cipher),
    ).saveChoice(name, icon, isPrivate: isPrivate),
  );

  /// Goes to [location] on the phone on screen.
  Future<void> goTo(WidgetTester tester, String location) async {
    router.go(location);
    await settle(tester);
  }

  /// The Vorrat as another member's phone reads it now.
  Future<List<InventoryItem>> storedVorrat(WidgetTester tester) async {
    final store = FirestoreInventoryItemStore(
      firestore: firestore,
      cipher: PayloadCipher(key),
    );
    final documents = await _real(
      tester,
      'read the stored Vorrat',
      () => store.readAll(householdId: _householdId),
    );
    return [
      for (final document in documents)
        InventoryItem.fromJson({...document.data, 'id': document.id}),
    ];
  }
}

/// Runs [body] in real time ([WidgetTester.runAsync]) and ends it after
/// [limit] with a failed test, naming [what]: a call that never answers (a
/// future that nobody completes) must not hang the test run, and the test
/// timeout does not reach into `runAsync`.
Future<T> _real<T>(
  WidgetTester tester,
  String what,
  Future<T> Function() body, {
  Duration limit = const Duration(seconds: 10),
}) async {
  final result = await tester.runAsync<Object?>(
    () => body()
        .then<Object?>((value) => value)
        .timeout(
          limit,
          onTimeout: () => throw TestFailure('No answer in $limit: $what.'),
        ),
  );
  return result as T;
}

/// Lets the fake Firestore (it answers after a real moment), the streams and
/// the animations finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await _real(
      tester,
      'wait a real moment',
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Ends the 10 s clean-up timer of the image cache and a pending "no answer
/// in time" of the fake server, so that no timer outlives the test.
Future<void> drain(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(minutes: 11));
}

// ----------------------------------------------------------------------
// What the tests look at.

/// The picture with the screen reader name "Icon ändern".
Finder get changePicture => find.bySemanticsLabel('Icon ändern');

/// The sheet "Icon ändern", found by its question.
Finder get iconSheet => find.ancestor(
  of: find.text('Welches Icon passt?'),
  matching: find.byType(BottomSheet),
);

/// The "Fertig" of the icon sheet (the details sheet below has its own).
Finder get iconSheetDone =>
    find.descendant(of: iconSheet, matching: find.text('Fertig'));

/// The tile of [icon] in the grid of the sheet (the header, above the grid,
/// may show the same drawing: the grid comes last).
Finder tileInSheet(String icon) => iconIn(iconSheet, icon).last;

/// Whether any drawing in the sheet is framed.
bool anyFramed(WidgetTester tester) => [
  for (final element in anyIconIn(iconSheet).evaluate())
    tester
            .getSemantics(find.byWidget(element.widget))
            .getSemanticsData()
            .flagsCollection
            .isSelected ==
        Tristate.isTrue,
].contains(true);

/// Whether the tile of [icon] in the sheet is framed: its semantics are
/// `selected`.
bool isFramed(WidgetTester tester, String icon) =>
    tester
        .getSemantics(tileInSheet(icon))
        .getSemanticsData()
        .flagsCollection
        .isSelected ==
    Tristate.isTrue;

/// Every text in the sheet, to see that an error line joined them.
List<String> textsInSheet(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: iconSheet, matching: find.byType(Text)),
  ))
    text.data ?? text.textSpan?.toPlainText() ?? '',
];

/// Taps the tile of [icon] in the sheet, and then "Fertig" when [done].
Future<void> choose(
  WidgetTester tester,
  String icon, {
  bool done = true,
}) async {
  expect(
    iconIn(iconSheet, icon),
    findsWidgets,
    reason: 'The sheet "Icon ändern" shows the icon "$icon".',
  );
  await tester.ensureVisible(tileInSheet(icon));
  await tester.tap(tileInSheet(icon));
  await settle(tester);
  if (done) {
    final fertig = iconSheetDone;
    expect(fertig, findsOneWidget, reason: 'The sheet: "Fertig".');
    await tester.tap(fertig);
    await settle(tester);
  }
}
