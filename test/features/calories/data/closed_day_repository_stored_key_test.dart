import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/data/closed_day_repository.dart';

import '../../../helpers/memory_app_preferences.dart';

// The closed day is stored per user as `calorie_closed_day_v1:<uid>` with an
// ISO date.
void main() {
  test('reads a closed day that an install stored raw', () {
    final preferences = MemoryAppPreferences(
      initialStrings: {
        'calorie_closed_day_v1:user-1': '2026-10-05T00:00:00.000',
      },
    );

    expect(
      ClosedDayRepository(preferences, 'user-1').readClosedDay(),
      DateTime(2026, 10, 5),
    );
    expect(ClosedDayRepository(preferences, 'user-2').readClosedDay(), isNull);
  });

  test('saves the ISO date under the per-user name', () async {
    final preferences = MemoryAppPreferences();

    await ClosedDayRepository(
      preferences,
      'user-1',
    ).saveClosedDay(DateTime(2026, 10, 5, 18, 30));

    expect(
      preferences.getStringSync('calorie_closed_day_v1:user-1'),
      '2026-10-05T00:00:00.000',
    );
    expect(await preferences.keys(), {'calorie_closed_day_v1:user-1'});
  });

  test('delete removes the per-user value', () async {
    final preferences = MemoryAppPreferences(
      initialStrings: {
        'calorie_closed_day_v1:user-1': '2026-10-05T00:00:00.000',
        'calorie_closed_day_v1:user-2': '2026-10-04T00:00:00.000',
      },
    );

    await ClosedDayRepository(preferences, 'user-1').deleteClosedDay();

    expect(await preferences.keys(), {'calorie_closed_day_v1:user-2'});
  });
}
