import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/progress/presentation/controllers/'
    'progress_weight_health_hint_controller.dart';

import '../../../../helpers/fake_signed_in_user.dart';
import '../../../../helpers/memory_app_preferences.dart';

// The dismissal is the string `true` under
// `progress_weight_health_hint_dismissed_v1:<uid>`, or `:local` signed out.
void main() {
  Future<ProviderContainer> containerWith(
    MemoryAppPreferences preferences, {
    String? uid,
  }) async {
    final User? user = uid == null ? null : FakeSignedInUser(uid);
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(preferences),
        authStateChangesProvider.overrideWith((ref) => Stream.value(user)),
      ],
    );
    addTearDown(container.dispose);
    await container.listen(authStateChangesProvider.future, (_, _) {}).read();
    container.listen(progressWeightHealthHintControllerProvider, (_, _) {});
    return container;
  }

  test('shows the card when nothing is stored', () async {
    final container = await containerWith(MemoryAppPreferences(), uid: 'u1');

    expect(container.read(progressWeightHealthHintControllerProvider), isTrue);
  });

  test(
    'a dismissal that an install stored for the user hides the card',
    () async {
      final container = await containerWith(
        MemoryAppPreferences(
          initialStrings: {
            'progress_weight_health_hint_dismissed_v1:u1': 'true',
          },
        ),
        uid: 'u1',
      );

      expect(
        container.read(progressWeightHealthHintControllerProvider),
        isFalse,
      );
    },
  );

  test('the dismissal of another user does not hide the card', () async {
    final container = await containerWith(
      MemoryAppPreferences(
        initialStrings: {'progress_weight_health_hint_dismissed_v1:u2': 'true'},
      ),
      uid: 'u1',
    );

    expect(container.read(progressWeightHealthHintControllerProvider), isTrue);
  });

  test('signed out reads the :local dismissal', () async {
    final container = await containerWith(
      MemoryAppPreferences(
        initialStrings: {
          'progress_weight_health_hint_dismissed_v1:local': 'true',
        },
      ),
    );

    expect(container.read(progressWeightHealthHintControllerProvider), isFalse);
  });

  test('dismiss stores "true" under the user name', () async {
    final preferences = MemoryAppPreferences();
    final container = await containerWith(preferences, uid: 'u1');

    await container
        .read(progressWeightHealthHintControllerProvider.notifier)
        .dismiss();

    expect(
      preferences.getStringSync('progress_weight_health_hint_dismissed_v1:u1'),
      'true',
    );
    expect(await preferences.keys(), {
      'progress_weight_health_hint_dismissed_v1:u1',
    });
  });

  test('dismiss signed out stores "true" under :local', () async {
    final preferences = MemoryAppPreferences();
    final container = await containerWith(preferences);

    await container
        .read(progressWeightHealthHintControllerProvider.notifier)
        .dismiss();

    expect(
      preferences.getStringSync(
        'progress_weight_health_hint_dismissed_v1:local',
      ),
      'true',
    );
  });
}
