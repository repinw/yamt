import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';

import '../../../helpers/memory_app_preferences.dart';

// The preference that remembers the household whose choices were deleted.
const _deletedFor = 'shopping_shelf_choices_deleted_for';

// Rules that let everything be read but refuse every write and delete.
const _noDeleteRules = '''
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read;
    }
  }
}
''';

Future<HouseholdCipher> _cipher(String householdId) async {
  final key = await PayloadCipher.newDataKey();
  return (householdId: householdId, key: key, cipher: PayloadCipher(key));
}

DocumentReference<Map<String, dynamic>> _choices(
  FirebaseFirestore firestore,
  String householdId,
) => firestore
    .collection('households')
    .doc(householdId)
    .collection('shopping_shelf_choices')
    .doc('all');

Future<void> _store(FirebaseFirestore firestore, String householdId) =>
    _choices(firestore, householdId).set({'milch': 'chilled'});

Future<bool> _exists(FirebaseFirestore firestore, String householdId) async =>
    (await _choices(firestore, householdId).get()).exists;

void main() {
  test(
    'deletes the stored choices of the household and remembers it',
    () async {
      final firestore = FakeFirebaseFirestore();
      await _store(firestore, 'h1');
      final preferences = MemoryAppPreferences();
      final repository = ShoppingShelfChoiceRepository(
        firestore: firestore,
        householdCipher: await _cipher('h1'),
      );

      await repository.deleteStoredChoices(preferences);

      expect(await _exists(firestore, 'h1'), isFalse);
      expect(await preferences.getString(_deletedFor), 'h1');
    },
  );

  test('deletes once per household: a document that comes back later stays, '
      'and no second delete is sent', () async {
    final firestore = FakeFirebaseFirestore();
    await _store(firestore, 'h1');
    final preferences = MemoryAppPreferences();
    final repository = ShoppingShelfChoiceRepository(
      firestore: firestore,
      householdCipher: await _cipher('h1'),
    );
    await repository.deleteStoredChoices(preferences);
    await _store(firestore, 'h1');

    await repository.deleteStoredChoices(preferences);

    expect(await _exists(firestore, 'h1'), isTrue, reason: 'not deleted twice');
  });

  test('another household on the same phone is deleted too', () async {
    final firestore = FakeFirebaseFirestore();
    await _store(firestore, 'h1');
    await _store(firestore, 'h2');
    final preferences = MemoryAppPreferences();
    await ShoppingShelfChoiceRepository(
      firestore: firestore,
      householdCipher: await _cipher('h1'),
    ).deleteStoredChoices(preferences);

    await ShoppingShelfChoiceRepository(
      firestore: firestore,
      householdCipher: await _cipher('h2'),
    ).deleteStoredChoices(preferences);

    expect(await _exists(firestore, 'h2'), isFalse);
    expect(await preferences.getString(_deletedFor), 'h2');
  });

  test('a household without stored choices is done at once', () async {
    final firestore = FakeFirebaseFirestore();
    final preferences = MemoryAppPreferences();
    final repository = ShoppingShelfChoiceRepository(
      firestore: firestore,
      householdCipher: await _cipher('h1'),
    );

    await repository.deleteStoredChoices(preferences);

    expect(await preferences.getString(_deletedFor), 'h1');
  });

  test(
    'a delete that failed throws, is not remembered and is tried again',
    () async {
      final refusing = FakeFirebaseFirestore(securityRules: _noDeleteRules);
      final preferences = MemoryAppPreferences();
      final failing = ShoppingShelfChoiceRepository(
        firestore: refusing,
        householdCipher: await _cipher('h1'),
      );

      await expectLater(
        failing.deleteStoredChoices(preferences),
        throwsException,
      );
      expect(await preferences.getString(_deletedFor), isNull);

      // The second try, on a store that allows the delete.
      final allowing = FakeFirebaseFirestore();
      await _store(allowing, 'h1');
      await ShoppingShelfChoiceRepository(
        firestore: allowing,
        householdCipher: await _cipher('h1'),
      ).deleteStoredChoices(preferences);

      expect(await _exists(allowing, 'h1'), isFalse);
      expect(await preferences.getString(_deletedFor), 'h1');
    },
  );

  test(
    'without a household key it throws a StateError and deletes nothing',
    () async {
      final firestore = FakeFirebaseFirestore();
      await _store(firestore, 'h1');
      final preferences = MemoryAppPreferences();
      final repository = ShoppingShelfChoiceRepository(
        firestore: firestore,
        householdCipher: null,
      );

      await expectLater(
        repository.deleteStoredChoices(preferences),
        throwsStateError,
      );
      expect(await _exists(firestore, 'h1'), isTrue);
      expect(await preferences.getString(_deletedFor), isNull);
    },
  );

  test(
    'without Firestore it throws a StateError and remembers nothing',
    () async {
      final preferences = MemoryAppPreferences();
      final repository = ShoppingShelfChoiceRepository(
        firestore: null,
        householdCipher: await _cipher('h1'),
      );

      await expectLater(
        repository.deleteStoredChoices(preferences),
        throwsStateError,
      );
      expect(await preferences.getString(_deletedFor), isNull);
    },
  );

  test('nobody signed in (no Firestore and no household) throws a '
      'StateError', () async {
    final repository = ShoppingShelfChoiceRepository(
      firestore: null,
      householdCipher: null,
    );

    await expectLater(
      repository.deleteStoredChoices(MemoryAppPreferences()),
      throwsStateError,
    );
  });
}
