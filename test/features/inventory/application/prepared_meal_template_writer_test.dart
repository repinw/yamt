import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_template_writer.dart';
import 'package:yamt/features/inventory/data/prepared_meal_recipe_importer.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_pot_weighing.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_template_copy.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';

class _FakeTemplateRepository implements PreparedMealTemplateRepository {
  new(this.saved, {this.fails = false});

  List<PreparedMeal> saved;
  final bool fails;

  @override
  Stream<List<PreparedMeal>> watchAll() => Stream.value(saved);

  int reads = 0;

  @override
  Future<List<PreparedMeal>> readAll() async {
    reads += 1;
    return saved;
  }

  @override
  Future<bool> save(PreparedMeal template) => _replaceAll([
    for (final stored in saved)
      if (stored.id != template.id) stored,
    template,
  ]);

  @override
  Future<bool> update(
    String id,
    PreparedMeal? Function(PreparedMeal current) change,
  ) async => false;

  @override
  Future<bool> delete(String templateId) => _replaceAll([
    for (final stored in saved)
      if (stored.id != templateId) stored,
  ]);

  Future<bool> _replaceAll(List<PreparedMeal> templates) async {
    if (fails) {
      return false;
    }
    saved = templates;
    return true;
  }
}

final _now = DateTime.utc(2026, 10, 9, 18);

PreparedMeal _meal(String id) {
  final cooked = DateTime.utc(2026, 10, 9, 12);
  return PreparedMeal(
    id: id,
    name: ' Pfanne ',
    totalPortions: 4,
    remainingPortions: 1,
    totalKcal: 800,
    totalProtein: 40,
    totalCarbs: 80,
    totalFat: 30,
    createdAt: cooked,
    updatedAt: cooked,
    components: const <PreparedMealComponent>[],
    recipeIngredients: const ['200 g Reis'],
    potWeighing: PreparedMealPotWeighing(
      netWeight: 900,
      weighedAt: cooked,
      remainingPortions: 2,
    ),
  );
}

PreparedMeal _templateMeal({required String id, required String name}) {
  final sourceItem = InventoryItem.create(
    id: 'rice',
    name: 'Rice',
    entryDate: DateTime.parse('2026-03-27T10:00:00Z'),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 300,
    currentAmount: 300,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 200,
      per100Protein: 10,
      per100Carbs: 20,
      per100Fat: 5,
    ),
  );

  return PreparedMeal(
    id: id,
    name: name,
    imageAssetId: 'asset-$id',
    totalPortions: 4,
    remainingPortions: 2,
    totalKcal: 400,
    totalProtein: 20,
    totalCarbs: 40,
    totalFat: 10,
    createdAt: DateTime.parse('2026-03-27T12:00:00Z'),
    updatedAt: DateTime.parse('2026-03-27T12:00:00Z'),
    components: [
      PreparedMealComponent(
        inventoryItemId: sourceItem.id,
        name: sourceItem.name,
        brand: sourceItem.brand,
        imageUrl: sourceItem.imageUrl,
        usedAmount: 200,
        usedUnit: InventoryAmountUnit.gram,
        totalKcal: 400,
        totalProtein: 20,
        totalCarbs: 40,
        totalFat: 10,
        sourceItemSnapshot: sourceItem,
      ),
    ],
  );
}

