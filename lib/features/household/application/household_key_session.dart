import 'dart:async';
import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:cryptography/cryptography.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/recovery_key.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/data/user_data_key_repository.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/household/application/household_key_resolver.dart';
import 'package:yamt/features/household/application/household_membership_end.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/household/data/household_data_repository.dart';
import 'package:yamt/features/household/data/household_key_repository.dart';
import 'package:yamt/features/household/data/household_member_repository.dart';
import 'package:yamt/features/household/data/household_repository.dart';
import 'package:yamt/features/household/domain/household_exceptions.dart';
import 'package:yamt/features/household/domain/household_key_state.dart';

part 'household_key_session.g.dart';

const _logName = 'HouseholdKeySession';

/// How often a session that waits for the server asks again while it is used.
/// A network without internet counts as online, so no change of the
/// connectivity says when the server answers.
const _serverRetryInterval = Duration(seconds: 30);

/// Resolves the household key of the active household.
///
/// The [HouseholdKeyResolver] says which key the user has and what happens
/// when it is lost.
///
/// Without network the key in the phone's copy opens the household. Such a
/// session, and one that failed, asks the server again once there is network,
/// without a tap, and changes only when it has something new to say.
@riverpod
class HouseholdKeySession extends _$HouseholdKeySession {
  /// Whether the key is ready from the phone's copy and the server has not
  /// been asked yet.
  bool _isUnconfirmed = false;

  @override
  Future<HouseholdKeyState> build() async {
    // A rebuild hands `ref` to the next build. This build checks its own ref,
    // so that it stops once it is replaced.
    final buildRef = ref;
    _isUnconfirmed = false;
    final dataCipher = ref.watch(userDataCipherProvider);
    final keys = ref.watch(householdKeyRepositoryProvider);
    final members = ref.watch(householdMemberRepositoryProvider);
    final households = ref.watch(householdRepositoryProvider);
    final data = ref.watch(householdDataRepositoryProvider);
    final userKeys = ref.watch(userDataKeyRepositoryProvider);
    final householdId = ref.watch(activeHouseholdIdProvider);
    final ownHouseholdFuture = ref.watch(
      userProfileProvider.selectAsync(
        (profile) => profile == null ? null : (id: profile.ownHouseholdId),
      ),
    );
    if (dataCipher == null ||
        keys == null ||
        members == null ||
        households == null ||
        data == null ||
        userKeys == null) {
      return const HouseholdKeyUnavailable();
    }

    final ownHousehold = await ownHouseholdFuture;
    if (!buildRef.mounted || ownHousehold == null) {
      return const HouseholdKeyUnavailable();
    }
    // The household that the arrived profile shows may not have reached this
    // build yet. Watching it again lets the next build take over, so that the
    // session never settles without a household in between.
    final shownHouseholdId = ref.watch(activeHouseholdIdProvider);
    if (!buildRef.mounted || shownHouseholdId != householdId) {
      return const HouseholdKeyUnavailable();
    }
    final ownHouseholdId = ownHousehold.id;
    if (ownHouseholdId != null && householdId != null) {
      leaveHouseholdWhenMembershipEnds(
        ref,
        members,
        households,
        householdId: householdId,
        ownHouseholdId: ownHouseholdId,
      );
    }
    final resolver = HouseholdKeyResolver(
      keys: keys,
      members: members,
      data: data,
      households: households,
      userKeys: userKeys,
      dataCipher: dataCipher,
    );

    bool isCurrent() => buildRef.mounted;

    Future<HouseholdKeyState> load() async {
      final (:state, :isConfirmed) = await resolver.load(
        isCurrent,
        ownHouseholdId: ownHouseholdId,
        householdId: householdId,
      );
      if (buildRef.mounted) _isUnconfirmed = !isConfirmed;
      return state;
    }

    Future<void> askAgain() async {
      if (state.hasError) {
        final next = await load();
        if (buildRef.mounted && next is! HouseholdKeyUnavailable) {
          state = AsyncData(next);
        }
        return;
      }
      final shown = state.value;
      if (shown is! HouseholdKeyReady) return;
      final next = await resolver.decideOnServer(isCurrent, shown.householdId);
      if (!buildRef.mounted || next is HouseholdKeyUnavailable) return;
      final isSame = await _isSameKey(shown, next);
      if (!buildRef.mounted) return;
      _isUnconfirmed = false;
      // A state with the same key would still rebuild every list.
      if (!isSame) state = AsyncData(next);
    }

    try {
      final loaded = await load();
      if (buildRef.mounted && _isUnconfirmed) {
        _askAgainOnceOnline(buildRef, askAgain);
      }
      return loaded;
    } on Object {
      if (buildRef.mounted) _askAgainOnceOnline(buildRef, askAgain);
      rethrow;
    }
  }

