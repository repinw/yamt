// F7 (the rows without a last cooking) and F17: every Fassung shows its own
// values, a Fassung without values shows none, and the AI is asked once per
// Fassung. Through the providers of the page, no widgets.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import 'shown_harness.dart';
import 'shown_page.dart';

void main() {
  // Per portion: the Original 332 kcal, "Mit Hähnchenhack" 230, "Mit Reis"
  // 283; the protein is a tenth, the carbs a twentieth, the fat a
  // fortieth of the kcal (see the fixtures).
  const near = 0.5;

  Future<NutritionFacts?> factsOf(ShownApp app) async {
    return (await shownPortion(app))?.facts;
  }

  void expectValues(NutritionFacts? facts, double kcal) {
    expect(facts, isNotNull);
    expect(facts!.kcal, closeTo(kcal, near));
    expect(facts.protein, closeTo(kcal / 10, near));
    expect(facts.carbs, closeTo(kcal / 20, near));
    expect(facts.fat, closeTo(kcal / 40, near));
    // The estimate brings four values; the others are unknown, never 0.
    expect(facts.saturatedFat, isNull);
    expect(facts.polyunsaturatedFat, isNull);
    expect(facts.sugar, isNull);
    expect(facts.fiber, isNull);
    expect(facts.salt, isNull);
  }

  group('F7: every Fassung shows its own values', () {
    test(
      'the Original shows its estimate, with "≈" and nothing open',
      () async {
        final app = await ShownApp.open(versions: [hackVersion()]);
        final portion = (await shownPortion(app))!;
        expectValues(portion.facts, 332);
        expect(portion.estimated, isTrue);
        expect(portion.openLines, 0);
      },
    );

    test('a Fassung with fewer lines shows its own estimate', () async {
      final app = await ShownApp.open(versions: [hackVersion()]);
      controllerOf(app).showVersion('v-hack');
      expectValues(await factsOf(app), 230);
    });

    test('a Fassung with more lines and other portions shows its own '
        'estimate', () async {
      final app = await ShownApp.open(versions: [reisVersion()]);
      controllerOf(app).showVersion('v-reis');
      expectValues(await factsOf(app), 283);
    });

    test('the view has the estimate of the shown Fassung, saved stays the '
        "Original's", () async {
      final app = await ShownApp.open(versions: [hackVersion()]);
      controllerOf(app).showVersion('v-hack');
      final view = (await loaded(
        app.container,
        recipeViewProvider(recipeId, 'de'),
      ))!;
      expect(view.estimate?.kcal, closeTo(230, near));
      expect(view.portionFacts?.kcal, closeTo(230, near));
      expect(view.saved.recipeEstimate?.kcal, closeTo(332, near));
      expect(view.saved.recipeIngredients, originalLines);
    });

    test('looking at the Original again shows its values unchanged', () async {
      final app = await ShownApp.open(versions: [hackVersion()]);
      controllerOf(app).showVersion('v-hack');
      await factsOf(app);
      controllerOf(app).showVersion(null);
      expectValues(await factsOf(app), 332);
    });

    test("the Kochbuch card keeps the Original's estimate without a "
        'cooking, whatever Fassung the page shows', () async {
      final app = await ShownApp.open(versions: [hackVersion()]);
      controllerOf(app).showVersion('v-hack');
      await factsOf(app);
      final portion = (await cardPortion(app))!;
      expect(portion.values.kcal, closeTo(332, near));
      expect(portion.estimated, isTrue);
    });
  });

  group('F17: a Fassung without values shows none', () {
    test("no value, never 0, never the Original's", () async {
      final app = await ShownApp.open(
        versions: [hackVersion(estimated: false)],
      );
      controllerOf(app).showVersion('v-hack');
      expect(await factsOf(app), isNull);
      final view = (await loaded(
        app.container,
        recipeViewProvider(recipeId, 'de'),
      ))!;
      expect(view.estimate, isNull);
      expect(view.portionFacts, isNull);
      expect(view.saved.recipeEstimate?.kcal, closeTo(332, near));
    });

    test(
      'an Original without an estimate that was never cooked has none',
      () async {
        final app = await ShownApp.open(
          recipes: [originalRecipe(hasEstimate: false)],
        );
        expect(await factsOf(app), isNull);
      },
    );
  });

  group('F17: the AI is asked once for the shown Fassung', () {
    PreparedMeal bare() => originalRecipe(hasEstimate: false);

    test('the page of a Fassung without a fitting estimate asks for that '
        'Fassung only, and the answer lands on it', () async {
      final app = await ShownApp.open(
        versions: [hackVersion(estimated: false)],
      );
      final page = await openPage(app, versionId: 'v-hack');
      expect(page.waits, isTrue);
      await app.settle();

      expect(app.estimates.calls, 1);
      expect(app.estimates.asked.single.lines, hackLines);
      expect(page.waits, isFalse);
      expect((await factsOf(app))!.kcal, 999);
      final stored = await app.store.raw();
      expect(stored, hasLength(1));
      final versions = await app.versions.readAll();
      expect(versions.single.estimate?.kcal, 999);
      expect(
        app.templates.templates.single.recipeEstimate?.kcal,
        closeTo(332, near),
      );
    });

    test('a failed try is not repeated while the app runs, also not after '
        'the page was closed and opened again', () async {
      final app = await ShownApp.open(
        versions: [hackVersion(estimated: false)],
        keepDraft: false,
      );
      app.estimates.failure = Exception('offline');
      var page = await openPage(app, versionId: 'v-hack');
      await app.settle();
      expect(app.estimates.calls, 1);
      expect(page.waits, isFalse, reason: 'it waits for nothing');
      expect(await factsOf(app), isNull);

      await page.close();
      page = await openPage(app, versionId: 'v-hack');
      await app.settle();
      expect(app.estimates.calls, 1);
      expect(page.waits, isFalse);
    });

    test('an unusable answer is not repeated either', () async {
      final app = await ShownApp.open(
        versions: [hackVersion(estimated: false)],
        keepDraft: false,
      );
      app.estimates.failure = const FormatException('no estimate');
      var page = await openPage(app, versionId: 'v-hack');
      await app.settle();
      await page.close();
      page = await openPage(app, versionId: 'v-hack');
      await app.settle();
      expect(app.estimates.calls, 1);
      expect(page.waits, isFalse);
    });

    test('the next start of the app tries again', () async {
      final first = await ShownApp.open(
        versions: [hackVersion(estimated: false)],
        keepDraft: false,
      );
      first.estimates.failure = Exception('offline');
      await openPage(first, versionId: 'v-hack');
      await first.settle();
      expect(first.estimates.calls, 1);

      final again = await ShownApp.open(store: first.store, keepDraft: false);
      await openPage(again, versionId: 'v-hack');
      await again.settle();
      expect(again.estimates.calls, 1);
      expect((await factsOf(again))!.kcal, 999);
    });

    test('a failed Fassung and the Original do not share the state, either '
        'way round', () async {
      // The Fassung has the Original's lines and portions: only its steps
      // differ, so an estimate key of the lines alone would be the same.
      final same = fassung('v-same', lines: originalLines, estimated: false);
      final app = await ShownApp.open(
        recipes: [bare()],
        versions: [same],
        keepDraft: false,
      );
      app.estimates.failure = Exception('offline');

      var page = await openPage(app, versionId: 'v-same');
      await app.settle();
      expect(app.estimates.calls, 1);
      await page.close();

      page = await openPage(app);
      expect(page.waits, isTrue, reason: 'the Original was not tried yet');
      await app.settle();
      expect(app.estimates.calls, 2);
      expect(page.waits, isFalse);
      await page.close();

      // And the failed Original does not stop the Fassung's next page.
      page = await openPage(app, versionId: 'v-same');
      await app.settle();
      expect(app.estimates.calls, 2);
      expect(page.waits, isFalse);
    });

    test('a running cooking of a deleted Fassung asks for nothing', () async {
      final app = await ShownApp.open(
        runs: [runOf(hackLines, versionId: 'v-gone', steps: hackSteps)],
        keepDraft: false,
      );
      await openPage(app);
      await app.settle();
      expect(app.estimates.calls, 0);
      expect(app.assignments.calls, 0);
    });
  });
}
