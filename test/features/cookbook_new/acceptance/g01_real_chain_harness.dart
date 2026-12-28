// The "Gekocht" page over the REAL household chain: authStateChanges and
// userProfile fed at their data sources, the real householdDataOwnerUserId,
// householdKeySession, householdCipher, householdDataScope and
// preparedMealRepository over a fake Firestore. Fakes sit only at the
// outermost data layer: FirebaseAuth, Firestore, the user's own data key,
// and a household key read that takes [G1RealChain.keyLoad].
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cryptography/cryptography.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/device/screen_wake_lock.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_repository.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_page.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/household/data/household_data_repository.dart';
import 'package:yamt/features/household/data/household_key_repository.dart';
import 'package:yamt/features/household/data/household_member_repository.dart';
import 'package:yamt/features/household/data/household_repository.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_firebase_storage.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_key_backup.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import 'g01_reread_harness.dart';

/// The one household of the user in this harness.
const g1Household = 'h1';

/// The signed-in user.
const g1Uid = 'u1';

/// An account of the user. A new object with the same uid is what Firebase
/// reports after a token refresh.
class G1User extends Fake implements User {
  /// Creates the account object.
  new({this.displayName});

  @override
  final String uid = g1Uid;

  @override
  final String? displayName;

  @override
  String? get email => null;

  @override
  bool get isAnonymous => false;
}

class _Auth extends Fake implements FirebaseAuth {
  final _changes = StreamController<User?>.broadcast();
  User _current = G1User();

  @override
  User? get currentUser => _current;

  @override
  Stream<User?> userChanges() async* {
    yield _current;
    yield* _changes.stream;
  }

  void emit(User user) {
    _current = user;
    _changes.add(user);
  }
}

class _Keys extends HouseholdKeyRepository {
  new({required super.firestore, required this.keyLoad});

  final Duration keyLoad;

  /// How often the household key was read.
  int reads = 0;

  @override
  Future<SecretKey?> loadKeyFromServer({
    required String householdId,
    required String memberUid,
    required PayloadCipher dataCipher,
  }) async {
    reads++;
    await Future<void>.delayed(keyLoad);
    return await super.loadKeyFromServer(
      householdId: householdId,
      memberUid: memberUid,
      dataCipher: dataCipher,
    );
  }
}

/// Whether the "Gekocht" page is open: in the tree AND its route still
/// active, so a page that is only fading out after a pop does not count.
bool g1PageIsOpen() {
  final pages = find.byType(CookedMealPage).evaluate();
  if (pages.length != 1) {
    return false;
  }
  return ModalRoute.of(pages.single)?.isActive ?? false;
}

/// The page over the real chain.
class G1RealChain {
  new _(this.container, this.router, this.firestore, this._auth, this._keys);

  /// Pumps the app, waits until the household key is ready, stores the pot
  /// meal and opens the "Gekocht" page on it.
  static Future<G1RealChain> open(
    WidgetTester tester, {
    Duration keyLoad = const Duration(milliseconds: 100),
  }) async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    final firestore = FakeFirebaseFirestore();
    final auth = _Auth();
    final keys = _Keys(firestore: firestore, keyLoad: keyLoad);
    final dataCipher = (
      uid: g1Uid,
      cipher: PayloadCipher(await PayloadCipher.newDataKey()),
    );
    await firestore.doc('users/$g1Uid').set(<String, dynamic>{
      'uid': g1Uid,
      'householdId': g1Household,
      'ownHouseholdId': g1Household,
      'isAnonymous': false,
    });
    await firestore.doc('households/$g1Household/members/$g1Uid').set(
      <String, dynamic>{
        'uid': g1Uid,
        'role': 'admin',
        'joined_at': Timestamp.fromDate(DateTime(2026)),
      },
    );
    await keys.saveKey(
      householdId: g1Household,
      memberUid: g1Uid,
      householdKey: await PayloadCipher.newDataKey(),
      dataCipher: dataCipher.cipher,
    );
    final members = HouseholdMemberRepository(
      firestore: firestore,
      keys: keys,
      currentUserId: g1Uid,
    );

    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        firebaseAuthProvider.overrideWithValue(auth),
        firebaseFirestoreProvider.overrideWithValue(firestore),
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
            currentUserId: g1Uid,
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
        preparedMealTemplateRepositoryProvider.overrideWithValue(
          FakePreparedMealTemplateRepository(),
        ),
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeInventoryItemRepository(const []),
        ),
        inventoryActivityEventRepositoryProvider.overrideWithValue(
          FakeActivityRepository(),
        ),
        inventoryActivityActorProvider.overrideWithValue(null),
        screenWakeLockProvider.overrideWithValue(
          ScreenWakeLock(toggle: ({required on}) async {}),
        ),
      ],
    );
    addTearDown(container.dispose);
    final keepKey = container.listen(householdKeySessionProvider, (_, _) {});
    addTearDown(keepKey.close);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('start-page')),
        ),
        GoRoute(
          path: '/cooked',
          builder: (_, _) => const CookedMealPage(mealId: 'pot-1'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    final chain = G1RealChain._(container, router, firestore, auth, keys);
    await chain.frames(tester, 20);
    final saved = await tester.runAsync(
      () => container.read(preparedMealRepositoryProvider).save(g1Pot()),
    );
    expect(saved, isTrue, reason: 'the pot meal is stored');
    final utensilSaved = await tester.runAsync(
      () => container.read(kitchenUtensilRepositoryProvider).save(g1Utensil),
    );
    expect(utensilSaved, isTrue, reason: 'the Behälter is stored');
    unawaited(router.push<void>('/cooked'));
    await chain.frames(tester, 20);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
    return chain;
  }

  /// The container of the app.
  final ProviderContainer container;

  /// The router of the app.
  final GoRouter router;

  /// The fake Firestore.
  final FakeFirebaseFirestore firestore;
  final _Auth _auth;
  final _Keys _keys;

  /// How often the household key was read since the page opened. A test that
  /// expects a reload checks that this grew.
  int get keyReads => _keys.reads;

  /// Firebase reports a new account object of the same user.
  void newUserObject({String? displayName}) =>
      _auth.emit(G1User(displayName: displayName));

  /// Lets the fake services work for [count] frames of 20 ms, calling
  /// [each] after every frame.
  Future<void> frames(
    WidgetTester tester,
    int count, {
    void Function(int frame)? each,
  }) async {
    for (var i = 0; i < count; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
      each?.call(i);
    }
  }
}
