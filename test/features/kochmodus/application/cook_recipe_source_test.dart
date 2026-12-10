import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/application/cook_recipe_source.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';

PreparedMeal _template(
  String id, {
  List<String> lines = const ['500 g Hackfleisch', 'Salz'],
}) => PreparedMeal(
  id: id,
  name: 'Eintopf $id',
  imageAssetId: 'photo',
  imageUrl: 'https://example.com/$id.jpg',
  totalPortions: 2,
  remainingPortions: 2,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: DateTime.utc(2026, 10, 9),
  updatedAt: DateTime.utc(2026, 10, 9),
  components: const [],
  recipeIngredients: lines,
  recipeInstructions: const ['Anbraten.', 'Köcheln.'],
);

void main() {
  group('cookRecipeTemplate', () {
    ProviderContainer containerWith(List<PreparedMeal> templates) {
      final container = ProviderContainer(
        overrides: [
          preparedMealTemplateRepositoryProvider.overrideWithValue(
            FakePreparedMealTemplateRepository(templates: templates),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    // Holds the provider like the open page does.
    Future<PreparedMeal?> read(ProviderContainer container, String id) {
      final provider = cookRecipeTemplateProvider(id);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      return container.read(provider.future);
    }

    test('finds the recipe by id', () async {
      final container = containerWith([_template('a'), _template('b')]);

      final found = await read(container, 'b');

      expect(found?.id, 'b');
    });

    test('is null when the recipe is gone', () async {
      final container = containerWith([_template('a')]);

      expect(await read(container, 'x'), isNull);
    });

    test('a Vorlage without ingredient lines is not a recipe', () async {
      final container = containerWith([_template('a', lines: const [])]);

      expect(await read(container, 'a'), isNull);
    });

    group('while the page listens', () {
      late FakePreparedMealTemplateRepository repository;
      late ProviderContainer container;
      late List<PreparedMeal?> seen;
      late int notified;

      Future<void> start(List<PreparedMeal> templates) async {
        repository = FakePreparedMealTemplateRepository(templates: templates);
        container = ProviderContainer(
          overrides: [
            preparedMealTemplateRepositoryProvider.overrideWithValue(
              repository,
            ),
          ],
        );
        addTearDown(container.dispose);
        seen = [];
        notified = 0;
        final sub = container.listen(cookRecipeTemplateProvider('a'), (
          _,
          next,
        ) {
          notified += 1;
          // A new recipe shows as loading with the old one first.
          if (next is AsyncData<PreparedMeal?>) {
            seen.add(next.value);
          }
        });
        addTearDown(sub.close);
        await container.read(cookRecipeTemplateProvider('a').future);
        seen.clear();
        notified = 0;
      }

      // The stream event reaches the future provider over a few event turns.
      Future<void> settle() async {
        for (var turn = 0; turn < 10; turn++) {
          await Future<void>.delayed(Duration.zero);
        }
      }

      test('an unrelated template change does not notify', () async {
        await start([_template('a'), _template('b')]);

        await repository.save(_template('b').copyWith(name: 'Anders'));
        await repository.save(_template('c'));
        await repository.delete('c');
        await settle();

        expect(notified, 0);
      });

      test('a change of this recipe notifies with the new one', () async {
        await start([_template('a'), _template('b')]);
        final changed = _template('a').copyWith(name: 'Neuer Name');

        await repository.save(changed);
        await settle();

        expect(seen, [changed]);
      });

      test('turns null when the recipe is deleted', () async {
        await start([_template('a')]);

        await repository.delete('a');
        await settle();

        expect(seen, [null]);
        expect(
          await container.read(cookRecipeTemplateProvider('a').future),
          isNull,
        );
      });
    });
  });
}
