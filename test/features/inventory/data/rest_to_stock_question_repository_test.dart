import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/inventory/data/rest_to_stock_question_repository.dart';

const _path = 'users/user-1/inventory_settings/rest_question';

void main() {
  late UserDataCipher signedIn;

  setUpAll(() async {
    signedIn = (
      uid: 'user-1',
      cipher: PayloadCipher(await PayloadCipher.newDataKey()),
    );
  });

  RestToStockQuestionRepository repositoryFor(FirebaseFirestore firestore) =>
      RestToStockQuestionRepository(firestore: firestore, dataCipher: signedIn);

  test('saves the choice and watches it back', () async {
    final repository = repositoryFor(FakeFirebaseFirestore());

    await repository.saveEnabled(enabled: false);
    await pumpEventQueue();

    expect(await repository.watchEnabled().first, isFalse);
    expect(await repository.loadEnabled(), isFalse);

    await repository.saveEnabled(enabled: true);
    await pumpEventQueue();

    expect(await repository.loadEnabled(), isTrue);
  });

  test('stores only an encrypted payload', () async {
    final firestore = FakeFirebaseFirestore();

    await repositoryFor(firestore).saveEnabled(enabled: false);
    await pumpEventQueue();

    final stored = (await firestore.doc(_path).get()).data()!;
    expect(stored.keys, <String>['payload']);
  });

  test('another device of the account reads the same choice', () async {
    final firestore = FakeFirebaseFirestore();
    await repositoryFor(firestore).saveEnabled(enabled: false);
    await pumpEventQueue();

    expect(await repositoryFor(firestore).watchEnabled().first, isFalse);
  });

  test('the server value off is returned by loadEnabled', () async {
    final firestore = FakeFirebaseFirestore();
    await repositoryFor(firestore).saveEnabled(enabled: false);
    await pumpEventQueue();

    expect(await repositoryFor(firestore).loadEnabled(), isFalse);
  });

  test('the server value on is returned by loadEnabled', () async {
    final firestore = FakeFirebaseFirestore();
    await repositoryFor(firestore).saveEnabled(enabled: true);
    await pumpEventQueue();

    expect(await repositoryFor(firestore).loadEnabled(), isTrue);
  });

  test('a missing document means on', () async {
    final repository = repositoryFor(FakeFirebaseFirestore());

    expect(await repository.watchEnabled().first, isTrue);
    expect(await repository.loadEnabled(), isTrue);
  });

  test('signed out: watch emits nothing, load is on, save refuses', () async {
    final repository = RestToStockQuestionRepository(
      firestore: FakeFirebaseFirestore(),
      dataCipher: null,
    );

    expect(await repository.watchEnabled().isEmpty, isTrue);
    expect(await repository.loadEnabled(), isTrue);
    expect(() => repository.saveEnabled(enabled: false), throwsStateError);
  });
}
