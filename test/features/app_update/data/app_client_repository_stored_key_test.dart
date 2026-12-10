import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/app_update/data/app_client_repository.dart';

import '../../../helpers/memory_app_preferences.dart';

// The record of the last saved version is stored per user as
// `app_client_recorded_v1:<uid>` with `<version>|<utc iso time>`.
void main() {
  final start = DateTime.utc(2026, 10, 7, 8);

  test('writes the record under the per-user name as version|time', () async {
    final preferences = MemoryAppPreferences();
    final repository = AppClientRepository(
      FakeFirebaseFirestore(),
      preferences,
    );

    await repository.saveClientVersion(
      uid: 'u1',
      appVersion: '3.6.0+38',
      now: start,
    );

    expect(
      preferences.getStringSync('app_client_recorded_v1:u1'),
      '3.6.0+38|2026-10-07T08:00:00.000Z',
    );
    expect(await preferences.keys(), contains('app_client_recorded_v1:u1'));
  });

  test('a record that an install stored raw skips the write', () async {
    final firestore = FakeFirebaseFirestore();
    final preferences = MemoryAppPreferences(
      initialStrings: {
        'app_client_recorded_v1:u1': '3.6.0|2026-10-07T07:00:00.000Z',
      },
    );

    await AppClientRepository(
      firestore,
      preferences,
    ).saveClientVersion(uid: 'u1', appVersion: '3.6.0', now: start);

    expect(
      (await firestore.collection('users/u1/clients').get()).docs,
      isEmpty,
    );
  });

  test('the record of another user does not skip the write', () async {
    final firestore = FakeFirebaseFirestore();
    final preferences = MemoryAppPreferences(
      initialStrings: {
        'app_client_recorded_v1:u2': '3.6.0|2026-10-07T07:00:00.000Z',
      },
    );

    await AppClientRepository(
      firestore,
      preferences,
    ).saveClientVersion(uid: 'u1', appVersion: '3.6.0', now: start);

    expect(
      (await firestore.collection('users/u1/clients').get()).docs,
      hasLength(1),
    );
  });
}
