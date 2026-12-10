import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/home/data/home_action_usage_repository.dart';

import '../../../helpers/memory_app_preferences.dart';

// The counts are one JSON string under `home_action_usage_counts`.
void main() {
  test('reads counts that an install stored raw', () {
    final preferences = MemoryAppPreferences(
      initialStrings: {'home_action_usage_counts': '{"barcode":3,"photo":1}'},
    );

    expect(HomeActionUsageRepository(preferences).cachedCounts(), {
      'barcode': 3,
      'photo': 1,
    });
  });

  test('saves the counts as JSON under the same name', () async {
    final preferences = MemoryAppPreferences();

    await HomeActionUsageRepository(preferences).saveCounts({'barcode': 3});

    expect(
      preferences.getStringSync('home_action_usage_counts'),
      '{"barcode":3}',
    );
    expect(await preferences.keys(), {'home_action_usage_counts'});
  });
}
