import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_document.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/settings/data/item_icon_requests_repository.dart';
import 'package:yamt/features/settings/presentation/controllers/item_icon_requests_controller.dart';

import '../../../helpers/fake_item_icon_requests.dart';

// Source: Q17 (default on), Q18 (the choice follows my account, not the phone
// and not the household), Q19 and G22 (a choice that cannot be read) in
// lib/features/settings/CRITERIA.md and lib/core/widgets/CRITERIA.md (#967,
// 2026-12-28). The stored place is part of the order: sealed with the data
// key of the user at `users/{uid}/inventory_settings/item_icon_requests`,
// field `enabled`. The real repository and controller run over a fake
// Firestore. Not testable here: that a missing document counts as on only
// once the SERVER said it is missing (the fake Firestore has no cache).

const _path = 'users/user-1/inventory_settings/item_icon_requests';

late PayloadCipher _cipherOfUser1;
late PayloadCipher _cipherOfUser2;

ProviderContainer _phone(
  FirebaseFirestore firestore,
  String uid,
  PayloadCipher cipher,
) {
  final container = ProviderContainer(
    overrides: [
      firebaseFirestoreProvider.overrideWith((ref) => firestore),
      userDataCipherProvider.overrideWithValue((uid: uid, cipher: cipher)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

ItemIconRequestsRepository _repo(ProviderContainer phone) =>
    phone.read(itemIconRequestsRepositoryProvider);

void main() {
  setUpAll(() async {
    _cipherOfUser1 = PayloadCipher(await PayloadCipher.newDataKey());
    _cipherOfUser2 = PayloadCipher(await PayloadCipher.newDataKey());
  });

  group('Q17, Q18: where the choice is kept', () {
    test('Q17: an account that never touched it is on', () async {
      final firestore = FakeFirebaseFirestore();
      final phone = _phone(firestore, 'user-1', _cipherOfUser1);

      expect(await _repo(phone).watchEnabled().first, isTrue);
    });

    test(
      'Q18: I turn it off; the app is closed and opened again: off',
      () async {
        final firestore = FakeFirebaseFirestore();
        await _repo(_phone(firestore, 'user-1', _cipherOfUser1))
            .saveEnabled(enabled: false);
        await pumpEventQueue();

        final again = _phone(firestore, 'user-1', _cipherOfUser1);

        expect(await _repo(again).watchEnabled().first, isFalse);
      },
    );

    test('Q18: I turn it off; my second phone reads off', () async {
      final firestore = FakeFirebaseFirestore();
      await _repo(_phone(firestore, 'user-1', _cipherOfUser1))
          .saveEnabled(enabled: false);
      await pumpEventQueue();

      final second = _phone(firestore, 'user-1', _cipherOfUser1);

      expect(await _repo(second).watchEnabled().first, isFalse);
    });

    test('Q18, G23: Anna of my household has her own choice: on if she '
        'never touched it; her "off" does not change mine', () async {
      final firestore = FakeFirebaseFirestore();
      await _repo(_phone(firestore, 'user-1', _cipherOfUser1))
          .saveEnabled(enabled: false);
      await pumpEventQueue();
      final anna = _phone(firestore, 'user-2', _cipherOfUser2);
      expect(await _repo(anna).watchEnabled().first, isTrue);

      await _repo(anna).saveEnabled(enabled: false);
      await pumpEventQueue();
      await _repo(anna).saveEnabled(enabled: true);
      await pumpEventQueue();

      final me = _phone(firestore, 'user-1', _cipherOfUser1);
      expect(await _repo(me).watchEnabled().first, isFalse);
    });

    test("Q18: I sign out and account B signs in on the same phone: B's "
        'own choice, on if B never touched it', () async {
      final firestore = FakeFirebaseFirestore();
      await _repo(_phone(firestore, 'user-1', _cipherOfUser1))
          .saveEnabled(enabled: false);
      await pumpEventQueue();

      final b = _phone(firestore, 'user-2', _cipherOfUser2);

      expect(await _repo(b).watchEnabled().first, isTrue);
    });

    test('Q17: the choice is sealed with the data key of the user at '
        '`users/{uid}/inventory_settings/item_icon_requests`, field '
        '`enabled`', () async {
      final firestore = FakeFirebaseFirestore();
      await _repo(_phone(firestore, 'user-1', _cipherOfUser1))
          .saveEnabled(enabled: false);
      await pumpEventQueue();

      final stored = (await firestore.doc(_path).get()).data();

      expect(stored, isNotNull, reason: "the document is at the order's path");
      expect(stored!.containsKey('enabled'), isFalse, reason: 'not in plain');
      final opened = await openDocument(
        stored,
        path: _path,
        cipher: _cipherOfUser1,
      );
      expect(opened['enabled'], isFalse);
    });

    test('G22: a payload that cannot be opened is not read as on', () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.doc(_path).set({'payload': 'this is not sealed'});
      final phone = _phone(firestore, 'user-1', _cipherOfUser1);
      final events = <Object?>[];

      final sub = _repo(phone)
          .watchEnabled()
          .listen(events.add, onError: events.add);
      await pumpEventQueue(times: 50);
      await sub.cancel();

      expect(events, isNot(contains(true)));
    });
  });

  group('the controller of the row and of the gate', () {
    ProviderContainer open(FakeItemIconRequests choice) {
      final container = ProviderContainer(
        overrides: [
          itemIconRequestsRepositoryProvider.overrideWith((ref) => choice),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('G22: it knows nothing (null) until the account has said '
        'something', () async {
      final choice = FakeItemIconRequests();
      final container = open(choice);
      final states = <bool?>[];
      container.listen(
        itemIconRequestsControllerProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );
      await pumpEventQueue();
      expect(states, [null]);

      choice.emit(true);
      await pumpEventQueue();
      choice.emit(false);
      await pumpEventQueue();

      expect(states, [null, true, false]);
    });

    test('G22: a failed read does not make it "on"', () async {
      final choice = FakeItemIconRequests();
      final container = open(choice);
      final states = <bool?>[];
      container.listen(
        itemIconRequestsControllerProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );

      choice.fail();
      await pumpEventQueue();

      expect(states, isNot(contains(true)));
    });

    test('Q19: setEnabled counts at once, also while the save does not '
        'end (offline)', () async {
      final choice = FakeItemIconRequests(initial: true)
        ..saveHold = Completer<void>();
      final container = open(choice);
      final states = <bool?>[];
      container.listen(
        itemIconRequestsControllerProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );
      await pumpEventQueue();

      unawaited(
        container
            .read(itemIconRequestsControllerProvider.notifier)
            .setEnabled(enabled: false),
      );
      await pumpEventQueue();

      expect(container.read(itemIconRequestsControllerProvider), isFalse);
      expect(choice.saved, [false]);
    });

    test('Q19: the account refuses the save later: the state is what the '
        'account holds again', () async {
      final choice = FakeItemIconRequests(initial: true)
        ..readsOwnWrites = false;
      final container = open(choice)
        ..listen(itemIconRequestsControllerProvider, (_, _) {});
      await pumpEventQueue();
      await container
          .read(itemIconRequestsControllerProvider.notifier)
          .setEnabled(enabled: false);
      await pumpEventQueue();

      choice.emit(true);
      await pumpEventQueue();

      expect(container.read(itemIconRequestsControllerProvider), isTrue);
    });
  });
}
