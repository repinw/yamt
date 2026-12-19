import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_pace_marker_controller.dart';

import '../../../../helpers/memory_app_preferences.dart';

const _key = 'diary_pace_marker_v2';
const _oldKey = 'diary_pace_marker_v1';

void main() {
  ProviderContainer containerWith(MemoryAppPreferences preferences) {
    final container = ProviderContainer(
      overrides: [appPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('is on until the user turns it off', () {
    final container = containerWith(MemoryAppPreferences());

    expect(container.read(diaryPaceMarkerControllerProvider), isTrue);
  });

  test('starts on when it was saved as on, off when saved as off', () {
    expect(
      containerWith(MemoryAppPreferences(initialInts: {_key: 1}))
          .read(diaryPaceMarkerControllerProvider),
      isTrue,
    );
    expect(
      containerWith(MemoryAppPreferences(initialInts: {_key: 0}))
          .read(diaryPaceMarkerControllerProvider),
      isFalse,
    );
  });

  test('the key of the version before ignores what it held (M37)', () {
    for (final stored in [
      <String, int>{},
      {_oldKey: 1},
    ]) {
      final container = containerWith(
        MemoryAppPreferences(initialInts: stored),
      );

      expect(
        container.read(diaryPaceMarkerControllerProvider),
        isTrue,
        reason: '$stored',
      );
    }
  });

  test('showing it switches at once and saves it as 1', () async {
    final preferences = MemoryAppPreferences(initialInts: {_key: 0});
    final container = containerWith(preferences);
    final states = <bool>[];
    final subscription = container.listen(
      diaryPaceMarkerControllerProvider,
      (_, next) => states.add(next),
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    await container
        .read(diaryPaceMarkerControllerProvider.notifier)
        .show(visible: true);

    expect(states, [false, true]);
    expect(preferences.getIntSync(_key), 1);
    expect(
      containerWith(preferences).read(diaryPaceMarkerControllerProvider),
      isTrue,
    );
  });

  test('hiding it switches at once and saves it as 0', () async {
    final preferences = MemoryAppPreferences(initialInts: {_key: 1});
    final container = containerWith(preferences);
    final states = <bool>[];
    final subscription = container.listen(
      diaryPaceMarkerControllerProvider,
      (_, next) => states.add(next),
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    await container
        .read(diaryPaceMarkerControllerProvider.notifier)
        .show(visible: false);

    expect(states, [true, false]);
    expect(preferences.getIntSync(_key), 0);
    expect(
      containerWith(preferences).read(diaryPaceMarkerControllerProvider),
      isFalse,
    );
  });
}
