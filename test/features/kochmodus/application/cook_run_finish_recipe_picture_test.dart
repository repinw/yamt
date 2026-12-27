// What "Fertig" hands to the end page and to the meals (#1043): the recipe of
// the cooking (`CookFinishSummary.recipeId`, K48/FF2) and the picture of the
// meals (`cookedMealPicture`: the recipe's own picture wins, the run's is the
// fallback, a failing read never stops the cooking).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/kochmodus/application/cook_run_meal.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/no_last_cook.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import 'cook_services_harness.dart';

final _now = DateTime.utc(2026, 12, 24, 12);

const _pot = CookMealDraft(
  potId: 'pot-a',
  name: 'Eintopf',
  count: 4,
  inPieces: false,
  grossWeight: 2400,
);

// A template repository that cannot be read.
class _UnreadableTemplates extends FakePreparedMealTemplateRepository {
  @override
  Stream<List<PreparedMeal>> watchAll() =>
      Stream<List<PreparedMeal>>.error(StateError('offline'));
}

CookRun _withPicture(CookRun run, {String? assetId, String? url}) =>
    CookRun.fromJson({
      ...run.toJson(),
      'image_asset_id': assetId,
      'image_url': url,
    });

PreparedMeal _recipe({String? assetId, String? url}) => PreparedMeal(
  id: 't1',
  name: 'Eintopf',
  totalPortions: 4,
  remainingPortions: 0,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: _now,
  updatedAt: _now,
  components: const [],
  recipeIngredients: const ['300 g Reis'],
  imageAssetId: assetId,
  imageUrl: url,
);

void main() {
  late CookHarness cook;

  setUp(() async {
    cook = await CookHarness.open();
    await cook.stock([stockItem('rice', 800)]);
  });

  CookRunFinishService service() => CookRunFinishService(
    runs: cook.runs,
    inventory: cook.inventory,
    meals: cook.meals,
    templates: cook.templates,
    clock: () => _now,
    lastCook: noLastCook(),
    utensils: FakeKitchenUtensilRepository(),
  );

  CookRun recipeRun() => buildCookRun(
    step: CookRunStep.portion,
    pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
    meals: const [_pot],
    lines: [
      textLine(
        'line-0',
        '300 g Reis',
        settlement: assigned({'rice': 300}),
        potId: 'pot-a',
      ),
    ],
  );

  CookRun freeCooking({required bool toCookbook}) =>
      freeRun([
        textLine(
          'line-0',
          '300 g Reis',
          settlement: assigned({'rice': 300}),
          potId: 'pot-a',
        ),
      ], pots: CookPotsChosen(pots: const [cookPotA], inCans: false)).copyWith(
        step: CookRunStep.portion,
        meals: const [_pot],
        toCookbook: toCookbook,
      );

  Future<CookFinishSummary> finish(CookRun run) async {
    await cook.start(run);
    final summary = await service().finish(run.id);
    await cook.settle();
    return summary;
  }

  group('K48/FF2: the recipe of the finished cooking', () {
    test('a recipe run names its recipe', () async {
      final summary = await finish(recipeRun());

      expect(summary.recipeId, 't1');
    });

    test('free cooking with "Ins Kochbuch" names the new recipe '
        '`cookbook-<cookingId>`', () async {
      final run = freeCooking(toCookbook: true);

      final summary = await finish(run);

      expect(summary.inCookbook, isTrue);
      expect(summary.recipeId, 'cookbook-${run.cookingId}');
    });

    test('free cooking without "Ins Kochbuch" names no recipe', () async {
      final summary = await finish(freeCooking(toCookbook: false));

      expect(summary.recipeId, isNull);
    });
  });

  group('the picture of the cooked meals', () {
    test("the recipe's picture wins over the one the run took along", () async {
      cook.templates = FakePreparedMealTemplateRepository(
        templates: [_recipe(assetId: 'recipe-asset')],
      );
      final run = _withPicture(
        recipeRun(),
        assetId: 'run-asset',
        url: 'https://example.test/run.jpg',
      );

      final summary = await finish(run);

      final meal = summary.meals.single;
      expect(meal.imageAssetId, 'recipe-asset');
      expect(meal.imageUrl, isNull);
      final stored = await cook.storedMeal(meal.id);
      expect(stored!.imageAssetId, 'recipe-asset');
    });

    test('a photo added to the recipe while cooking reaches the meal, not '
        "the run's old link", () async {
      cook.templates = FakePreparedMealTemplateRepository(
        templates: [_recipe(url: 'https://example.test/new-photo.jpg')],
      );
      final run = _withPicture(
        recipeRun(),
        url: 'https://example.test/run.jpg',
      );

      final summary = await finish(run);

      expect(
        summary.meals.single.imageUrl,
        'https://example.test/new-photo.jpg',
      );
    });

    test(
      "a recipe without a picture leaves the run's as the fallback",
      () async {
        cook.templates = FakePreparedMealTemplateRepository(
          templates: [_recipe()],
        );
        final run = _withPicture(
          recipeRun(),
          assetId: 'run-asset',
          url: 'https://example.test/run.jpg',
        );

        final summary = await finish(run);

        final meal = summary.meals.single;
        expect(meal.imageAssetId, 'run-asset');
        expect(meal.imageUrl, 'https://example.test/run.jpg');
      },
    );

    test("a recipe that is gone leaves the run's picture", () async {
      final run = _withPicture(
        recipeRun(),
        url: 'https://example.test/run.jpg',
      );

      final summary = await finish(run);

      expect(summary.meals.single.imageUrl, 'https://example.test/run.jpg');
    });

    test('a failing read of the recipes is harmless: the cooking ends with '
        "the run's picture", () async {
      cook.templates = _UnreadableTemplates();
      final run = _withPicture(
        recipeRun(),
        url: 'https://example.test/run.jpg',
      );

      final summary = await finish(run);

      expect(summary.meals.single.imageUrl, 'https://example.test/run.jpg');
      expect(await cook.mealCount(), 1);
    });

    test(
      'cookedMealPicture alone: free cooking has no recipe to ask',
      () async {
        final run = _withPicture(
          freeCooking(toCookbook: false),
          assetId: 'run-asset',
        );

        final picture = await cookedMealPicture(run, cook.templates);

        expect(picture.assetId, 'run-asset');
      },
    );
  });
}
