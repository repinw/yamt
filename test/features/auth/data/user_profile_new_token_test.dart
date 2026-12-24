import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';

import '../../../helpers/failing_firestore.dart';

class _MockUser extends Mock implements User;

// Firebase sends a new `User` object with every new sign-in token. The
// household must not blink away for that (K53: lists read empty, the cooking
// page said "gone").
void main() {
  User user({String uid = 'u1', String name = 'Ada'}) {
    final user = _MockUser();
    when(() => user.uid).thenReturn(uid);
    when(() => user.isAnonymous).thenReturn(false);
    when(() => user.email).thenReturn('$uid@example.com');
    when(() => user.displayName).thenReturn(name);
    return user;
  }

  late StreamController<User?> events;
  late FailingFirestore firestore;
  late ProviderContainer container;
  late List<String?> seen;

  Future<void> account(String uid, String household) =>
      firestore.collection('users').doc(uid).set({
        'uid': uid,
        'isAnonymous': false,
        'householdId': household,
        'ownHouseholdId': household,
      });

  Future<void> send(User? next) async {
    events.add(next);
    await pumpEventQueue();
  }

  // Without Riverpod's own retries, as after the last of them.
  void open(FirebaseFirestore store) {
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authStateChangesProvider.overrideWith((ref) => events.stream),
        firebaseFirestoreProvider.overrideWith((ref) => store),
      ],
    );
    addTearDown(container.dispose);
    seen = [];
    container.listen(
      householdDataOwnerUserIdProvider,
      (_, next) => seen.add(next),
    );
  }

  setUp(() async {
    events = StreamController<User?>.broadcast();
    addTearDown(events.close);
    firestore = FailingFirestore();
    await account('u1', 'h1');
    await account('u2', 'h2');
    open(firestore);
  });

  test('a new User of the same account keeps the household', () async {
    await send(user());
    await send(user());
    await send(user());

    expect(seen, ['h1']);
  });

  test('a new User loads the profile again after a failed load', () async {
    // The rules deny the profile right after sign-in.
    firestore.failure = permissionDenied();
    await send(user());
    expect(container.read(userProfileProvider).hasError, isTrue);
    firestore.failure = null;

    await send(user());

    expect(seen.last, 'h1');
  });

  test('a changed name still reaches the profile', () async {
    await send(user());

    await send(user(name: 'Grace'));

    final stored = await firestore.collection('users').doc('u1').get();
    expect(stored.data()!['displayName'], 'Grace');
    expect(seen.last, 'h1');
  });

  test(
    'signing out and in with another account switches the household',
    () async {
      await send(user());
      await send(null);
      await send(user(uid: 'u2'));

      expect(seen.where((id) => id != null), ['h1', 'h2']);
      expect(seen.last, 'h2');
    },
  );
}
