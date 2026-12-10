import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/activity/presentation/widgets/weight_card/'
    'diary_weight_prompt_dismissal_controller.dart';
import 'package:yamt/features/auth/data/auth_service.dart';

import '../../../../../helpers/fake_signed_in_user.dart';
import '../../../../../helpers/memory_app_preferences.dart';

// The dismissed day is a day key (y-m-d, not padded) under
// `calorie_today_weight_prompt_dismissed_day:<uid>`, or `:local` when nobody
// is signed in.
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
    container.listen(diaryWeightPromptDismissalControllerProvider, (_, _) {});
    return container;
  }

  test('reads the day that an install stored for the user', () async {
    final container = await containerWith(
      MemoryAppPreferences(
        initialStrings: {
          'calorie_today_weight_prompt_dismissed_day:u1': '2026-10-05',
          'calorie_today_weight_prompt_dismissed_day:u2': '2026-10-01',
        },
      ),
      uid: 'u1',
    );

    expect(
      container.read(diaryWeightPromptDismissalControllerProvider),
      '2026-10-05',
    );
  });

  test('signed out reads the :local day', () async {
    final container = await containerWith(
      MemoryAppPreferences(
        initialStrings: {
          'calorie_today_weight_prompt_dismissed_day:local': '2026-10-06',
        },
      ),
    );

    expect(
      container.read(diaryWeightPromptDismissalControllerProvider),
      '2026-10-06',
    );
  });

  test('dismissForDay stores the day key under the user name', () async {
    final preferences = MemoryAppPreferences();
    final container = await containerWith(preferences, uid: 'u1');

    await container
        .read(diaryWeightPromptDismissalControllerProvider.notifier)
        .dismissForDay(DateTime(2026, 10, 5, 14));

    expect(
      preferences.getStringSync('calorie_today_weight_prompt_dismissed_day:u1'),
      '2026-10-5',
    );
    expect(await preferences.keys(), {
      'calorie_today_weight_prompt_dismissed_day:u1',
    });
  });

  test('dismissForDay signed out stores under :local', () async {
    final preferences = MemoryAppPreferences();
    final container = await containerWith(preferences);

    await container
        .read(diaryWeightPromptDismissalControllerProvider.notifier)
        .dismissForDay(DateTime(2026, 10, 5));

    expect(
      preferences.getStringSync(
        'calorie_today_weight_prompt_dismissed_day:local',
      ),
      '2026-10-5',
    );
  });
}
