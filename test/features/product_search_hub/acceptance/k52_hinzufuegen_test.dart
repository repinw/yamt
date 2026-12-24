// K52 (S78, S79, Fund F5): while something is collected, the page that
// confirms a single food has the main button "Hinzufügen" and no "Planen".
// While nothing is collected the page is as today.
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show PopupMenuButton;
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/features/product_search_hub/data/food_estimate_repository.dart';

import 'acceptance_harness.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

/// A label with every nutrient, so that a tap opens the eat page and not the
/// editor.
const _complete = GlobalFoodNutrition(
  qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
  per100Kcal: 117,
  per100Protein: 3,
  per100Carbs: 25,
  per100Fat: 1,
  per100Salt: 0.1,
  per100SaturatedFat: 0.2,
  per100Sugar: 1,
  per100Fiber: 2,
);

List<OffProductSearchResult> _hits() => [
  foodHit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
  foodHit('Reis', brand: 'Uncle', serving: 160, nutrition: _complete),
];

/// Taps the row of the brand hit [brand] on its name.
Future<void> _tapRow(WidgetTester tester, String brand) async {
  final row = rowWith(brand);
  expect(row, findsOneWidget, reason: 'the row of $brand');
  await tester.tap(
    find.descendant(of: row, matching: find.textContaining(brand)).first,
  );
  await settle(tester);
}

void _expectNoOldButtons() {
  expect(find.text('Ins Tagebuch'), findsNothing, reason: 'not "Ins Tagebuch"');
  expect(find.textContaining('In Vorrat'), findsNothing);
  expect(find.text('Planen'), findsNothing);
  expect(find.text('Einplanen'), findsNothing);
  // Round 5, A3: "Noch etwas" is only for the first food, while nothing is
  // collected.
  expect(find.text('Noch etwas'), findsNothing);
}

void main() {
  searchTest('K52: Essen, Apfel collected, a tap on the row "Reis": the page '
      'says "Hinzufügen", no "Ins Tagebuch", no "Planen"; the button puts '
      'Reis on the list', (tester) async {
    await openCollecting(tester, essen, hits: _hits());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await typeSearch(tester, 'Reis');
    await _tapRow(tester, 'Uncle');

    expect(find.byKey(const Key('eat_page_amount_field')), findsOneWidget);
    expect(find.text('Hinzufügen'), findsOneWidget, reason: 'the main button');
    _expectNoOldButtons();
    await tester.tap(find.text('Hinzufügen'));
    await settle(tester);
    expect(barOf(2), findsWidgets, reason: 'Apfel and Reis are collected');
  });

  searchTest('K52: Essen, nothing collected, a tap on the row: the page is '
      'as today, "Ins Tagebuch" and no "Hinzufügen"', (tester) async {
    await openCollecting(tester, essen, hits: _hits());
    await typeSearch(tester, 'Reis');
    await _tapRow(tester, 'Uncle');

    expect(find.byKey(const Key('eat_page_amount_field')), findsOneWidget);
    expect(find.text('Ins Tagebuch'), findsOneWidget);
    expect(find.text('Hinzufügen'), findsNothing);
  });

  searchTest('K52: Essen, Apfel collected, the page after "Mit KI '
      'schätzen" says "Hinzufügen"', (tester) async {
    await openCollecting(
      tester,
      essen,
      hits: _hits(),
      moreOverrides: [
        foodEstimateRepositoryProvider.overrideWithValue(
          const FixedEstimates(),
        ),
      ],
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await askTheAi(tester);

    expect(find.text('Hinzufügen'), findsOneWidget, reason: 'the main button');
    _expectNoOldButtons();
  });

  searchTest('K52: Essen, Apfel collected, the page after "Selbst '
      'eintragen" and "Erstellen" says "Hinzufügen" (Fund F5)', (tester) async {
    await openCollecting(tester, essen, hits: _hits());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await enterOwnFood(tester, 'Hafergrütze');

    expect(find.text('Hinzufügen'), findsOneWidget, reason: 'the main button');
    _expectNoOldButtons();
  });

  searchTest('K52: Essen, Apfel collected, Fr. 25. Dez. chosen on the page '
      'of "Reis": "Hinzufügen", never "Einplanen"', (tester) async {
    await openCollecting(tester, essen, hits: _hits());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await typeSearch(tester, 'Reis');
    await _tapRow(tester, 'Uncle');
    await tester.tap(find.byKey(EatWhenMenu.buttonKey).last);
    await settle(tester);
    await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
    await settle(tester);
    await tester.tap(find.text('25'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await settle(tester);

    expect(
      tester
          .widget<PopupMenuButton<Object>>(
            find.byKey(EatWhenMenu.buttonKey).last,
          )
          .tooltip,
      matches(RegExp(r'25\.\s*Dez')),
      reason: 'the day really changed to the 25th',
    );
    expect(find.text('Hinzufügen'), findsOneWidget);
    _expectNoOldButtons();
  });

  searchTest('K52: Vorrat, Apfel collected, the page of a row says '
      '"Hinzufügen" and not "In Vorrat (…)"', (tester) async {
    await openCollecting(
      tester,
      ways['Vorrat']!,
      off: await serverWith(
        raw: [serverReisRoh],
        hits: [
          // A package size, so that the plus joins it without a question
          // (K33, K36).
          foodHit(
            'Apfel',
            brand: 'Vergro',
            size: '500 g',
            serving: 90,
            nutrition: fullLabel(58),
          ),
          ..._hits().skip(1),
        ],
        perWord: true,
      ),
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    expect(
      find.textContaining('Wie viel'),
      findsNothing,
      reason: 'no question',
    );
    expect(barOf(1), findsWidgets, reason: 'Apfel is collected');
    await typeSearch(tester, 'Reis');
    await _tapRow(tester, 'Uncle');

    expect(find.text('Hinzufügen'), findsOneWidget, reason: 'the main button');
    expect(find.textContaining('In Vorrat'), findsNothing);
    expect(find.text('Planen'), findsNothing);
  });
}
