import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/item_icon_choice_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';

import '../../helpers/hooked_fake_firestore.dart';

// ItemIconChoiceRepository (#967, G12): the choices of a household and of a
// user, each in one document of its own owner.

const _householdPath = 'households/h1/item_icon_choices/all';
const _userPath = 'users/u1/item_icon_choices/all';

Future<({HookedFakeFirestore firestore, ItemIconChoiceRepository repository})>
_open() async {
  final firestore = HookedFakeFirestore();
  final household = PayloadCipher(await PayloadCipher.newDataKey());
  final user = PayloadCipher(await PayloadCipher.newDataKey());
  return (
    firestore: firestore,
    repository: ItemIconChoiceRepository(
      firestore: firestore,
      household: (id: 'h1', cipher: household),
      user: (id: 'u1', cipher: user),
    ),
  );
}

/// What the repository reads now: the fake answers a new listener with the
/// state of a moment ago first, so this takes the last of what it delivers
/// within a short while.
Future<Map<String, String>> _read(
  ItemIconChoiceRepository repository, {
  required bool isPrivate,
}) async {
  var last = const <String, String>{};
  final read = repository.watchChoices(isPrivate: isPrivate).listen((choices) {
    last = choices;
  });
  await Future<void>.delayed(const Duration(milliseconds: 100));
  await read.cancel();
  return last;
}

void main() {
  test('two names saved one after the other both stay', () async {
    final (:firestore, :repository) = await _open();

    await repository.saveChoice('Olivenöl', 'oel', isPrivate: false);
    await repository.saveChoice(' Butter ', 'butter', isPrivate: false);

    expect(await _read(repository, isPrivate: false), {
      'olivenöl': 'oel',
      'butter': 'butter',
    });
    expect(
      (await firestore.doc(_householdPath).get()).data(),
      isNot(contains('choices')),
      reason: 'The stored document holds only the encrypted payload.',
    );
  });

  test('a later choice for the same name replaces the earlier one', () async {
    final (:repository, firestore: _) = await _open();

    await repository.saveChoice('Olivenöl', 'oel', isPrivate: false);
    await repository.saveChoice('olivenöl ', 'essig', isPrivate: false);

    expect(await _read(repository, isPrivate: false), {'olivenöl': 'essig'});
  });

  test('a save offline throws and stores nothing', () async {
    final (:firestore, :repository) = await _open();
    firestore.offline = true;

    await expectLater(
      repository.saveChoice('Olivenöl', 'oel', isPrivate: false),
      throwsA(isA<FirebaseException>()),
    );
    firestore.offline = false;

    expect((await firestore.doc(_householdPath).get()).exists, isFalse);
    expect(await _read(repository, isPrivate: false), isEmpty);
  });

  test('the private choice is in the document of the user, not in that of '
      'the household', () async {
    final (:firestore, :repository) = await _open();

    await repository.saveChoice('Deo', 'seife', isPrivate: true);

    expect((await firestore.doc(_userPath).get()).exists, isTrue);
    expect((await firestore.doc(_householdPath).get()).exists, isFalse);
    expect(await _read(repository, isPrivate: true), {'deo': 'seife'});
    expect(await _read(repository, isPrivate: false), isEmpty);
  });

  test('without an owner it holds no choices and a save throws', () async {
    final repository = ItemIconChoiceRepository(firestore: null);

    expect(await _read(repository, isPrivate: false), isEmpty);
    await expectLater(
      repository.saveChoice('Olivenöl', 'oel', isPrivate: false),
      throwsStateError,
    );
  });
}
