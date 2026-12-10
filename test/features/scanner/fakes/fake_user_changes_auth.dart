import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_signed_in_user.dart';

/// A Firebase auth whose `userChanges()` stream works: [signIn] and
/// [signOut] change [currentUser] and tell the stream.
class FakeUserChangesAuth extends Fake implements FirebaseAuth {
  /// Starts signed in as [uid], or signed out when it is null.
  new(String? uid) {
    if (uid != null) _user = FakeSignedInUser(uid);
  }

  User? _user;
  final _changes = StreamController<User?>.broadcast();

  @override
  User? get currentUser => _user;

  @override
  Stream<User?> userChanges() async* {
    yield _user;
    yield* _changes.stream;
  }

  /// Signs in as [uid].
  void signIn(String uid) {
    _user = FakeSignedInUser(uid);
    _changes.add(_user);
  }

  /// Signs out.
  @override
  Future<void> signOut() async {
    _user = null;
    _changes.add(null);
  }
}
