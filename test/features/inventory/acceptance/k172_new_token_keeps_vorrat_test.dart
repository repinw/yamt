import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/household/domain/household_key_state.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/failing_firestore.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_signed_in_user.dart';
import 'eat_dock_harness.dart';

// K172: a renewed sign-in keeps the Vorrat as it is; another account or
// household loads its own. Firebase sends a new `User` with every new sign-in
// token. The sign-in runs through the real profile.

class _User extends FakeSignedInUser {
  new(super.uid, {super.email, this.isAnonymous = false});

  @override
  final bool isAnonymous;
}

class _KeyWithoutHousehold extends HouseholdKeySession {
  @override
  Future<HouseholdKeyState> build() async => const HouseholdKeyUnavailable();
}

/// The Vorrat of [household]: one food that carries its name.
class _Items extends FakeInventoryItemRepository {
  new(this.household, this.onLoad)
    : super([
        if (household != null) stockFood('Food of $household', id: household),
      ]);

  final String? household;
  final void Function() onLoad;

  @override
  Stream<List<InventoryItem>> watchAll() {
    onLoad();
    return super.watchAll();
  }
}

class _Meals extends FakePreparedMealRepository {
  new(this.onLoad);

  final void Function() onLoad;

  @override
  Stream<List<PreparedMeal>> watchAll() {
    onLoad();
    return super.watchAll();
  }
}

void main() {
  late StreamController<User?> signIns;
  late FailingFirestore firestore;
  late ProviderContainer container;

  /// What loads or shows loading since the Vorrat was there.
  late Set<String> reloaded;

  /// The foods shown as loaded, one entry for each change.
  late List<List<String>> shown;

  Future<void> account(String uid, String household) =>
      firestore.collection('users').doc(uid).set({
        'uid': uid,
        'isAnonymous': false,
        'householdId': household,
        'ownHouseholdId': household,
      });

  Future<void> signIn(User? user) async {
    signIns.add(user);
    await pumpEventQueue();
  }

  /// "u1" is signed in and sees the Vorrat of "h1".
  Future<void> open({bool isAnonymous = false}) async {
    await signIn(_User('u1', isAnonymous: isAnonymous));
    expect(shown.last, ['Food of h1']);
    expect(container.read(preparedMealsProvider).isLoading, isFalse);
    reloaded.clear();
    shown.clear();
  }

  setUp(() async {
    signIns = StreamController<User?>();
    addTearDown(signIns.close);
    firestore = FailingFirestore();
    await account('u1', 'h1');
    await account('u2', 'h2');
    reloaded = {};
    shown = [];
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authStateChangesProvider.overrideWith((ref) => signIns.stream),
        firebaseFirestoreProvider.overrideWith((ref) => firestore),
        householdKeySessionProvider.overrideWith(_KeyWithoutHousehold.new),
        inventoryItemRepositoryProvider.overrideWith(
          (ref) => _Items(
            ref.watch(activeHouseholdIdProvider),
            () => reloaded.add('foods'),
          ),
        ),
        preparedMealRepositoryProvider.overrideWithValue(
          _Meals(() => reloaded.add('meals')),
        ),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(inventoryItemsProvider, (_, next) {
        if (next.isLoading) {
          reloaded.add('foods');
        } else {
          shown.add([for (final item in next.requireValue) item.name]);
        }
      })
      ..listen(preparedMealsProvider, (_, next) {
        if (next.isLoading) reloaded.add('meals');
      });
    await pumpEventQueue();
  });

  test('K172: a renewed sign-in loads nothing anew', () async {
    await open();

    await signIn(_User('u1'));
    await signIn(_User('u1'));

    expect(reloaded, isEmpty);
    expect(shown, isEmpty);
  });

  test('K172: a change in my stored profile loads nothing anew', () async {
    await open();

    await firestore.collection('users').doc('u1').update({'note': 'new'});
    await firestore.collection('users').doc('u1').update({
      'ownHouseholdId': 'h9',
    });
    await pumpEventQueue();

    expect(reloaded, isEmpty);
    expect(shown, isEmpty);
  });

  test('K172: signing out loads anew and leaves no food', () async {
    await open();

    await signIn(null);

    expect(reloaded, {'foods', 'meals'});
    expect(shown, isNotEmpty);
    expect(shown.expand((foods) => foods), isEmpty);
  });

  for (final signsOut in [true, false]) {
    test('K172: another account${signsOut ? ' after signing out' : ''} shows '
        'only its own food', () async {
      await open();

      if (signsOut) await signIn(null);
      reloaded.clear();
      await signIn(_User('u2'));

      expect(reloaded, {'foods', 'meals'});
      expect(shown.last, ['Food of h2']);
      expect(shown.expand((foods) => foods), isNot(contains('Food of h1')));
    });
  }

  test('K172: another account in the same household loads anew', () async {
    await account('u2', 'h1');
    await open();

    await signIn(_User('u2'));

    expect(reloaded, {'foods', 'meals'});
    expect(shown.last, ['Food of h1']);
  });

  test('K172: joining and leaving a household shows only its food', () async {
    await open();

    await firestore.collection('users').doc('u1').update({'householdId': 'h2'});
    await pumpEventQueue();

    expect(reloaded, {'foods', 'meals'});
    expect(shown.last, ['Food of h2']);
    expect(shown.expand((foods) => foods), isNot(contains('Food of h1')));

    reloaded.clear();
    shown.clear();
    await firestore.collection('users').doc('u1').update({'householdId': 'h1'});
    await pumpEventQueue();

    expect(reloaded, {'foods', 'meals'});
    expect(shown.last, ['Food of h1']);
    expect(shown.expand((foods) => foods), isNot(contains('Food of h2')));
  });

  test('K172: an anonymous account that becomes a lasting one loads '
      'anew', () async {
    await open(isAnonymous: true);

    await signIn(_User('u1'));

    expect(reloaded, {'foods', 'meals'});
    expect(shown.last, ['Food of h1']);
  });

  test('K172: a profile that could not be loaded at first still brings the '
      'Vorrat', () async {
    // The new address has to be stored, and the rules deny it.
    firestore.failure = permissionDenied();
    await signIn(_User('u1', email: 'u1@example.com'));
    expect(container.read(userProfileProvider).hasError, isTrue);
    firestore.failure = null;

    await signIn(_User('u1', email: 'u1@example.com'));

    expect(shown.last, ['Food of h1']);
  });
}
