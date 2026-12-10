import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/presentation/controllers/plan_shortage_reminder_controller.dart';

import '../../../../helpers/fake_local_notifications.dart';
import '../../../../helpers/memory_app_preferences.dart';

// Minute is an int under `plan_shortage_reminder_minute_v1`; the quiet days
// are one comma separated string of day keys under
// `plan_shortage_reminder_quiet_days_v1`; off and permission asked are the
// string `set`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 10, 18, 12);

  ProviderContainer containerWith(MemoryAppPreferences preferences) {
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(preferences),
        clockProvider.overrideWithValue(() => now),
        localNotificationsProvider.overrideWithValue(FakeLocalNotifications()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(planShortageReminderControllerProvider, (_, _) {});
    return container;
  }

  test('reads the choices that an install stored raw', () {
    final container = containerWith(
      MemoryAppPreferences(
        initialStrings: {
          'plan_shortage_reminder_off_v1': 'set',
          'plan_shortage_reminder_permission_asked_v1': 'set',
          'plan_shortage_reminder_quiet_days_v1': '2026-10-20,2026-10-22',
        },
        initialInts: {'plan_shortage_reminder_minute_v1': 1140},
      ),
    );

    final settings = container.read(planShortageReminderControllerProvider);

    expect(settings.enabled, isFalse);
    expect(settings.permissionAsked, isTrue);
    expect(settings.minuteOfDay, 1140);
    expect(settings.quietDays, {
      DateTime(2026, 10, 20),
      DateTime(2026, 10, 22),
    });
  });

  test('stored values of another shape read as the defaults', () {
    final container = containerWith(
      MemoryAppPreferences(
        initialStrings: {
          'plan_shortage_reminder_off_v1': '1',
          'plan_shortage_reminder_permission_asked_v1': 'true',
        },
      ),
    );

    final settings = container.read(planShortageReminderControllerProvider);

    expect(settings.enabled, isTrue);
    expect(settings.permissionAsked, isFalse);
    expect(settings.minuteOfDay, 17 * 60);
    expect(settings.quietDays, isEmpty);
  });

  test('the actions store the same names and raw values', () async {
    final preferences = MemoryAppPreferences();
    final container = containerWith(preferences);
    final controller = container.read(
      planShortageReminderControllerProvider.notifier,
    );

    await controller.setMinuteOfDay(1080);
    await controller.quietDay(DateTime(2026, 10, 20));
    await controller.setEnabled(enabled: false);

    expect(preferences.getIntSync('plan_shortage_reminder_minute_v1'), 1080);
    expect(
      preferences.getStringSync('plan_shortage_reminder_quiet_days_v1'),
      '2026-10-20',
    );
    expect(preferences.getStringSync('plan_shortage_reminder_off_v1'), 'set');
  });
}
