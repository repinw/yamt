import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/features/auth/data/user_data_key_repository.dart';
import 'package:yamt/features/household/application/household_key_resolver.dart';
import 'package:yamt/features/household/data/household_data_repository.dart';
import 'package:yamt/features/household/data/household_key_repository.dart';
import 'package:yamt/features/household/data/household_member_repository.dart';
import 'package:yamt/features/household/data/household_repository.dart';
import 'package:yamt/features/household/domain/household_key_state.dart';

import '../../../helpers/fake_firebase_storage.dart';
import '../../../helpers/fake_key_backup.dart';
import '../../../helpers/offline_phone_firestore.dart';
import '../acceptance/offline_start_harness.dart';

const _keyPath = 'households/$home/keys/$me';
const _restorePath = 'households/$home/key_restores/$me';

/// The network goes away right before the members are read.
class _NetworkLostBeforeMembers extends HouseholdMemberRepository {
  new(this._phone, HouseholdKeyRepository keys)
    : super(firestore: _phone, keys: keys, currentUserId: me);

  final OfflinePhoneFirestore _phone;

  @override
  Future<bool> loadHasOtherMembers(String householdId) {
    _phone.mode = OfflinePhoneMode.failing;
    return super.loadHasOtherMembers(householdId);
  }
}

UserDataKeyRepository _userKeys(OfflineStartWorld world) =>
    UserDataKeyRepository(
      storage: const FlutterSecureStorage(),
      firestore: world.phone,
      keyBackup: FakeKeyBackup(),
      files: null,
    );

/// Anna shares the household on the server; the phone's copy knows only me.
Future<OfflineStartWorld> _world() async {
  final world = await OfflineStartWorld.create();
  await world.serverMember(me);
  await world.serverMember(anna);
  await world.serverKey(anna);
  await world.serverSkyr();
  await world.cachedMember(me);
  return world;
}

/// The network goes away right before the key entry is read.
class _NetworkLostBeforeKey extends HouseholdKeyRepository {
  new(this._phone) : super(firestore: _phone);

  final OfflinePhoneFirestore _phone;

  @override
  Future<SecretKey?> loadKeyFromServer({
    required String householdId,
    required String memberUid,
    required PayloadCipher dataCipher,
  }) {
    _phone.mode = OfflinePhoneMode.failing;
    return super.loadKeyFromServer(
      householdId: householdId,
      memberUid: memberUid,
      dataCipher: dataCipher,
    );
  }
}

/// Another build of the session takes over while the data is wiped.
class _ReplacedDuringWipe extends HouseholdDataRepository {
  new(OfflinePhoneFirestore phone, this._onWiped)
    : super(firestore: phone, storage: FakeFirebaseStorage());

  final void Function() _onWiped;

  @override
  Future<void> wipeHouseholdData(String householdId) async {
    await super.wipeHouseholdData(householdId);
    _onWiped();
  }
}

HouseholdKeyResolver _resolver(
  OfflineStartWorld world, {
  HouseholdKeyRepository? keys,
  HouseholdMemberRepository? members,
  HouseholdDataRepository? data,
}) {
  final usedKeys = keys ?? HouseholdKeyRepository(firestore: world.phone);
  final usedMembers =
      members ??
      HouseholdMemberRepository(
        firestore: world.phone,
        keys: usedKeys,
        currentUserId: me,
      );
  return HouseholdKeyResolver(
    keys: usedKeys,
    members: usedMembers,
    data:
        data ??
        HouseholdDataRepository(
          firestore: world.phone,
          storage: FakeFirebaseStorage(),
        ),
    households: HouseholdRepository(
      firestore: world.phone,
      keys: usedKeys,
      members: usedMembers,
      currentUserId: me,
      dataCipher: world.dataCipher,
    ),
    userKeys: _userKeys(world),
    dataCipher: world.dataCipher,
  );
}

/// Asks for the key while the network goes away before the member list, and
/// expects that nothing was written or queued.
Future<void> _expectNothingWritten(OfflineStartWorld world) async {
  final before = world.serverDump;
  final hadRequest = await world.serverDoc(_restorePath) != null;
  final resolver = _resolver(
    world,
    members: _NetworkLostBeforeMembers(
      world.phone,
      HouseholdKeyRepository(firestore: world.phone),
    ),
  );

  await expectLater(
    resolver.load(() => true, ownHouseholdId: home, householdId: home),
    throwsA(
      isA<FirebaseException>().having((e) => e.code, 'code', 'unavailable'),
    ),
  );

  expect(world.phone.mode, OfflinePhoneMode.failing);
  expect(world.phone.queuedWrites, isEmpty);
  expect(world.serverDump, before);
  expect(await world.serverDoc(_restorePath) != null, hadRequest);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a restore request alone deletes neither data nor key nor request '
      'while the members are unknown', () async {
    final world = await _world();
    await world.serverKey(me);
    await world.serverRestoreRequest(me);

    await _expectNothingWritten(world);

    expect(await world.serverDoc(_keyPath), isNotNull);
  });

  test('a fresh start deletes nothing and stays pending while the members '
      'are unknown', () async {
    final world = await _world();
    await world.serverKey(me);
    await world.freshStartPending();

    await _expectNothingWritten(world);

    expect(await world.serverDoc(_keyPath), isNotNull);
    expect(await _userKeys(world).loadFreshStartPending(me), isTrue);
  });

  test('a missing key is neither created nor asked for while the members '
      'are unknown', () async {
    final world = await _world();

    await _expectNothingWritten(world);

    expect(await world.serverDoc(_keyPath), isNull);
  });

  test('a key from the cache is not confirmed when the network goes away '
      'after the answer about the restore request', () async {
    final world = await _world();
    await world.serverKey(me);
    await world.cacheCopyOfServer(_keyPath);

    final resolved = await _resolver(
      world,
      keys: _NetworkLostBeforeKey(world.phone),
    ).load(() => true, ownHouseholdId: home, householdId: home);

    expect(resolved.state, isA<HouseholdKeyReady>());
    expect(resolved.isConfirmed, isFalse);
  });

  test('a replaced build deletes no key after its wipe: the newer build may '
      'have created it', () async {
    final world = await OfflineStartWorld.create();
    await world.serverMember(me);
    await world.serverKey(me);
    await world.serverRestoreRequest(me);
    var isCurrent = true;

    final resolved = await _resolver(
      world,
      data: _ReplacedDuringWipe(world.phone, () => isCurrent = false),
    ).load(() => isCurrent, ownHouseholdId: home, householdId: home);

    expect(resolved.state, isA<HouseholdKeyUnavailable>());
    expect(await world.serverDoc(_keyPath), isNotNull);
    expect(await world.serverDoc(_restorePath), isNotNull);
  });
}
