import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/serialized_mutation_queue.dart';
import 'package:yamt/features/inventory/application/prepared_meal_mutation_service.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_entry_row.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/fake_meal_stock_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/no_last_cook.dart';
import '../../kochmodus/application/cook_services_harness.dart';
import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';

// K101 (inventory): a meal from the cooking mode reads "Gekocht" in the
// Vorrat, never "Kombiniert" and never "Aus Rezept". The tests cook through
// the real finish of a cooking, then look at the row of the stored meal in
// the Vorrat.
final _now = DateTime.utc(2026, 12, 24, 12);

String _mealId(String potId) => '${buildCookRun().cookingId}-$potId';

CookPotChoice _pots(List<CookPot> pots) =>
    CookPotsChosen(pots: pots, inCans: false);

CookMealDraft _gross(String pot, String name, int count) => CookMealDraft(
  potId: pot,
  name: name,
  count: count,
  inPieces: false,
  grossWeight: 1800,
);

final List<CookRunLine> _rice = [
  textLine('line-0', '300 g Reis', settlement: assigned({'rice': 300})),
];

Future<void> _pump(WidgetTester tester, PreparedMeal meal) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(extensions: const [FoodLabelColors.dark]),
        home: Scaffold(
          body: InventoryEntryRow(
            entry: InventoryMealEntry(meal),
            pictureWidth: 64,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  late CookHarness harness;
  late CookRunFinishService service;

  setUp(() async {
    harness = await CookHarness.open();
    service = CookRunFinishService(
      runs: harness.runs,
      inventory: harness.inventory,
      meals: harness.meals,
      templates: harness.templates,
      clock: () => _now,
      lastCook: noLastCook(),
      utensils: FakeKitchenUtensilRepository(),
    );
    await harness.stock([stockItem('rice', 800)]);
  });

  // Finishes [run] and returns the stored meal of [pot].
  Future<PreparedMeal> cook(CookRun run, {String pot = 'pot-a'}) async {
    await harness.start(run);
    await service.finish(run.id);
    await harness.settle();
    return (await harness.storedMeal(_mealId(pot)))!;
  }

  Future<void> expectRow(
    WidgetTester tester,
    PreparedMeal meal,
    String text,
  ) async {
    await tester.runAsync(() async {});
    await _pump(tester, meal);
    expect(find.text(text), findsOneWidget);
    expect(find.textContaining('Kombiniert'), findsNothing);
    expect(find.textContaining('Aus Rezept'), findsNothing);
  }

  testWidgets('K101: cooked from the recipe, 3 portions, none eaten: '
      '"Gekocht · 3 von 3 Portionen"', (tester) async {
    final meal = (await tester.runAsync(
      () => cook(
        buildCookRun(
          step: CookRunStep.portion,
          pots: _pots(const [cookPotA]),
          meals: [_gross('pot-a', 'Hack-Spitzkohl-Pfanne mit Reis', 3)],
          lines: _rice,
        ),
      ),
    ))!;

    await expectRow(tester, meal, 'Gekocht · 3 von 3 Portionen');
  });

  testWidgets('K101: the same, one portion eaten: "Gekocht · 2 von 3 '
      'Portionen"', (tester) async {
    final meal = (await tester.runAsync(
      () => cook(
        buildCookRun(
          step: CookRunStep.portion,
          pots: _pots(const [cookPotA]),
          meals: [_gross('pot-a', 'Hack-Spitzkohl-Pfanne mit Reis', 3)],
          lines: _rice,
        ),
      ),
    ))!;

    await expectRow(
      tester,
      meal.copyWith(remainingPortions: 2),
      'Gekocht · 2 von 3 Portionen',
    );
  });

  testWidgets('K101: "Ohne Topf", 6 pieces: "Gekocht · 6 von 6 Stück"', (
    tester,
  ) async {
    final meal = (await tester.runAsync(
      () => cook(
        buildCookRun(
          step: CookRunStep.portion,
          pots: const CookCounted(),
          meals: const [
            CookMealDraft(
              potId: countedMealPotId,
              name: 'Kekse',
              count: 6,
              inPieces: true,
              grossWeight: null,
            ),
          ],
          lines: _rice,
        ),
        pot: countedMealPotId,
      ),
    ))!;

    await expectRow(tester, meal, 'Gekocht · 6 von 6 Stück');
  });

  testWidgets('K101: free cooking, 2 portions: "Gekocht · 2 von 2 '
      'Portionen"', (tester) async {
    final meal = (await tester.runAsync(
      () => cook(
        freeRun(_rice, pots: _pots(const [cookPotA])).copyWith(
          step: CookRunStep.portion,
          meals: [_gross('pot-a', 'Frei', 2)],
        ),
      ),
    ))!;

    await expectRow(tester, meal, 'Gekocht · 2 von 2 Portionen');
  });

  testWidgets('K101: two pots, two meals, 2 portions each: each "Gekocht · 2 '
      'von 2 Portionen"', (tester) async {
    final meals = (await tester.runAsync(() async {
      final first = await cook(
        buildCookRun(
          step: CookRunStep.portion,
          pots: _pots(const [cookPotA, cookPotB]),
          meals: [_gross('pot-a', 'Eintopf', 2), _gross('pot-b', 'Suppe', 2)],
          lines: [
            textLine(
              'line-0',
              '300 g Reis',
              settlement: assigned({'rice': 300}),
              potId: 'pot-a',
            ),
            textLine(
              'line-1',
              '200 g Reis',
              settlement: assigned({'rice': 200}),
              potId: 'pot-b',
            ),
          ],
        ),
      );
      return [first, (await harness.storedMeal(_mealId('pot-b')))!];
    }))!;

    for (final meal in meals) {
      await expectRow(tester, meal, 'Gekocht · 2 von 2 Portionen');
    }
  });

  testWidgets('K101: "Anders teilen" does not change the word', (tester) async {
    final meal = (await tester.runAsync(
      () => cook(
        buildCookRun(
          step: CookRunStep.portion,
          pots: _pots(const [cookPotA]),
          meals: [_gross('pot-a', 'Eintopf', 4)],
          lines: _rice,
        ),
      ),
    ))!;

    final meals = FakePreparedMealRepository(meals: [meal]);
    final vorrat = FakeInventoryItemRepository(const []);
    final mutations = PreparedMealMutationService(
      queue: SerializedMutationQueue(),
      meals: meals,
      inventory: vorrat,
      stock: FakeMealStockRepository(items: vorrat, meals: meals),
      actor: null,
      ingredientParser: const TemplateIngredientParser(),
      clock: () => _now,
      lastCook: noLastCook(),
    );

    await tester.runAsync(
      () => mutations.splitPreparedMeal(mealId: meal.id, portions: 3),
    );
    final split = meals.meals.single;
    await expectRow(tester, split, 'Gekocht · 3 von 3 Portionen');
    // One portion eaten, then its entry deleted and the portion put back.
    await expectRow(
      tester,
      split.copyWith(remainingPortions: 2),
      'Gekocht · 2 von 3 Portionen',
    );
    await expectRow(
      tester,
      split.copyWith(remainingPortions: 3),
      'Gekocht · 3 von 3 Portionen',
    );
  });

  testWidgets('K101: combined from Vorrat items, not in the cooking mode: '
      '"Kombiniert · 2 von 2 Portionen", as today', (tester) async {
    final meal = PreparedMeal(
      id: 'combined',
      name: 'Gemischt',
      totalPortions: 2,
      remainingPortions: 2,
      totalKcal: 400,
      totalProtein: 20,
      totalCarbs: 40,
      totalFat: 10,
      createdAt: DateTime(2026, 9),
      updatedAt: DateTime(2026, 9),
      components: const [],
    );

    await _pump(tester, meal);

    expect(find.text('Kombiniert · 2 von 2 Portionen'), findsOneWidget);
  });
}
