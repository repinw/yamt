import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_repository.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/auth/data/user_profile_dto.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/household/data/household_data_repository.dart';
import 'package:yamt/features/household/data/household_key_repository.dart';
import 'package:yamt/features/household/data/household_member_repository.dart';
import 'package:yamt/features/household/data/household_repository.dart';
import 'package:yamt/features/household/domain/household_key_state.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/fake_connectivity.dart';
import '../../../helpers/fake_firebase_storage.dart';
import '../../../helpers/fake_key_backup.dart';
import '../../../helpers/offline_phone_firestore.dart';

// Harness of the criteria OS1 to OS10 (lib/features/household/CRITERIA.md) at
// the level of the household key session. The session, its repositories and
// the Vorrat repository are the real ones, over `OfflinePhoneFirestore`: a
// phone with a server and its own cache. "The app closed and opened again"
// is a new `ProviderContainer` over the same phone.
//
// Time is fake: [OfflineStartWorld.elapse] moves it. Riverpod's own tries
// (10 tries, about 38 seconds) are not switched off.

/// The signed-in user.
const me = 'me';

/// The other member of the shared household.
const anna = 'anna';

/// What the criteria call "the household": the own one, shown at the start.
const home = 'home';

/// How the phone has no network, as the criteria name it.
enum NoNetwork {
  /// Flight mode: the device reports no connection.
  flight,

  /// Connected, but the server does not answer. The real SDK gives up after
  /// about ten seconds.
  hanging,
}

/// "Skyr", 300 g, in the Vorrat.
InventoryItem skyr() => InventoryItem.create(
  id: 'skyr',
  name: 'Skyr',
  entryDate: DateTime(2026, 12),
  storeName: 'Aldi',
  quantity: 1,
  weight: '300 g',
  initialAmount: 300,
  currentAmount: 300,
  amountUnit: InventoryAmountUnit.gram,
);

/// "Brot", added by another member.
InventoryItem brot() => InventoryItem.create(
  id: 'brot',
  name: 'Brot',
  entryDate: DateTime(2026, 12),
  storeName: 'Aldi',
  quantity: 1,
  weight: '500 g',
  initialAmount: 500,
  currentAmount: 500,
  amountUnit: InventoryAmountUnit.gram,
);

/// What the session or a list shows, as one word.
String sessionLabel(AsyncValue<HouseholdKeyState> value) {
  if (value.isLoading) {
    return value.hasValue ? 'refreshing' : 'loading';
  }
  if (value.hasError) {
    return 'error';
  }
  return switch (value.value) {
    HouseholdKeyReady() => 'ready',
    HouseholdKeyRestoreRequired() => 'restore',
    HouseholdKeyUnavailable() => 'unavailable',
    null => 'loading',
  };
}

/// One run of the app: a container over the phone.
class OfflineStartApp {
  new _(this.container);

  /// The container of this run.
  final ProviderContainer container;

  /// Every state of the session, one after the other.
  final List<String> sessionHistory = [];

  /// Whether the household cipher existed, at every change of it.
  final List<bool> cipherHistory = [];

  /// The session now.
  String get session =>
      sessionLabel(container.read(householdKeySessionProvider));

  /// Whether the session is ready.
  bool get isReady => session == 'ready';

  /// Whether the household cipher was there once and went away again: lists
  /// that read through it would then have gone blank or to loading.
  bool get cipherWentAway {
    final first = cipherHistory.indexOf(true);
    return first >= 0 && cipherHistory.skip(first).contains(false);
  }

  bool _closed = false;

  /// "The app is closed."
  void close() {
    if (_closed) return;
    _closed = true;
    container.dispose();
  }
}

/// The phone, its server, and the means to open the app on it.
class OfflineStartWorld {
  new _(this.phone, this.connectivity, this.dataCipher, this.householdKey);

