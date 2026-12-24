import 'dart:async';
import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/user_profile_dto.dart';
import 'package:yamt/features/auth/domain/user_profile.dart';

part 'auth_service.g.dart';

const _usersCollection = 'users';

/// Firebase auth.
@Riverpod(keepAlive: true)
FirebaseAuth firebaseAuth(Ref ref) {
  return FirebaseAuth.instance;
}

/// Auth state changes.
@Riverpod(keepAlive: true)
Stream<User?> authStateChanges(Ref ref) {
  return ref.watch(firebaseAuthProvider).userChanges();
}

/// The fields of a [User] that the profile holds.
typedef _Account = ({
  String uid,
  String? email,
  String? displayName,
  bool isAnonymous,
});

/// User profile.
@Riverpod(keepAlive: true)
Stream<UserProfile?> userProfile(Ref ref) {
  // Firebase sends a new `User` with every new sign-in token. Only a change of
  // the account loads the profile again: while it loads, no household is known
  // and every list reads empty.
  final user = ref.watch(
    authStateChangesProvider.select((auth) {
      final current = auth.asData?.value;
      return current == null
          ? null
          : (
              uid: current.uid,
              email: current.email,
              displayName: current.displayName,
              isAnonymous: current.isAnonymous,
            );
    }),
  );
  final firestore = ref.watch(firebaseFirestoreProvider);
  if (user == null || firestore == null) {
    return Stream<UserProfile?>.value(null);
  }

  // A failed load (permission denied right after sign-in) would stay for good:
  // the next `User` loads again, while a loaded profile stays.
  var failed = false;
  ref.listen(authStateChangesProvider, (_, _) {
    if (failed) ref.invalidateSelf();
  });

  final document = firestore.collection(_usersCollection).doc(user.uid);
  return document
      .snapshots()
      .asyncMap((snapshot) async {
        final profile = await _syncUserProfile(document, snapshot, user);
        failed = false;
        return profile;
      })
      .handleError((Object error, StackTrace stackTrace) {
        failed = true;
        Error.throwWithStackTrace(error, stackTrace);
      });
}

/// Keeps the account fields of the profile in line with [user].
///
/// Writes only the fields that the account owns. The household fields belong
/// to the household feature, which switches them in transactions.
Future<UserProfile> _syncUserProfile(
  DocumentReference<Map<String, dynamic>> document,
  DocumentSnapshot<Map<String, dynamic>> snapshot,
  _Account user,
) async {
  final storedProfile = decodeUserProfileDocument(
    snapshot.data() ?? const <String, dynamic>{},
    snapshot.id,
  );
  final syncedProfile = storedProfile.copyWith(
    uid: user.uid,
    email: normalizeOptionalUserProfileValue(user.email),
    displayName: normalizeOptionalUserProfileValue(user.displayName),
    isAnonymous: user.isAnonymous,
  );
  // Temporary migration, added in 3.4.1: profiles saved without uid or
  // isAnonymous are written once. It stays until the tolerant profile decoder
  // in user_profile_dto.dart goes, because a strict decoder needs both fields
  // in every profile.
  final data = snapshot.data();
  final hasAccountFields =
      data != null &&
      data.containsKey('uid') &&
      data.containsKey('isAnonymous');
  if (hasAccountFields && storedProfile == syncedProfile) {
    return storedProfile;
  }

  final write = document.set(<String, dynamic>{
    'uid': syncedProfile.uid,
    'email': syncedProfile.email,
    'displayName': syncedProfile.displayName,
    'isAnonymous': syncedProfile.isAnonymous,
  }, SetOptions(merge: true));
  if (data == null || storedProfile != syncedProfile) {
    await write;
    return syncedProfile;
  }
  // Only the migration writes: the stored profile did not change, so it
  // must not wait for the server, for example offline.
  unawaited(
    write.catchError(
      (Object error, StackTrace stackTrace) => log(
        'Failed to add the account fields to the profile.',
        name: 'AuthService',
        error: error,
        stackTrace: stackTrace,
      ),
    ),
  );
  return syncedProfile;
}
