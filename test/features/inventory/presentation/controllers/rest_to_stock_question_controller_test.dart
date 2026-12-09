import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/inventory/presentation/controllers/rest_to_stock_question_controller.dart';

import '../../../../helpers/memory_app_preferences.dart';

const _key = 'rest_to_stock_question_off_v1';

void main() {
  ProviderContainer containerWith(MemoryAppPreferences preferences) {
    final container = ProviderContainer(
      overrides: [appPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('is on by default', () {
    final container = containerWith(MemoryAppPreferences());

    expect(container.read(restToStockQuestionControllerProvider), isTrue);
  });

  test('turning it off saves the choice and survives a new start', () async {
    final preferences = MemoryAppPreferences();
    final container = containerWith(preferences);

    await container
        .read(restToStockQuestionControllerProvider.notifier)
        .setEnabled(enabled: false);

    expect(container.read(restToStockQuestionControllerProvider), isFalse);
    expect(preferences.getStringSync(_key), '1');
    expect(
      containerWith(preferences).read(restToStockQuestionControllerProvider),
      isFalse,
    );
  });

  test('turning it on again removes the saved choice', () async {
    final preferences = MemoryAppPreferences(initialStrings: {_key: '1'});
    final container = containerWith(preferences);
    expect(container.read(restToStockQuestionControllerProvider), isFalse);

    await container
        .read(restToStockQuestionControllerProvider.notifier)
        .setEnabled(enabled: true);

    expect(container.read(restToStockQuestionControllerProvider), isTrue);
    expect(preferences.getStringSync(_key), isNull);
  });
}