  /// Creates a phone that is online and has an empty cache. The server is
  /// empty: seed it with the `server...` methods.
  static Future<OfflineStartWorld> create() async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    final world = OfflineStartWorld._(
      OfflinePhoneFirestore(),
      FakeConnectivity(),
      (uid: me, cipher: PayloadCipher(await PayloadCipher.newDataKey())),
      await PayloadCipher.newDataKey(),
    );
    addTearDown(world.connectivity.dispose);
    return world;
  }

  /// The phone with its server and its cache.
  final OfflinePhoneFirestore phone;

  /// The connectivity plugin of the device.
  final FakeConnectivity connectivity;

  /// My data key.
  final UserDataCipher dataCipher;

  /// The key of every household in this world.
  final SecretKey householdKey;

  final List<OfflineStartApp> _apps = [];

  /// The server as a string, to see that nothing changed on it. The fake
  /// database shows a document that was only read as an empty node; those
  /// are left out, so a document that holds no field is left out too. A test
  /// that must see such a document asks [serverDoc].
  String get serverDump =>
      jsonEncode(_withoutEmptyNodes(jsonDecode(phone.server.dump())));

  Object? _withoutEmptyNodes(Object? node) {
    if (node is! Map<String, dynamic>) return node;
    return <String, Object?>{
      for (final entry in node.entries)
        if (_withoutEmptyNodes(entry.value) case final kept?
            when kept is! Map || kept.isNotEmpty)
          entry.key: kept,
    };
  }

  /// Copies the document at [path] from the server into the phone's cache,
  /// as a read of an earlier run did.
  Future<void> cacheCopyOfServer(String path) async {
    final data = await serverDoc(path);
    await phone.cache.doc(path).set(data!);
  }

  /// Seeds my profile on the server: it shows [shown] and owns [own].
  Future<void> serverProfile({String shown = home, String own = home}) =>
      phone.server.doc('users/$me').set(_profile(shown, own));

  /// Seeds my profile in the phone's cache only.
  Future<void> cachedProfile({String shown = home, String own = home}) =>
      phone.cache.doc('users/$me').set(_profile(shown, own));

  Map<String, dynamic> _profile(String shown, String own) => <String, dynamic>{
    'uid': me,
    'householdId': shown,
    'ownHouseholdId': own,
  };

  /// Seeds a member of [household] on the server.
  Future<void> serverMember(String uid, {String household = home}) =>
      phone.server.doc('households/$household/members/$uid').set(_member(uid));

  /// Seeds a member of [household] in the phone's cache only.
  Future<void> cachedMember(String uid, {String household = home}) =>
      phone.cache.doc('households/$household/members/$uid').set(_member(uid));

  Map<String, dynamic> _member(String uid) => <String, dynamic>{
    'uid': uid,
    'role': uid == anna ? 'member' : 'admin',
    'joined_at': Timestamp.fromDate(DateTime(2026, uid == anna ? 2 : 1)),
  };

  /// Seeds the key entry of [uid] on the server.
  Future<void> serverKey(String uid, {String household = home}) async {
    final cipher = uid == me
        ? dataCipher.cipher
        : PayloadCipher(await PayloadCipher.newDataKey());
    await HouseholdKeyRepository(firestore: phone.server).saveKey(
      householdId: household,
      memberUid: uid,
      householdKey: householdKey,
      dataCipher: cipher,
    );
  }

  /// Seeds the restore request of [uid] on the server; with [released] a
  /// member has answered it with the unlock code that is returned.
  Future<String?> serverRestoreRequest(
    String uid, {
    String household = home,
    bool released = false,
  }) async {
    final keys = HouseholdKeyRepository(firestore: phone.server);
    if (released) {
      final code = await keys.saveRestoreCode(
        householdId: household,
        memberUid: uid,
        householdKey: householdKey,
      );
      return code.formatted;
    }
    await keys.requestKeyRestore(householdId: household, memberUid: uid);
    return null;
  }

  /// Seeds my restore request in the phone's cache only.
  Future<void> cachedRestoreRequest({String household = home}) => phone.cache
      .doc('households/$household/key_restores/$me')
      .set(<String, dynamic>{});

  /// Seeds "Skyr" in the Vorrat of [household] on the server.
  Future<void> serverSkyr({String household = home}) =>
      serverItem(skyr(), household: household);

  /// Seeds [item] in the Vorrat of [household] on the server.
  Future<void> serverItem(InventoryItem item, {String household = home}) async {
    final repository = FirestoreInventoryItemRepository(
      household: (
        householdId: household,
        store: FirestoreInventoryItemStore(
          firestore: phone.server,
          cipher: PayloadCipher(householdKey),
        ),
      ),
      sessionShutdownSignal: SessionShutdownSignal(),
    );
    await repository.save(item);
  }

  /// The phone reads [path] now, online: it learns that the document is
  /// missing. Call it before the server gets the document.
  Future<void> learnMissing(String path) async {
    expect(phone.isOnline, isTrue);
    expect((await phone.doc(path).get()).exists, isFalse);
  }

  /// Sets the phone and the device to [network]; the server is unreachable.
  void goOffline(NoNetwork network) {
    switch (network) {
      case NoNetwork.flight:
        phone.mode = OfflinePhoneMode.failing;
        connectivity.goOffline();
      case NoNetwork.hanging:
        phone
          ..mode = OfflinePhoneMode.hanging
          ..hangingGivesUpAfter = const Duration(seconds: 10);
    }
  }

  /// The network comes back: the server answers and the device says so.
  Future<void> networkReturns(WidgetTester tester) async {
    await tester.runAsync(phone.goOnline);
    connectivity.goOnline();
  }

  /// Opens the app: a new container over the phone, listening to the session.
  /// The device is offline at the start when [deviceOffline].
  Future<OfflineStartApp> open({
    bool deviceOffline = false,
    List<Override> more = const [],
  }) async {
    if (deviceOffline) connectivity.goOffline();
    final keys = HouseholdKeyRepository(firestore: phone);
    final members = HouseholdMemberRepository(
      firestore: phone,
      keys: keys,
      currentUserId: me,
    );
    final container = ProviderContainer(
      overrides: <Override>[
        connectivityProvider.overrideWithValue(connectivity),
        firebaseFirestoreProvider.overrideWithValue(phone),
        userProfileProvider.overrideWith(
          (ref) => phone
              .doc('users/$me')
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
            firestore: phone,
            storage: FakeFirebaseStorage(),
          ),
        ),
        householdRepositoryProvider.overrideWithValue(
          HouseholdRepository(
            firestore: phone,
            keys: keys,
            members: members,
            currentUserId: me,
            dataCipher: dataCipher,
          ),
        ),
        userDataKeyRepositoryProvider.overrideWithValue(
          UserDataKeyRepository(
            storage: const FlutterSecureStorage(),
            firestore: phone,
            keyBackup: FakeKeyBackup(),
            files: null,
          ),
        ),
        ...more,
      ],
    );
    final app = OfflineStartApp._(container);
    _apps.add(app);
    addTearDown(app.close);
    final sessionListener = container.listen(householdKeySessionProvider, (
      _,
      next,
    ) {
      final label = sessionLabel(next);
      if (app.sessionHistory.lastOrNull != label) {
        app.sessionHistory.add(label);
      }
    }, fireImmediately: true);
    addTearDown(sessionListener.close);
    final cipherListener = container.listen(householdCipherProvider, (_, next) {
      app.cipherHistory.add(next != null);
    }, fireImmediately: true);
    addTearDown(cipherListener.close);
    return app;
  }

  /// "The app is closed and opened again": [open] after the last run closed.
  Future<OfflineStartApp> restart({
    bool deviceOffline = false,
    List<Override> more = const [],
  }) async {
    for (final app in _apps) {
      app.close();
    }
    _apps.clear();
    return await open(deviceOffline: deviceOffline, more: more);
  }

  /// The first run: online, the session gets ready, and the Vorrat is read
  /// once, so that the phone's cache holds what a phone holds that has been
  /// used. The app is closed after it.
  Future<void> firstRunOnline(WidgetTester tester) async {
    final app = await open();
    await elapse(tester, const Duration(seconds: 5));
    expect(app.session, 'ready', reason: 'the first run is online');
    expect(await readVorrat(tester, app), contains('Skyr'));
    app.close();
    _apps.clear();
  }

  /// Moves the fake time by [duration], letting the fake databases work.
  Future<void> elapse(WidgetTester tester, Duration duration) async {
    var left = duration;
    while (left > Duration.zero) {
      final step = left > const Duration(seconds: 1)
          ? const Duration(seconds: 1)
          : left;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1)),
      );
      await tester.pump(step);
      left -= step;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1)),
    );
    await tester.pump();
  }

  /// Moves the fake time until [done] holds, at most [limit]. Returns how long
  /// it took, or `null` when [done] never held.
  Future<Duration?> elapseUntil(
    WidgetTester tester,
    bool Function() done, {
    required Duration limit,
  }) async {
    var passed = Duration.zero;
    while (!done()) {
      if (passed >= limit) return null;
      await elapse(tester, const Duration(seconds: 1));
      passed += const Duration(seconds: 1);
    }
    return passed;
  }

  /// The names in the Vorrat as the app reads them now, or `null` when no
  /// answer comes within [limit].
  Future<List<String>?> readVorrat(
    WidgetTester tester,
    OfflineStartApp app, {
    Duration limit = const Duration(seconds: 15),
  }) async {
    List<String>? names;
    Object? failure;
    unawaited(
      app.container
          .read(inventoryItemRepositoryProvider)
          .watchAll()
          .first
          .then(
            (items) => names = [for (final item in items) item.name],
            onError: (Object error) => failure = error,
          ),
    );
    await elapseUntil(
      tester,
      () => names != null || failure != null,
      limit: limit,
    );
    return names;
  }

  /// The ids that the server holds in the Vorrat of [household].
  Future<List<String>> serverVorratIds({String household = home}) async {
    final documents = await phone.server
        .collection('households/$household/inventory_items')
        .get();
    return [for (final document in documents.docs) document.id];
  }

  /// The document at [path] on the server, or `null` when it is missing.
  Future<Map<String, dynamic>?> serverDoc(String path) async =>
      (await phone.server.doc(path).get()).data();

  /// How long a recovery may take after the network is back: the device says
  /// so in flight mode; on a connected network nothing says it, so the app
  /// has to find out itself.
  Duration recoveryLimit(NoNetwork network) => switch (network) {
    NoNetwork.flight => const Duration(seconds: 20),
    NoNetwork.hanging => const Duration(minutes: 3),
  };

  /// The bytes of the household key that the ready session holds.
  Future<List<int>?> readyKeyBytes(OfflineStartApp app) async {
    final state = app.container.read(householdKeySessionProvider).value;
    return state is HouseholdKeyReady ? await state.key.extractBytes() : null;
  }

  /// The bytes of the household key of this world.
  Future<List<int>> get householdKeyBytes => householdKey.extractBytes();

  /// Sets the flag "the fresh start of the household part is pending".
  Future<void> freshStartPending() => UserDataKeyRepository(
    storage: const FlutterSecureStorage(),
    firestore: phone,
    keyBackup: FakeKeyBackup(),
    files: null,
  ).saveFreshStartPending(me, pending: true);
}