  /// Opens the household key that another member left with the unlock
  /// [code] and stores it for the user again.
  ///
  /// Throws [InvalidHouseholdRestoreCodeException] for a wrong code.
  Future<void> restoreKey(String code) async {
    final current = state.value;
    final dataCipher = ref.read(userDataCipherProvider);
    final keys = ref.read(householdKeyRepositoryProvider);
    if (current is! HouseholdKeyRestoreRequired ||
        dataCipher == null ||
        keys == null) {
      throw const HouseholdKeyUnavailableException();
    }

    final RecoveryKey parsedCode;
    try {
      parsedCode = RecoveryKey.parse(code);
    } on FormatException {
      throw const InvalidHouseholdRestoreCodeException();
    }
    final householdId = current.householdId;
    final householdKey = await keys.loadRestoredKey(
      householdId: householdId,
      memberUid: dataCipher.uid,
      code: parsedCode,
    );
    await keys.saveKey(
      householdId: householdId,
      memberUid: dataCipher.uid,
      householdKey: householdKey,
      dataCipher: dataCipher.cipher,
    );
    await keys.deleteKeyRestore(
      householdId: householdId,
      memberUid: dataCipher.uid,
    );
    if (!ref.mounted) return;
    ref.invalidateSelf();
    await future;
  }

  /// Runs [askAgain] when the device gets a connection back, and from time to
  /// time, while the session has failed or is not confirmed by the server.
  /// The state stays as it is meanwhile, so nothing shows loading.
  void _askAgainOnceOnline(Ref buildRef, Future<void> Function() askAgain) {
    var isRunning = false;
    Timer? timer;

    Future<void> run() async {
      // While the session loads, its build or Riverpod's own tries ask.
      if (isRunning || !buildRef.mounted || state.isLoading) return;
      if (!state.hasError && !_isUnconfirmed) return;
      isRunning = true;
      try {
        await askAgain();
      } on Object catch (error, stackTrace) {
        log(
          'Failed to ask for the household key again.',
          name: _logName,
          error: error,
          stackTrace: stackTrace,
        );
      } finally {
        isRunning = false;
      }
      if (buildRef.mounted && !state.hasError && !_isUnconfirmed) {
        timer?.cancel();
      }
    }

    timer = Timer.periodic(_serverRetryInterval, (_) => unawaited(run()));
    buildRef
      ..onDispose(() => timer?.cancel())
      ..listen(deviceOfflineProvider, (previous, next) {
        if (previous?.value == true && next.value == false) unawaited(run());
      });
  }

  Future<bool> _isSameKey(
    HouseholdKeyReady shown,
    HouseholdKeyState other,
  ) async {
    return other is HouseholdKeyReady &&
        other.householdId == shown.householdId &&
        const ListEquality<int>().equals(
          await other.key.extractBytes(),
          await shown.key.extractBytes(),
        );
  }
}

/// The household whose data the user sees and the cipher for it.
typedef HouseholdCipher = ({
  String householdId,
  SecretKey key,
  PayloadCipher cipher,
});

/// The cipher for the active household, or `null` while the household key
/// is not ready.
@riverpod
HouseholdCipher? householdCipher(Ref ref) {
  final session = ref.watch(householdKeySessionProvider);
  // A failed load keeps the earlier key, maybe of another household, as value.
  final state = session.isLoading || session.hasError ? null : session.value;
  return state is HouseholdKeyReady
      ? (
          householdId: state.householdId,
          key: state.key,
          cipher: PayloadCipher(state.key),
        )
      : null;
}
