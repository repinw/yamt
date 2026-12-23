// K23, K26, K30 (S64): the diary gets the exact amount, not one rounded to
// whole grams, and the bar and the diary show the same kcal. The Vorrat
// keeps whole units, as today. A portion chosen on the page of a food
// ("2 Stück") keeps its count and its label on the diary entry.
import 'package:flutter/widgets.dart' show ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_count_wheel.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

const ValueKey<String> _confirmKey = ValueKey(
  'inventory_item_amount_dialog_confirm_button',
);

Future<CollectApp> _skyrHit(WidgetTester tester) async {
  final app = await openCollecting(
    tester,
    essen,
    hits: [
      hit(
        'Skyr',
        brand: 'Milbona',
        size: '500 g',
        serving: 37.5,
        nutrition: fullLabel(400),
      ),
    ],
  );
  await typeSearch(tester, 'Skyr');
  await collect(tester, 'Milbona');
  return app;
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.textContaining('Ins Tagebuch').first);
  await settle(tester);
}

void main() {
  searchTest('S64: a brand hit with a serving of 37.5 g: the diary holds '
      '37.5 g and the 150 kcal of the bar', (tester) async {
    final app = await _skyrHit(tester);
    expect(find.text('150 kcal'), findsOneWidget, reason: 'the bar');

    await _save(tester);

    final entry = app.diary.entries.single;
    expect(entry.consumedAmount, 37.5, reason: 'not rounded to 38');
    expect(entry.totalKcal, closeTo(150, 0.01), reason: 'as the bar said');
  });

  searchTest('S64: "12,5" typed in the list: the diary holds 12.5 g', (
    tester,
  ) async {
    final app = await _skyrHit(tester);
    await openList(tester, 1);
    await tester.tap(find.bySemanticsLabel('Menge Skyr ändern'));
    await settle(tester);
    await typeInSheet(tester, '12,5');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect(find.textContaining('50 kcal'), findsWidgets, reason: 'the list');

    await _save(tester);

    final entry = app.diary.entries.single;
    expect(entry.consumedAmount, 12.5);
    expect(entry.totalKcal, closeTo(50, 0.01));
  });

  searchTest('S64: an own pack with a serving of 37.5 g: the diary holds '
      '37.5 g, the Vorrat whole grams', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      vorrat: [vorratFood('Skyr', serving: 37.5)],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');
    await _save(tester);

    final entry = app.diary.entries.single;
    expect(entry.consumedAmount, 37.5);
    expect(entry.totalKcal, closeTo(22.5, 0.01), reason: '60 kcal per 100 g');
    final left = app.vorrat.items.single.currentAmount;
    expect(left, inInclusiveRange(462, 463), reason: 'whole grams');
  });

  searchTest('S64: "12,5" typed for an own pack: the diary holds 12.5 g', (
    tester,
  ) async {
    final app = await openCollecting(
      tester,
      essen,
      vorrat: [vorratFood('Skyr', serving: 150)],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');
    await openList(tester, 1);
    await tester.tap(find.bySemanticsLabel('Menge Skyr ändern'));
    await settle(tester);
    await typeInSheet(tester, '12,5');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    await _save(tester);

    expect(app.diary.entries.single.consumedAmount, 12.5);
    expect(
      app.vorrat.items.single.currentAmount,
      inInclusiveRange(487, 488),
      reason: 'the Vorrat keeps whole grams',
    );
  });

  searchTest('S64: a food taken on its page as "2 Stück" keeps the count '
      'and the label on the entry', (tester) async {
    final piece = OffProductSearchResult(
      code: 'riegel',
      name: 'Riegel',
      brand: 'Corny',
      servingSize: '1 Stück (25 g)',
      servingQuantity: 25,
      servingQuantityUnit: 'g',
      packageWeight: '125 g',
      score: 1,
      nutrition: fullLabel(400),
    );
    final app = await openCollecting(
      tester,
      essen,
      hits: [
        hit('Apfel', brand: 'Vergro', nutrition: fullLabel(58)),
        piece,
      ],
    );
    // Something is collected, so that the page only adds to the collection.
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await typeSearch(tester, 'Riegel');
    await tester.tap(
      find.descendant(of: rowOf('Corny'), matching: find.text('Corny')).first,
    );
    await settle(tester);
    final wheel = find.byKey(EatCountWheel.wheelKey);
    await tester.ensureVisible(wheel);
    await tester.tap(wheel);
    await settle(tester);
    await tester.enterText(find.byKey(EatCountWheel.fieldKey), '2');
    await tester.tap(find.byKey(EatCountWheel.doneKey));
    await settle(tester);
    await tester.tap(find.byKey(_confirmKey));
    await settle(tester);
    await _save(tester);

    final entry = app.diary.entries.firstWhere((e) => e.name == 'Riegel');
    expect(entry.consumedAmount, 50, reason: '2 Stück of 25 g');
    expect(entry.portionAmount, 25, reason: 'one portion is 25 g');
    expect(entry.consumedAmount / entry.portionAmount!, 2, reason: '2 Stück');
    expect(entry.portionLabel, 'Stück', reason: 'the label stays');
  });

  searchTest('S64: "12,5" typed, planned for a later day: the plan holds '
      '12.5 g and its kcal', (tester) async {
    final app = await openCollecting(
      tester,
      ProductSearchHubRouteArgs.diary(
        preselectedMealType: MealType.lunch,
        preselectedLoggedAt: DateTime(2026, 12, 24, 12),
      ),
      hits: [
        hit(
          'Skyr',
          brand: 'Milbona',
          size: '500 g',
          serving: 37.5,
          nutrition: fullLabel(400),
        ),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Milbona');
    await openList(tester, 1);
    await tester.tap(find.bySemanticsLabel('Menge Skyr ändern'));
    await settle(tester);
    await typeInSheet(tester, '12,5');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    await tester.tap(find.textContaining('Einplanen').first);
    await settle(tester);

    expect(app.diary.entries, isEmpty, reason: 'planned, not eaten');
    final plan = app.planned.plans.single;
    expect(plan.consumedAmount, 12.5, reason: 'not rounded');
    expect(plan.totalKcal, closeTo(50, 0.01), reason: '400 kcal per 100 g');
  });
}
