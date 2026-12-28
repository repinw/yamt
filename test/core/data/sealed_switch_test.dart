import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_document.dart';
import 'package:yamt/core/data/sealed_switch.dart';

import '../../helpers/offline_phone_firestore.dart';

// Source: G22 in lib/core/widgets/CRITERIA.md: a missing document counts as
// "on" only once the server said it is missing; the cache alone does not say.
// Not tested here: that watching asks Firestore for the metadata changes. The
// fake Firestore answers as the server and has no such changes.

const _path = 'users/user-1/inventory_settings/some_switch';

const _refusesEveryWrite = '''
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read: if true;
      allow write: if false;
    }
  }
}''';

DocumentReference<Map<String, dynamic>> _switchOn(
  FirebaseFirestore firestore,
) => firestore
    .collection('users')
    .doc('user-1')
    .collection('inventory_settings')
    .doc('some_switch');

void main() {
  late PayloadCipher cipher;

  setUpAll(() async {
    cipher = PayloadCipher(await PayloadCipher.newDataKey());
  });

  Future<void> save(
    DocumentReference<Map<String, dynamic>> reference, {
    required bool enabled,
  }) => saveSealedSwitch(
    reference,
    enabled: enabled,
    cipher: cipher,
    failureMessage: 'Saving the switch failed.',
    logName: 'test',
  );

  group('sealedSwitchIsKnown', () {
    test('G22: a missing document from the cache says nothing', () {
      expect(sealedSwitchIsKnown(exists: false, isFromCache: true), isFalse);
    });

    test('G22: a missing document counts once the server said so', () {
      expect(sealedSwitchIsKnown(exists: false, isFromCache: false), isTrue);
    });

    test('G22: a stored choice counts at once, also from the cache', () {
      expect(sealedSwitchIsKnown(exists: true, isFromCache: true), isTrue);
      expect(sealedSwitchIsKnown(exists: true, isFromCache: false), isTrue);
    });
  });

  group('watchSealedSwitch', () {
    late DocumentReference<Map<String, dynamic>> reference;
    late List<bool> events;

    setUp(() {
      reference = _switchOn(FakeFirebaseFirestore());
      events = <bool>[];
    });

    Future<void> watch() async {
      final subscription = watchSealedSwitch(
        reference,
        cipher: cipher,
      ).listen(events.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
    }

    test('no document on the server means on', () async {
      await watch();

      expect(events, [true]);
    });

    test('a stored off is off', () async {
      await save(reference, enabled: false);
      await pumpEventQueue();

      await watch();

      expect(events, [false]);
    });

    test('the same value stored again is emitted once, not twice', () async {
      await save(reference, enabled: false);
      await pumpEventQueue();
      await watch();

      await save(reference, enabled: false);
      await pumpEventQueue();

      expect(events, [false]);
    });

    test('a value changed by another device is emitted', () async {
      await save(reference, enabled: true);
      await pumpEventQueue();
      await watch();

      await save(reference, enabled: false);
      await pumpEventQueue();

      expect(events, [true, false]);
    });
  });

  group('saveSealedSwitch', () {
    test(
      'writes only the sealed payload, readable with the same path',
      () async {
        final reference = _switchOn(FakeFirebaseFirestore());

        await save(reference, enabled: false);
        await pumpEventQueue();

        final stored = (await reference.get()).data()!;
        expect(stored.keys, <String>['payload']);
        final opened = await openDocument(stored, path: _path, cipher: cipher);
        expect(opened['enabled'], isFalse);
      },
    );

    test('does not wait for the server: offline the phone holds the choice '
        'at once', () async {
      final phone = OfflinePhoneFirestore()..mode = OfflinePhoneMode.hanging;

      await save(
        _switchOn(phone),
        enabled: false,
      ).timeout(const Duration(seconds: 2));
      await pumpEventQueue();

      final held = await _switchOn(phone.cache).get();
      expect(await openSealedSwitch(held, cipher: cipher), isFalse);
      expect((await _switchOn(phone.server).get()).exists, isFalse);
    });

    test('a later rejection by the server does not throw', () async {
      final reference = _switchOn(
        FakeFirebaseFirestore(securityRules: _refusesEveryWrite),
      );

      await save(reference, enabled: true);
      await pumpEventQueue();

      expect((await reference.get()).exists, isFalse);
    });
  });
}
