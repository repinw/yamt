import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_template_writer.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../support/prepared_meal_test_data.dart';

void main() {
  late FakePreparedMealTemplateRepository repo;
  late PreparedMealTemplateWriter writer;
  final recipe = preparedMealTestData(id: 'soup').copyWith(name: 'Soup');
  final other = preparedMealTestData(id: 'other').copyWith(name: 'Other');

  setUp(() {
    repo = FakePreparedMealTemplateRepository(templates: [recipe, other]);
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 24)),
        preparedMealTemplateRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
    writer = container.read(preparedMealTemplateWriterProvider);
  });

  PreparedMeal stored(String id) =>
      repo.templates.firstWhere((t) => t.id == id);

  test(
    'pins the recipe and changes nothing else of it or the others',
    () async {
      await writer.setPinned(recipe, pinned: true);

      expect(stored('soup'), recipe.copyWith(pinned: true));
      expect(stored('soup').updatedAt, recipe.updatedAt);
      expect(stored('other'), other);
      expect(repo.writeCount, 1);
    },
  );

  test('taking the pin off writes no field, not false', () async {
    final pinned = recipe.copyWith(pinned: true);
    repo.templates = [pinned, other];

    await writer.setPinned(pinned, pinned: false);

    expect(stored('soup').pinned, isNull);
    expect(stored('soup').toJson().containsKey('pinned'), isFalse);
    expect(stored('soup'), recipe);
  });

  test('a failing write throws and keeps the stored list', () async {
    repo.failWrites = true;

    await expectLater(writer.setPinned(recipe, pinned: true), throwsStateError);

    expect(stored('soup').isPinned, isFalse);
  });
}
