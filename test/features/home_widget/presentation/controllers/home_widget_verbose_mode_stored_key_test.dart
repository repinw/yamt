import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/home_widget/presentation/controllers/'
    'home_widget_verbose_mode_controller.dart';

import '../../../../helpers/memory_app_preferences.dart';

// Verbose is the string `shown` under `home_widget_verbose_mode_v1`; silent
// has no value.
void main() {
  ProviderContainer containerWith(MemoryAppPreferences preferences) {
    final container = ProviderContainer(
      overrides: [appPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    container.listen(homeWidgetVerboseModeControllerProvider, (_, _) {});
    return container;
  }

  test('the stored marker "shown" reads as verbose', () {
    final container = containerWith(
      MemoryAppPreferences(
        initialStrings: {'home_widget_verbose_mode_v1': 'shown'},
      ),
    );

    expect(container.read(homeWidgetVerboseModeControllerProvider), isTrue);
  });

  test('another stored value reads as silent', () {
    final container = containerWith(
      MemoryAppPreferences(
        initialStrings: {'home_widget_verbose_mode_v1': 'set'},
      ),
    );

    expect(container.read(homeWidgetVerboseModeControllerProvider), isFalse);
  });

  test('toggle stores "shown" and the next toggle removes the value', () async {
    final preferences = MemoryAppPreferences();
    final container = containerWith(preferences);
    final controller = container.read(
      homeWidgetVerboseModeControllerProvider.notifier,
    );

    await controller.toggle();
    expect(preferences.getStringSync('home_widget_verbose_mode_v1'), 'shown');

    await controller.toggle();
    expect(await preferences.keys(), isEmpty);
  });
}
