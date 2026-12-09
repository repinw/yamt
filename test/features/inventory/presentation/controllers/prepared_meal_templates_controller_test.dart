import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/data/prepared_meal_recipe_importer.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_template_copy.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'prepared_meal_templates_controller.dart';

import '../../../../helpers/fake_prepared_meal_template_repository.dart';

class _FakePreparedMealTemplateRepository
    implements PreparedMealTemplateRepository {
  new({required List<PreparedMeal> initialTemplates})
    : _templates = List<PreparedMeal>.from(initialTemplates);

  final StreamController<List<PreparedMeal>> _controller =
      StreamController<List<PreparedMeal>>.broadcast();
  List<PreparedMeal> _templates;
  List<PreparedMeal> savedTemplates = const <PreparedMeal>[];
  int watchInvocationCount = 0;
  final writes = <String>[];

  @override
  Stream<List<PreparedMeal>> watchAll() {
    return Stream<List<PreparedMeal>>.multi((controller) {
      watchInvocationCount += 1;
      controller.add(List<PreparedMeal>.from(_templates));
      final subscription = _controller.stream.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = () {
        unawaited(subscription.cancel());
      };
    });
  }

  @override
  Future<List<PreparedMeal>> readAll() async {
    return List<PreparedMeal>.from(_templates);
  }

  @override
  Future<bool> save(PreparedMeal template) {
    writes.add('save ${template.id}');
    return _replaceAll([
      for (final stored in _templates)
        if (stored.id != template.id) stored,
      template,
    ]);
  }

  @override
  Future<bool> update(
    String id,
    PreparedMeal? Function(PreparedMeal current) change,
  ) async => false;

  @override
  Future<bool> delete(String templateId) {
    writes.add('delete $templateId');
    return _replaceAll([
      for (final stored in _templates)
        if (stored.id != templateId) stored,
    ]);
  }

  Future<bool> _replaceAll(List<PreparedMeal> templates) async {
    _templates = List<PreparedMeal>.from(templates);
    savedTemplates = List<PreparedMeal>.from(templates);
    _controller.add(List<PreparedMeal>.from(_templates));
    return true;
  }

  void emitWatchError(Object error, [StackTrace? stackTrace]) {
    _controller.addError(error, stackTrace);
  }

  Future<void> dispose() => _controller.close();
}

