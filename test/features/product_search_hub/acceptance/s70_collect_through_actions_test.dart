// K13 (U14): while something is collected, the two actions above the bar still
// work: what they make joins the collection beside what is there, the diary
// stays empty until "Ins Tagebuch", and cancelling keeps the collection.
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_ai_search_page.dart';

import 'collect_scenario.dart';
import 'round2_harness.dart';
import 'search_hub_scenario.dart';

/// An AI that estimates "Nudeln mit Pesto" for every description.
class _Estimates implements FoodEstimateRepository {
  @override
  Future<List<FoodEstimatePhoto>> loadPhotos({
    required bool fromCamera,
  }) async => const [];

  @override
  Future<FoodEstimate> loadEstimate({
    required String description,
    required List<FoodEstimatePhoto> photos,
  }) async => const FoodEstimate(
    name: 'Nudeln mit Pesto',
    portionGrams: 400,
    kcalLean: 600,
    kcalRich: 900,
    per100: GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
      per100Kcal: 180,
      per100Fat: 7,
      per100SaturatedFat: 1,
      per100Carbs: 22,
      per100Sugar: 2,
      per100Fiber: 2,
      per100Protein: 6,
      per100Salt: 0.8,
    ),
    ingredients: [
      FoodEstimateIngredient(name: 'Nudeln', grams: 300, kcal: 450),
    ],
  );
}

Future<void> _fill(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  for (final way in ['Essen', 'Vorrat']) {
    for (final (action, name) in [
      (aiActionKey, 'Mit KI schätzen'),
      (ownActionKey, 'Selbst eintragen'),
    ]) {
      searchTest('K13 (U14): $way, with Apfel collected, "$name" opens and '
          'cancelling it keeps the collection; the diary stays empty', (
        tester,
      ) async {
        final app = await openCollecting(
          tester,
          ways[way]!,
          vorrat: [vorratFood('Skyr', manual: true)],
        );
        await typeSearch(tester, 'Skyr');
        await collectFood(tester, way, 'Skyr');
        expect(barOf(1), findsWidgets);

        await tester.tap(find.byKey(action));
        await settle(tester);
        expect(
          find.byKey(action),
          findsNothing,
          reason: 'the page of "$name" opened over the search',
        );

        await phoneBack(tester);
        expect(
          find.byKey(action),
          findsOneWidget,
          reason: 'back on the search',
        );
        expect(barOf(1), findsWidgets, reason: 'Apfel is still collected');
        expect(app.diary.entries, isEmpty);
        expect(app.vorrat.items, hasLength(1), reason: 'only the own pack');
      });
    }
  }

  searchTest('K13 (U14): Essen, with Skyr collected, "Mit KI schätzen" and '
      'its estimate joins the collection beside Skyr; the diary stays '
      'empty', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      vorrat: [vorratFood('Skyr', manual: true)],
      moreOverrides: [
        foodEstimateRepositoryProvider.overrideWithValue(_Estimates()),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');

    await tester.tap(find.byKey(aiActionKey));
    await settle(tester);
    await tester.enterText(
      find.byKey(ManualProductAiSearchPage.descriptionKey),
      'Nudeln mit Pesto',
    );
    await tester.pump();
    await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
    await settle(tester);
    // The estimate is confirmed on its page (its main button).
    await tester.tap(find.text('Ins Tagebuch').last);
    await settle(tester);

    expect(barOf(2), findsWidgets, reason: 'Skyr and the estimated food');
    expect(app.diary.entries, isEmpty, reason: 'nothing in the diary yet');

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(
      app.diary.entries.map((e) => e.name),
      unorderedEquals(['Skyr', 'Nudeln mit Pesto']),
    );
  });

  searchTest('K13 (U14): Essen, with Skyr collected, "Selbst eintragen" and '
      'a new product joins the collection beside Skyr; the diary stays '
      'empty', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      vorrat: [vorratFood('Skyr', manual: true)],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');

    await tester.tap(find.byKey(ownActionKey));
    await settle(tester);
    await _fill(tester, 'receipt_review_manual_name_field', 'Hafergrütze');
    await tester.tap(
      find.byKey(const Key('receipt_review_manual_no_barcode_checkbox')),
    );
    await tester.pump();
    await _fill(tester, 'receipt_review_manual_weight_field', '500');
    // The unit button picks the first unit: grams.
    await tester.tap(
      find.byKey(const Key('receipt_review_manual_weight_unit_field')),
    );
    await tester.pump();
    await _fill(tester, 'receipt_review_manual_kcal_field', '360');
    await _fill(tester, 'receipt_review_manual_fat_field', '6');
    await _fill(tester, 'receipt_review_manual_saturated_fat_field', '1');
    await _fill(tester, 'receipt_review_manual_carbs_field', '60');
    await _fill(tester, 'receipt_review_manual_sugar_field', '1');
    await _fill(tester, 'receipt_review_manual_protein_field', '12');
    await _fill(tester, 'receipt_review_manual_salt_field', '0.1');
    await tester.tap(
      find.byKey(const Key('receipt_review_manual_save_button')),
    );
    await settle(tester);

    // The page of the new product asks what to do with it; its main button
    // confirms it.
    await tester.tap(find.text('Ins Tagebuch').last);
    await settle(tester);

    expect(barOf(2), findsWidgets, reason: 'Skyr and the new product');
    expect(app.diary.entries, isEmpty, reason: 'nothing in the diary yet');
  });
}
