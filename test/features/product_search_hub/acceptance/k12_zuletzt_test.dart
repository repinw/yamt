import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_search_vorrat.dart';
import 'search_hub_scenario.dart';

void _expectInOrder(String text, List<String> parts) {
  var from = 0;
  for (final part in parts) {
    final at = text.indexOf(part, from);
    expect(at, greaterThanOrEqualTo(0), reason: '"$part" in order in: $text');
    from = at + part.length;
  }
}

void main() {
  searchTest('K12: "Zuletzt" with "je 100 g" at its right, rows with kcal, '
      'F, KH, E and the stock text', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [
        vorratFood(
          'Haferflocken',
          left: 450,
          manual: true,
          weight: '500 g',
          nutrition: const GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.verified,
            per100Kcal: 372,
            per100Fat: 7,
            per100Carbs: 59,
            per100Protein: 13.5,
          ),
        ),
      ],
    );
    final heading = find.text('Zuletzt');
    final per100 = find.text('je 100 g');
    expect(heading, findsOneWidget);
    expect(per100, findsOneWidget);
    expect(
      centerY(tester, per100),
      closeTo(centerY(tester, heading), 2),
      reason: '"je 100 g" stands on the heading line',
    );
    expect(
      tester.getCenter(per100).dx,
      greaterThan(tester.getCenter(heading).dx),
    );

    final text = rowText(tester, rowOf('Haferflocken'));
    expect(text, contains('372 kcal'));
    _expectInOrder(text, ['F 7', 'KH 59', 'E 13,5']);
    expect(text, contains('450 g da'), reason: 'the stock text');
    expect(text, isNot(contains('500 g')), reason: 'stock text beats size');
    expect(plusOf('Haferflocken'), findsOneWidget);
    expect(find.text('Nährwerte verifiziert'), findsNothing);
  });

  searchTest('K12: a food that is not in stock shows its package size, a '
      'drink shows "je 100 ml" on its own row', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [
        vorratFood('Haferflocken', left: 450, manual: true),
        vorratFood(
          'Reis',
          left: 0,
          initial: 400,
          manual: true,
          weight: '400 g',
        ),
        vorratFood(
          'Milch',
          left: 0,
          initial: 1000,
          unit: InventoryAmountUnit.milliliter,
          manual: true,
          weight: '1 l',
          nutrition: label(kcal: 46, fat: 1.5, carbs: 4.8, protein: 3.4),
        ),
      ],
    );
    final reis = rowText(tester, rowOf('Reis'));
    expect(reis, contains('400 g'));
    expect(reis, isNot(contains(' da')));
    expect(find.text('je 100 g'), findsOneWidget);
    expect(find.text('je 100 ml'), findsOneWidget);
    expect(rowText(tester, rowOf('Milch')), contains('je 100 ml'));
  });

  searchTest('K18: "Zuletzt" shows the package size "500g" as "500 g"', (
    tester,
  ) async {
    await openSearch(
      tester,
      ways['Essen']!,
      vorrat: [
        vorratFood('Reis', left: 0, initial: 500, manual: true, weight: '500g'),
      ],
    );
    final text = rowText(tester, rowOf('Reis'));
    expect(text, contains('500 g'));
    expect(text, isNot(contains('500g')));
  });
}