class _SilentPreparedMealTemplateRepository
    implements PreparedMealTemplateRepository {
  new({required List<PreparedMeal> initialTemplates})
    : _templates = List<PreparedMeal>.from(initialTemplates);

  List<PreparedMeal> _templates;
  List<PreparedMeal> savedTemplates = const <PreparedMeal>[];

  @override
  Stream<List<PreparedMeal>> watchAll() {
    return const Stream<List<PreparedMeal>>.empty();
  }

  @override
  Future<List<PreparedMeal>> readAll() async {
    return List<PreparedMeal>.from(_templates);
  }

  @override
  Future<bool> save(PreparedMeal template) => _replaceAll([
    for (final stored in _templates)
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
    for (final stored in _templates)
      if (stored.id != templateId) stored,
  ]);

  Future<bool> _replaceAll(List<PreparedMeal> templates) async {
    _templates = List<PreparedMeal>.from(templates);
    savedTemplates = List<PreparedMeal>.from(templates);
    return true;
  }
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

ProviderSubscription<AsyncValue<List<PreparedMeal>>> _keepControllerAlive(
  ProviderContainer container,
) {
  return container.listen(
    preparedMealTemplatesControllerProvider,
    (previous, next) {},
  );
}

void main() {
  test('stale repository errors are ignored after repository swap', () async {
    var usesSharedRepository = true;
    final sharedRepository = _FakePreparedMealTemplateRepository(
      initialTemplates: <PreparedMeal>[
        _templateMeal(id: 'shared-template', name: 'Shared Template'),
      ],
    );
    final personalRepository = _FakePreparedMealTemplateRepository(
      initialTemplates: const <PreparedMeal>[],
    );
    addTearDown(sharedRepository.dispose);
    addTearDown(personalRepository.dispose);

    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWith((ref) {
          if (usesSharedRepository) {
            return sharedRepository;
          }
          return personalRepository;
        }),
      ],
    );
    addTearDown(container.dispose);
    final subscription = _keepControllerAlive(container);
    addTearDown(subscription.close);

    await container.read(preparedMealTemplatesControllerProvider.future);
    usesSharedRepository = false;
    container.invalidate(preparedMealTemplateRepositoryProvider);

    final reloadedTemplates = await container.read(
      preparedMealTemplatesControllerProvider.future,
    );
    expect(reloadedTemplates, isEmpty);

    sharedRepository.emitWatchError(StateError('stale permission denied'));
    await Future<void>.delayed(const Duration(milliseconds: 1));

    final stateAfterStaleError = container.read(
      preparedMealTemplatesControllerProvider,
    );
    expect(stateAfterStaleError.hasError, isFalse);
    expect(stateAfterStaleError.asData?.value, isEmpty);
  });

  test('saveTemplateFromMeal stores a normalized meal template', () async {
    final repository = _FakePreparedMealTemplateRepository(
      initialTemplates: const <PreparedMeal>[],
    );
    addTearDown(repository.dispose);

    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final subscription = _keepControllerAlive(container);
    addTearDown(subscription.close);

    await container.read(preparedMealTemplatesControllerProvider.future);
    final saved = await container
        .read(preparedMealTemplatesControllerProvider.notifier)
        .saveTemplateFromMeal(_templateMeal(id: 'meal-1', name: 'Lunch Box'));

    expect(saved.isSuccess, isTrue);
    expect(saved.templateId, isNotNull);
    expect(repository.savedTemplates, hasLength(1));
    expect(repository.savedTemplates.single.name, 'Lunch Box');
    expect(repository.savedTemplates.single.imageAssetId, 'asset-meal-1');
    expect(repository.savedTemplates.single.remainingPortions, 4);
    expect(repository.savedTemplates.single.id, isNot('meal-1'));
  });

  test('deleteTemplate deletes only the selected template', () async {
    final repository = _FakePreparedMealTemplateRepository(
      initialTemplates: <PreparedMeal>[
        _templateMeal(id: 'template-1', name: 'Lunch Box'),
        _templateMeal(id: 'template-2', name: 'Soup'),
      ],
    );
    addTearDown(repository.dispose);

    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    final subscription = _keepControllerAlive(container);
    addTearDown(subscription.close);

    await container.read(preparedMealTemplatesControllerProvider.future);
    final deleted = await container
        .read(preparedMealTemplatesControllerProvider.notifier)
        .deleteTemplate('template-1');

    expect(deleted, isTrue);
    expect(repository.writes, ['delete template-1']);
    expect(repository.savedTemplates.map((template) => template.id), [
      'template-2',
    ]);
  });

  test('saveTemplateFromMeal works before the template watch emits', () async {
    final repository = _SilentPreparedMealTemplateRepository(
      initialTemplates: const <PreparedMeal>[],
    );

    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final saved = await container
        .read(preparedMealTemplatesControllerProvider.notifier)
        .saveTemplateFromMeal(_templateMeal(id: 'meal-1', name: 'Lunch Box'))
        .timeout(const Duration(milliseconds: 200));

    expect(saved.isSuccess, isTrue);
    expect(repository.savedTemplates, hasLength(1));
    expect(repository.savedTemplates.single.name, 'Lunch Box');
  });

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
    Future<PreparedMealTemplateSaveResult> saveFromMeal(
      ProviderContainer container,
      PreparedMeal meal,
    ) => container
        .read(preparedMealTemplatesControllerProvider.notifier)
        .saveTemplateFromMeal(meal);

    Future<PreparedMealTemplateSaveResult> saveImported(
      ProviderContainer container,
      PreparedMealRecipeImport recipe, {
      String name = '',
      int? portions,
    }) => container
        .read(preparedMealTemplatesControllerProvider.notifier)
        .saveImportedRecipeTemplate(
          importedRecipe: recipe,
          name: name,
          totalPortions: portions,
        );

    Future<bool> delete(ProviderContainer container, String id) => container
        .read(preparedMealTemplatesControllerProvider.notifier)
        .deleteTemplate(id);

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

    group('saveTemplateFromMeal', () {
      final invalid = <String, PreparedMeal>{
        'empty name': _templateMeal(id: 'm', name: ''),
        'blank name': _templateMeal(id: 'm', name: '   '),
        'no components': _templateMeal(
          id: 'm',
          name: 'Soup',
        ).copyWith(components: const <PreparedMealComponent>[]),
        'zero portions': _templateMeal(
          id: 'm',
          name: 'Soup',
        ).copyWith(totalPortions: 0, remainingPortions: 0),
      };
      for (final entry in invalid.entries) {
        test('${entry.key} is invalidInput and writes nothing', () async {
          final (:container, :repo) = start(templates: [stored]);

          final result = await saveFromMeal(container, entry.value);

          expect(result.isSuccess, isFalse);
          expect(
            result.failureReason,
            PreparedMealTemplateSaveFailureReason.invalidInput,
          );
          expect(repo.writeCount, 0);
          expect(repo.templates, [stored]);
        });
      }

      test('a failing write is saveFailed and keeps the stored list', () async {
        final (:container, :repo) = start(templates: [stored]);
        repo.failWrites = true;

        final result = await saveFromMeal(
          container,
          _templateMeal(id: 'm', name: 'Soup'),
        );

        expect(result.isSuccess, isFalse);
        expect(result.templateId, isNull);
        expect(
          result.failureReason,
          PreparedMealTemplateSaveFailureReason.saveFailed,
        );
        expect(repo.templates, [stored]);
      });

      test('stores exactly the meal as a template, others untouched', () async {
        final (:container, :repo) = start(templates: [stored]);
        final meal = _templateMeal(id: 'm', name: ' Soup ');

        final result = await saveFromMeal(container, meal);

        expect(result.isSuccess, isTrue);
        final id = result.templateId!;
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

    group('saveImportedRecipeTemplate', () {
      Future<String> savedName(
        PreparedMealRecipeImport imported, {
        String name = '',
      }) async {
        final (:container, :repo) = start();
        final result = await saveImported(container, imported, name: name);
        expect(result.isSuccess, isTrue);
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
        // String url, so invalidInput can not happen and the template is
        // stored with an empty name.
        final (:container, :repo) = start();

        final result = await saveImported(
          container,
          recipe(url: '', title: ''),
        );

        expect(result.isSuccess, isTrue);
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

        final result = await saveImported(
          container,
          recipe(
            imageUrl: 'https://example.com/p.jpg',
            ingredients: const ['200 g Nudeln', 'Salz'],
            instructions: const ['Kochen.', 'Abgießen.'],
          ),
          name: 'Nudeln',
          portions: 3,
        );

        expect(result.isSuccess, isTrue);
        expect(repo.writeCount, 1);
        expect(repo.templates, hasLength(2));
        expect(repo.templates, contains(stored));
        final template = repo.templates.firstWhere(
          (template) => template.id == result.templateId,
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
        // createdAt comes from DateTime.now() here, not from clockProvider.
        expect(template.createdAt, template.updatedAt);
      });

      test('a failing write is saveFailed and keeps the stored list', () async {
        final (:container, :repo) = start(templates: [stored]);
        repo.failWrites = true;

        final result = await saveImported(container, recipe());

        expect(result.isSuccess, isFalse);
        expect(
          result.failureReason,
          PreparedMealTemplateSaveFailureReason.saveFailed,
        );
        expect(repo.templates, [stored]);
      });
    });

    group('deleteTemplate', () {
      final other = _templateMeal(id: 'other', name: 'Other');

      test('a blank id is false and writes nothing', () async {
        final (:container, :repo) = start(templates: [stored]);

        expect(await delete(container, '  '), isFalse);
        expect(await delete(container, ''), isFalse);

        expect(repo.writeCount, 0);
        expect(repo.templates, [stored]);
      });

      test('an unknown id is false and writes nothing', () async {
        final (:container, :repo) = start(templates: [stored]);

        expect(await delete(container, 'unknown'), isFalse);

        expect(repo.writeCount, 0);
        expect(repo.templates, [stored]);
      });

      test('a known id is true and removes only that template', () async {
        final (:container, :repo) = start(templates: [stored, other]);

        expect(await delete(container, 'stored'), isTrue);

        expect(repo.writeCount, 1);
        expect(repo.templates, [other]);
      });

      test('a failing write is false and keeps the stored list', () async {
        final (:container, :repo) = start(templates: [stored, other]);
        repo.failWrites = true;

        expect(await delete(container, 'stored'), isFalse);

        expect(repo.templates, [stored, other]);
      });
    });
  });
}
