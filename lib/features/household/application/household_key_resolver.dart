import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:cryptography/cryptography.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/features/auth/data/user_data_key_repository.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/household/data/household_data_repository.dart';
import 'package:yamt/features/household/data/household_key_repository.dart';
import 'package:yamt/features/household/data/household_member_repository.dart';
import 'package:yamt/features/household/data/household_repository.dart';
import 'package:yamt/features/household/domain/household_key_state.dart';

const _logName = 'HouseholdKeyResolver';

/// The state of the household key, and whether the server said so. A key that
/// only the phone's copy knows is not confirmed: the server is asked later.
typedef ResolvedHouseholdKey = ({HouseholdKeyState state, bool isConfirmed});

/// Finds out which household key the user has, and cleans up when the key is
/// lost. A helper of the household key session.
///
/// Every member holds the household key wrapped with their own data key. A
/// member who started fresh lost that entry: with other members left, they
/// ask them for the key; alone, the household data is wiped and a new key
/// follows.
///
/// The phone's copy may answer which key to use. Whatever deletes, creates or
/// replaces something rests on the server's answers only: without them it
/// throws before anything is written.
///
/// Each call gets `isCurrent`: whether the session build that asks still
/// stands. Once a newer build replaced it, nothing more is written, as the
/// newer one may have created a new key meanwhile.
class HouseholdKeyResolver {
  /// Creates the resolver.
  const new({
    required this._keys,
    required this._members,
    required this._data,
    required this._households,
    required this._userKeys,
    required this._dataCipher,
  });

  final HouseholdKeyRepository _keys;
  final HouseholdMemberRepository _members;
  final HouseholdDataRepository _data;
  final HouseholdRepository _households;
  final UserDataKeyRepository _userKeys;
  final UserDataCipher _dataCipher;

  /// The key of the household that the profile shows, [householdId], to open
  /// the app with.
  ///
  /// Creates the own household while the profile names none, and finishes a
  /// pending fresh start first.
  Future<ResolvedHouseholdKey> load(
    bool Function() isCurrent, {
    required String? ownHouseholdId,
    required String? householdId,
  }) async {
    const unavailable = (state: HouseholdKeyUnavailable(), isConfirmed: true);
    if (ownHouseholdId == null) {
      // The profile then names the new household and builds the session again.
      await _households.createOwnHousehold();
      return unavailable;
    }
    if (householdId == null) {
      return unavailable;
    }
    final uid = _dataCipher.uid;
    if (await _userKeys.loadFreshStartPending(uid)) {
      for (final id in <String>{ownHouseholdId, householdId}) {
        if (!isCurrent()) return unavailable;
        await _cleanUpAfterFreshStart(isCurrent, id);
      }
      if (!isCurrent()) return unavailable;
      await _userKeys.saveFreshStartPending(uid, pending: false);
    }
    return await _open(isCurrent, householdId);
  }

  /// Without the server, a key in the phone's copy opens the household. It
  /// counts as confirmed only when the server gave both answers.
  Future<ResolvedHouseholdKey> _open(
    bool Function() isCurrent,
    String householdId,
  ) async {
    final uid = _dataCipher.uid;
    try {
      if (!await _keys.loadKeyRestoreRequested(
        householdId: householdId,
        memberUid: uid,
      )) {
        final key = await _keys.loadKeyFromServer(
          householdId: householdId,
          memberUid: uid,
          dataCipher: _dataCipher.cipher,
        );
        if (key != null) {
          return (
            state: HouseholdKeyReady(householdId: householdId, key: key),
            isConfirmed: true,
          );
        }
      }
    } on FirebaseException catch (error, stackTrace) {
      // No server: unknown, neither requested nor missing.
      if (error.code != 'unavailable') rethrow;
      log(
        'No server answer about the key of $householdId.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      final key = await _keys.loadKey(
        householdId: householdId,
        memberUid: uid,
        dataCipher: _dataCipher.cipher,
      );
      if (key != null) {
        return (
          state: HouseholdKeyReady(householdId: householdId, key: key),
          isConfirmed: false,
        );
      }
    }
    return (
      state: await decideOnServer(isCurrent, householdId),
      isConfirmed: true,
    );
  }

  /// The state of [householdId] as the server has it. It may ask the other
  /// members for the key, create one, or wipe the household.
  ///
  /// A user who waits for the key while nobody else is left to hand it
  /// back starts over: the data is wiped and a new key follows.
  Future<HouseholdKeyState> decideOnServer(
    bool Function() isCurrent,
    String householdId,
  ) async {
    final uid = _dataCipher.uid;
    if (await _keys.loadKeyRestoreRequested(
      householdId: householdId,
      memberUid: uid,
    )) {
      if (await _members.loadHasOtherMembers(householdId)) {
        return HouseholdKeyRestoreRequired(householdId: householdId);
      }
      if (!isCurrent()) return const HouseholdKeyUnavailable();
      await _data.wipeHouseholdData(householdId);
      if (!isCurrent()) return const HouseholdKeyUnavailable();
      await _keys.deleteKey(householdId: householdId, memberUid: uid);
      if (!isCurrent()) return const HouseholdKeyUnavailable();
      await _keys.deleteKeyRestore(householdId: householdId, memberUid: uid);
      if (!isCurrent()) return const HouseholdKeyUnavailable();
    }
    var key = await _keys.loadKeyFromServer(
      householdId: householdId,
      memberUid: uid,
      dataCipher: _dataCipher.cipher,
    );
    if (key == null) {
      final hasOtherMembers = await _members.loadHasOtherMembers(householdId);
      if (!isCurrent()) return const HouseholdKeyUnavailable();
      if (hasOtherMembers) {
        await _keys.requestKeyRestore(householdId: householdId, memberUid: uid);
        return HouseholdKeyRestoreRequired(householdId: householdId);
      }
      key = await _createKey(householdId);
    }
    return HouseholdKeyReady(householdId: householdId, key: key);
  }

  /// Removes the key entry that the lost data key wrapped. Other members
  /// still hold the key, so the data stays and the user asks them for it.
  /// Alone, nobody can open the data any more, so it is deleted.
  Future<void> _cleanUpAfterFreshStart(
    bool Function() isCurrent,
    String householdId,
  ) async {
    final uid = _dataCipher.uid;
    final hasOtherMembers = await _members.loadHasOtherMembers(householdId);
    // A request left by an earlier try may hold a released key: it stays.
    final isAlreadyRequested =
        hasOtherMembers &&
        await _keys.loadKeyRestoreRequested(
          householdId: householdId,
          memberUid: uid,
        );
    if (!isCurrent()) return;
    await _keys.deleteKey(householdId: householdId, memberUid: uid);
    if (!isCurrent()) return;
    if (!hasOtherMembers) {
      await _data.wipeHouseholdData(householdId);
    } else if (!isAlreadyRequested) {
      await _keys.requestKeyRestore(householdId: householdId, memberUid: uid);
    }
  }

  Future<SecretKey> _createKey(String householdId) async {
    final newKey = await PayloadCipher.newDataKey();
    final created = await _keys.saveKey(
      householdId: householdId,
      memberUid: _dataCipher.uid,
      householdKey: newKey,
      dataCipher: _dataCipher.cipher,
      onlyIfMissing: true,
    );
    if (created) {
      return newKey;
    }
    final stored = await _keys.loadKey(
      householdId: householdId,
      memberUid: _dataCipher.uid,
      dataCipher: _dataCipher.cipher,
    );
    if (stored == null) {
      throw StateError('Household key of $householdId could not be created.');
    }
    return stored;
  }
}
