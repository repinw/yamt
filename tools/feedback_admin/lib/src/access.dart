import 'package:firebase_auth/firebase_auth.dart';

/// What the visitor of the page may see (W1).
enum Access {
  /// Nobody is signed in.
  signedOut,

  /// Signed in without the admin claim.
  denied,

  /// Signed in with the admin claim.
  granted,
}

/// Knows who visits the page.
abstract interface class AccessGate {
  /// The access now and after every sign-in or sign-out.
  Stream<Access> watch();

  /// Opens the sign-in.
  Future<void> signIn();

  /// Signs out.
  Future<void> signOut();
}

/// Reads the access from the claims of the signed-in Google account.
class FirebaseAccessGate implements AccessGate {
  /// Creates the gate on [_auth].
  const new(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<Access> watch() => _auth.authStateChanges().asyncMap((user) async {
    if (user == null) return Access.signedOut;
    // A fresh token, so a claim that was just given counts at once.
    final token = await user.getIdTokenResult(true);
    return token.claims?['admin'] == true ? Access.granted : Access.denied;
  });

  @override
  Future<void> signIn() => _auth.signInWithPopup(GoogleAuthProvider());

  @override
  Future<void> signOut() => _auth.signOut();
}