void main() {
  test('adds the meal as a new template without touching the others', () async {
    final repository = _FakeTemplateRepository([_meal('old')]);
    final writer = PreparedMealTemplateWriter(
      repository: repository,
      clock: () => _now,
    );

    final template = await writer.addFromMeal(_meal('pan'));

    expect(repository.saved.map((meal) => meal.id), ['old', template.id]);
    expect(repository.reads, 0);
    expect(template.id, isNot('pan'));
    expect(template.name, 'Pfanne');
    expect(template.recipeIngredients, ['200 g Reis']);
    expect(template.remainingPortions, 4);
    expect(template.potWeighing, isNull);
    expect(template.createdAt, _now);
    expect(template.updatedAt, _now);
  });

  test('throws when the templates are not saved', () async {
    final writer = PreparedMealTemplateWriter(
      repository: _FakeTemplateRepository([], fails: true),
      clock: () => _now,
    );

    await expectLater(writer.addFromMeal(_meal('pan')), throwsStateError);
  });

  test(
    'does not validate: a nameless meal without portions is stored',
    () async {
      // The caller checks canBeTemplate; the writer stores whatever it is
      // given.
      final repository = _FakeTemplateRepository([]);
      final writer = PreparedMealTemplateWriter(
        repository: repository,
        clock: () => _now,
      );
      final meal = _meal('pan').copyWith(
        name: '  ',
        totalPortions: 0,
        remainingPortions: 0,
        components: const <PreparedMealComponent>[],
      );

      final template = await writer.addFromMeal(meal);

      expect(repository.saved, [template]);
      expect(template.name, '');
      expect(template.totalPortions, 0);
      expect(template.components, isEmpty);
    },
  );

  group('how templates are saved and deleted', () {
    final fixedNow = DateTime.utc(2026, 12, 9, 10);

    ({ProviderContainer container, FakePreparedMealTemplateRepository repo})
    start({List<PreparedMeal> templates = const <PreparedMeal>[]}) {
      final repo = FakePreparedMealTemplateRepository(templates: templates);
      final container = ProviderContainer(
        overrides: [
          preparedMealTemplateRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(() => fixedNow),
        ],
      );
      addTearDown(container.dispose);
      return (container: container, repo: repo);
    }

    // The only place that knows where the entry points live.
    Future<PreparedMeal> saveFromMeal(
      ProviderContainer container,
      PreparedMeal meal,
    ) => container.read(preparedMealTemplateWriterProvider).addFromMeal(meal);

    Future<PreparedMeal> saveImported(
      ProviderContainer container,
      PreparedMealRecipeImport recipe, {
      String name = '',
      int? portions,
    }) => container
        .read(preparedMealTemplateWriterProvider)
        .addImportedRecipe(
          importedRecipe: recipe,
          name: name,
          totalPortions: portions,
        );

    Future<void> delete(ProviderContainer container, String id) =>
        container.read(preparedMealTemplateWriterProvider).delete(id);

    PreparedMealRecipeImport recipe({
      String url = 'https://example.com/rezepte/pasta',
      String title = 'Pasta',
      int servings = 2,
      String? imageUrl,
      List<String> ingredients = const ['200 g Nudeln'],
      List<String> instructions = const ['Kochen.'],
    }) => PreparedMealRecipeImport(
      recipeUrl: url,
      title: title,
      servings: servings,
      ingredients: ingredients,
      imageUrl: imageUrl,
      instructions: instructions,
    );

    final stored = _templateMeal(id: 'stored', name: 'Stored');

    group('addFromMeal', () {
      test('a failing write throws and keeps the stored list', () async {
        final (:container, :repo) = start(templates: [stored]);
        repo.failWrites = true;

        await expectLater(
          saveFromMeal(container, _templateMeal(id: 'm', name: 'Soup')),
          throwsStateError,
        );

        expect(repo.templates, [stored]);
      });

      test('stores exactly the meal as a template, others untouched', () async {
        final (:container, :repo) = start(templates: [stored]);
        final meal = _templateMeal(id: 'm', name: ' Soup ');

        final id = (await saveFromMeal(container, meal)).id;

        expect(id, isNot('m'));
        expect(repo.writeCount, 1);
        expect(repo.templates, hasLength(2));
        expect(repo.templates, contains(stored));
        expect(
          repo.templates.firstWhere((template) => template.id == id),
          meal.asTemplate(id: id, now: fixedNow),
        );
      });
    });

    group('addImportedRecipe', () {
      Future<String> savedName(
        PreparedMealRecipeImport imported, {
        String name = '',
      }) async {
        final (:container, :repo) = start();
        await saveImported(container, imported, name: name);
        return repo.templates.single.name;
      }

      test('the given name wins, trimmed', () async {
        expect(
          await savedName(recipe(), name: '  Mein Gericht '),
          'Mein Gericht',
        );
      });

      test('the imported title is next, trimmed', () async {
        expect(await savedName(recipe(title: ' Titel ')), 'Titel');
      });

      final fromUrl = <String, String>{
        'https://example.com/rezepte/spaghetti-carbonara.html':
            'Spaghetti Carbonara',
        'https://example.com/rezepte/tomato_soup--deluxe': 'Tomato Soup Deluxe',
        'https://example.com/pasta-al-pomodoro/': 'Pasta Al Pomodoro',
        // A numeric-only last segment is skipped for the one before.
        'https://example.com/rezepte/12345': 'Rezepte',
        'https://example.com/rezepte/12345.html': 'Rezepte',
        // A one-letter segment is not usable.
        'https://example.com/rezepte/x': 'Rezepte',
        // Nothing usable in the path: the host.
        'https://example.com/12345': 'example.com',
        'https://example.com': 'example.com',
      };
      for (final entry in fromUrl.entries) {
        test('no name and no title: ${entry.key} is ${entry.value}', () async {
          expect(
            await savedName(recipe(url: entry.key, title: '  ')),
            entry.value,
          );
        });
      }

      test('no name, no title and an empty url stores an empty name', () async {
        // Today's behavior, not a wish: the resolver never returns null for a
        // String url, so the template is stored with an empty name.
        final (:container, :repo) = start();

        await saveImported(container, recipe(url: '', title: ''));

        expect(repo.templates.single.name, '');
      });

      final portions = <String, ({int? requested, int servings, int total})>{
        'requested wins': (requested: 3, servings: 5, total: 3),
        'zero requested falls back to servings': (
          requested: 0,
          servings: 5,
          total: 5,
        ),
        'null requested falls back to servings': (
          requested: null,
          servings: 5,
          total: 5,
        ),
        'negative requested falls back to servings': (
          requested: -2,
          servings: 4,
          total: 4,
        ),
        'no usable number is one': (requested: null, servings: 0, total: 1),
        'negative servings is one': (requested: 0, servings: -1, total: 1),
      };
      for (final entry in portions.entries) {
        test('portions: ${entry.key}', () async {
          final (:container, :repo) = start();

          await saveImported(
            container,
            recipe(servings: entry.value.servings),
            portions: entry.value.requested,
          );

          expect(repo.templates.single.totalPortions, entry.value.total);
          expect(repo.templates.single.remainingPortions, entry.value.total);
        });
      }

      test('stores the recipe fields and no nutrition', () async {
        final (:container, :repo) = start(templates: [stored]);

        final saved = await saveImported(
          container,
          recipe(
            imageUrl: 'https://example.com/p.jpg',
            ingredients: const ['200 g Nudeln', 'Salz'],
            instructions: const ['Kochen.', 'Abgießen.'],
          ),
          name: 'Nudeln',
          portions: 3,
        );

        expect(repo.writeCount, 1);
        expect(repo.templates, hasLength(2));
        expect(repo.templates, contains(stored));
        final template = repo.templates.firstWhere(
          (template) => template.id == saved.id,
        );
        expect(template.id, isNotEmpty);
        expect(template.name, 'Nudeln');
        expect(template.recipeUrl, 'https://example.com/rezepte/pasta');
        expect(template.imageUrl, 'https://example.com/p.jpg');
        expect(template.recipeIngredients, ['200 g Nudeln', 'Salz']);
        expect(template.recipeInstructions, ['Kochen.', 'Abgießen.']);
        expect(template.components, isEmpty);
        expect(template.totalKcal, 0);
        expect(template.totalProtein, 0);
        expect(template.totalCarbs, 0);
        expect(template.totalFat, 0);
        expect(template.totalPortions, 3);
        expect(template.remainingPortions, 3);
        // Created and updated at the same moment, from the clock.
        expect(template.createdAt, template.updatedAt);
      });

      test('a failing write throws and keeps the stored list', () async {
        final (:container, :repo) = start(templates: [stored]);
        repo.failWrites = true;

        await expectLater(saveImported(container, recipe()), throwsStateError);

        expect(repo.templates, [stored]);
      });

      test('creation and update time are the clock time of the save', () async {
        final (:container, :repo) = start();

        final saved = await saveImported(container, recipe());

        expect(saved.createdAt, fixedNow);
        expect(saved.updatedAt, fixedNow);
        expect(repo.templates.single.createdAt, fixedNow);
        expect(repo.templates.single.updatedAt, fixedNow);
      });

      test(
        'no name, no title and an unparseable url throws and writes nothing',
        () async {
          final (:container, :repo) = start(templates: [stored]);
          expect(Uri.tryParse('http://['), isNull);

          await expectLater(
            saveImported(container, recipe(url: 'http://[', title: ' ')),
            throwsArgumentError,
          );

          expect(repo.writeCount, 0);
          expect(repo.templates, [stored]);
        },
      );

      test('an unparseable url is fine when a name is given', () async {
        final (:container, :repo) = start();

        await saveImported(
          container,
          recipe(url: 'http://[', title: ''),
          name: 'Nudeln',
        );

        expect(repo.templates.single.name, 'Nudeln');
      });
    });

    group('restore', () {
      final other = _templateMeal(id: 'other', name: 'Other');

      Future<void> restore(ProviderContainer container, PreparedMeal t) =>
          container.read(preparedMealTemplateWriterProvider).restore(t);

      test('puts a deleted template back and leaves the others', () async {
        final (:container, :repo) = start(templates: [other]);

        await restore(container, stored);

        expect(repo.templates, [other, stored]);
      });

      test('writes an existing template over itself once', () async {
        final (:container, :repo) = start(templates: [stored, other]);
        final changed = stored.copyWith(name: 'Changed');

        await restore(container, changed);

        expect(repo.templates, [other, changed]);
      });

      test('a failing write throws and keeps the stored list', () async {
        final (:container, :repo) = start(templates: [other]);
        repo.failWrites = true;

        await expectLater(restore(container, stored), throwsStateError);

        expect(repo.templates, [other]);
      });
    });

    group('delete', () {
      final other = _templateMeal(id: 'other', name: 'Other');

      test('a known id removes only that template', () async {
        final (:container, :repo) = start(templates: [stored, other]);

        await delete(container, 'stored');

        expect(repo.writeCount, 1);
        expect(repo.templates, [other]);
      });

      test('a failing write throws and keeps the stored list', () async {
        final (:container, :repo) = start(templates: [stored, other]);
        repo.failWrites = true;

        await expectLater(delete(container, 'stored'), throwsStateError);

        expect(repo.templates, [stored, other]);
      });
    });
  });
}
