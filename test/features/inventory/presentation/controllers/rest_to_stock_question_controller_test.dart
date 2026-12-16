import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/rest_to_stock_question_repository.dart';
import 'package:yamt/features/inventory/presentation/controllers/rest_to_stock_question_controller.dart';

import '../../../../helpers/fake_rest_to_stock_question_repository.dart';

void main() {
  ProviderContainer containerWith(FakeRestToStockQuestionRepository fake) {
    final container = ProviderContainer(
      overrides: [
        restToStockQuestionRepositoryProvider.overrideWithValue(fake),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('is on by default', () async {
    final container = containerWith(FakeRestToStockQuestionRepository());
    final controller = restToStockQuestionControllerProvider;
    container.listen(controller, (_, _) {});
    await pumpEventQueue();

    expect(container.read(controller), isTrue);
  });

  test('turning it off saves the choice and survives a new start', () async {
    final fake = FakeRestToStockQuestionRepository();
    final container = containerWith(fake);
    final controller = restToStockQuestionControllerProvider;
    container.listen(controller, (_, _) {});

    await container.read(controller.notifier).setEnabled(enabled: false);

    expect(container.read(controller), isFalse);
    expect(fake.enabled, isFalse);
    final restarted = containerWith(fake)..listen(controller, (_, _) {});
    await pumpEventQueue();
    expect(restarted.read(controller), isFalse);
    expect(await restarted.read(controller.notifier).loadEnabled(), isFalse);
  });

  test('turning it on again saves on', () async {
    final fake = FakeRestToStockQuestionRepository(enabled: false);
    final container = containerWith(fake);
    final controller = restToStockQuestionControllerProvider;
    container.listen(controller, (_, _) {});
    await pumpEventQueue();
    expect(container.read(controller), isFalse);

    await container.read(controller.notifier).setEnabled(enabled: true);

    expect(container.read(controller), isTrue);
    expect(fake.enabled, isTrue);
  });

  test('a failing save still shows the new state', () async {
    final container = ProviderContainer(
      overrides: [
        restToStockQuestionRepositoryProvider.overrideWithValue(_FailingSave()),
      ],
    );
    addTearDown(container.dispose);
    final controller = restToStockQuestionControllerProvider;
    container.listen(controller, (_, _) {});
    await pumpEventQueue();

    await container.read(controller.notifier).setEnabled(enabled: false);

    expect(container.read(controller), isFalse);
  });

  test('a repository that throws on load answers on', () async {
    final container = ProviderContainer(
      overrides: [
        restToStockQuestionRepositoryProvider.overrideWithValue(
          _ThrowingLoadRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
    final controller = restToStockQuestionControllerProvider;
    container.listen(controller, (_, _) {});

    expect(await container.read(controller.notifier).loadEnabled(), isTrue);
  });
}

class _FailingSave extends FakeRestToStockQuestionRepository {
  @override
  Future<void> saveEnabled({required bool enabled}) async =>
      throw StateError('offline');
}

class _ThrowingLoadRepository extends FakeRestToStockQuestionRepository {
  @override
  Future<bool> loadEnabled() async => throw StateError('no answer');
}
