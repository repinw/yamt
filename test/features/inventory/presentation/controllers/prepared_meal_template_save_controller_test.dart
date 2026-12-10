import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_template_save_controller.dart';

import '../../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../../support/prepared_meal_test_data.dart';

void main() {
  final fixedNow = DateTime.utc(2026, 12, 9, 10);
  final stored = preparedMealTestData(id: 'stored', name: 'Stored');

  ({
    ProviderContainer container,
    FakePreparedMealTemplateRepository repo,
    PreparedMealTemplateSaveController controller,
  })
  start({List<PreparedMeal> templates = const <PreparedMeal>[]}) {
    final repo = FakePreparedMealTemplateRepository(templates: templates);
    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => fixedNow),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      preparedMealTemplateSaveControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    return (
      container: container,
      repo: repo,
      controller: container.read(
        preparedMealTemplateSaveControllerProvider.notifier,
      ),
    );
  }

  group('saveFromMeal', () {
    test('returns the id of the stored template, others untouched', () async {
      final (:repo, :controller, container: _) = start(templates: [stored]);

      final id = await controller.saveFromMeal(
        preparedMealTestData(name: ' Reisschale '),
      );

      expect(id, isNotNull);
      expect(repo.writeCount, 1);
      expect(repo.templates, hasLength(2));
      expect(repo.templates, contains(stored));
      final saved = repo.templates.firstWhere((template) => template.id == id);
      expect(saved.name, 'Reisschale');
      expect(saved.createdAt, fixedNow);
    });

    test('a failing write returns null and keeps the stored list', () async {
      final (:repo, :controller, container: _) = start(templates: [stored]);
      repo.failWrites = true;

      expect(await controller.saveFromMeal(preparedMealTestData()), isNull);

      expect(repo.templates, [stored]);
    });

    final invalid = <String, PreparedMeal>{
      'empty name': preparedMealTestData(name: ''),
      'blank name': preparedMealTestData(name: '   '),
      'no components': preparedMealTestData().copyWith(components: const []),
      'zero portions': preparedMealTestData(
        totalPortions: 0,
        remainingPortions: 0,
      ),
    };
    for (final entry in invalid.entries) {
      test('${entry.key} is null and nothing is written', () async {
        final (:repo, :controller, container: _) = start(templates: [stored]);

        expect(await controller.saveFromMeal(entry.value), isNull);

        expect(repo.writeCount, 0);
        expect(repo.templates, [stored]);
      });
    }
  });

  group('undoSave', () {
    test('is true after the delete and removes only that template', () async {
      final (:repo, :controller, container: _) = start(templates: [stored]);
      final id = await controller.saveFromMeal(preparedMealTestData());

      expect(await controller.undoSave(id!), isTrue);

      expect(repo.templates, [stored]);
    });

    test('is false when the delete fails, and the template stays', () async {
      final (:repo, :controller, container: _) = start();
      final id = await controller.saveFromMeal(preparedMealTestData());
      repo.failWrites = true;

      expect(await controller.undoSave(id!), isFalse);

      expect(repo.templates, hasLength(1));
    });

    test('is false and writes nothing for a blank id', () async {
      final (:repo, :controller, container: _) = start(templates: [stored]);

      expect(await controller.undoSave(''), isFalse);
      expect(await controller.undoSave('   '), isFalse);

      expect(repo.writeCount, 0);
      expect(repo.templates, [stored]);
    });

    test('is false and writes nothing for an id that is not stored', () async {
      final (:repo, :controller, container: _) = start(templates: [stored]);

      expect(await controller.undoSave('unknown'), isFalse);

      expect(repo.writeCount, 0);
      expect(repo.templates, [stored]);
    });

    test('is false when the template was deleted elsewhere', () async {
      final (:repo, :controller, container: _) = start();
      final id = await controller.saveFromMeal(preparedMealTestData());
      await repo.delete(id!);
      final writes = repo.writeCount;

      expect(await controller.undoSave(id), isFalse);

      expect(repo.writeCount, writes);
    });
  });
}
