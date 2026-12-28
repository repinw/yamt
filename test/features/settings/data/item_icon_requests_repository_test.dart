import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/settings/data/item_icon_requests_repository.dart';

void main() {
  test('signed out: watch emits nothing, save refuses', () async {
    final repository = ItemIconRequestsRepository(
      firestore: FakeFirebaseFirestore(),
      dataCipher: null,
    );

    expect(await repository.watchEnabled().isEmpty, isTrue);
    expect(() => repository.saveEnabled(enabled: false), throwsStateError);
  });

  test('without Firestore: watch emits nothing, save refuses', () async {
    const repository = ItemIconRequestsRepository(
      firestore: null,
      dataCipher: null,
    );

    expect(await repository.watchEnabled().isEmpty, isTrue);
    expect(() => repository.saveEnabled(enabled: true), throwsStateError);
  });
}
