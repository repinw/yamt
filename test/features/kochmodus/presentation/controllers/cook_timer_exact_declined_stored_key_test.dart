import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/cook_timer_alarm_controller.dart';

import '../../../../helpers/fake_local_notifications.dart';
import '../../../../helpers/memory_app_preferences.dart';

// The decline of the exact alarm screen is the string `set` under
// `cook_timer_exact_alarms_declined`.
void main() {
  setUp(TestWidgetsFlutterBinding.ensureInitialized);

  Future<void> startCooking(
    LocalNotifications notifications,
    MemoryAppPreferences preferences,
  ) async {
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(preferences),
        localNotificationsProvider.overrideWithValue(notifications),
      ],
    );
    addTearDown(container.dispose);
    container.listen(cookTimerAlarmControllerProvider, (_, _) {});
    await container
        .read(cookTimerAlarmControllerProvider.notifier)
        .askPermissions();
  }

  test('a decline that an install stored raw stops asking', () async {
    final notifications = FakeLocalNotifications()..exactAllowed = false;

    await startCooking(
      notifications,
      MemoryAppPreferences(
        initialStrings: {'cook_timer_exact_alarms_declined': 'set'},
      ),
    );

    expect(notifications.exactRequests, 0);
  });

  test('another stored value does not count as declined', () async {
    final notifications = FakeLocalNotifications()..exactAllowed = false;

    await startCooking(
      notifications,
      MemoryAppPreferences(
        initialStrings: {'cook_timer_exact_alarms_declined': '1'},
      ),
    );

    expect(notifications.exactRequests, 1);
  });

  test('a decline is stored as "set" under the same name', () async {
    final notifications = FakeLocalNotifications()
      ..exactAllowed = false
      ..grantsExact = false;
    final preferences = MemoryAppPreferences();

    await startCooking(notifications, preferences);

    expect(
      preferences.getStringSync('cook_timer_exact_alarms_declined'),
      'set',
    );
  });
}
