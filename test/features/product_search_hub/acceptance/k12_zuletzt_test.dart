import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../support/fake_search_vorrat.dart';
import 'a2_support.dart';
import 'r3_rows_helpers.dart';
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
  searchTest('K12: "Zuletzt" with "je 100 g/ml" at its right, rows with kcal, '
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
    final per100 = find.text('je 100 g/ml');
    expect(heading, findsOneWidget);
    expect(per100, findsOneWidget);
    expect(
      centerY(tester, per100),
      closeTo(centerY(tester, heading), 2),
      reason: '"je 100 g/ml" stands on the heading line',
    );
    expect(
      tester.getCenter(per100).dx,
      greaterThan(tester.getCenter(heading).dx),
    );

    final text = rowText(tester, rowOf('Haferflocken'));
    expect(
      kcalOf(tester, rowOf('Haferflocken')),
      '372 kcal',
      reason: 'the kcal in the bar below the picture',
    );
    _expectInOrder(text, ['F 7', 'KH 59', 'E 13,5']);
    final names = ['Haferflocken'];
    expect(
      stockOf(tester, rowOf('Haferflocken'), names),
      '450 g da',
      reason: 'the stock text at the right end of line 1',
    );
    expect(
      endOf(tester, rowOf('Haferflocken'), names),
      '100 g',
      reason: 'what the plus takes, never the pack size 500 g (K50)',
    );
    expectTitle(tester, rowOf('Haferflocken'), [
      'Haferflocken',
    ], exact: 'Haferflocken');
    expect(plusOf('Haferflocken'), findsOneWidget);
    expect(find.text('Nährwerte verifiziert'), findsNothing);
  });

  searchTest('K12/K50 (A2): in Essen a food that is not in stock shows no '
      'package size, a drink shows no "ml" and no "je 100 ml"', (tester) async {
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
    expect(reis, isNot(contains('400 g')), reason: 'no size in Essen');
    expect(reis, isNot(contains(' da')));
    expect(find.text('je 100 g/ml'), findsOneWidget);
    expect(find.text('je 100 ml'), findsNothing);
    final milch = rowText(tester, rowOf('Milch'));
    expect(milch, isNot(contains('je 100 ml')));
    expect(milch, isNot(contains('1 l')), reason: 'no size in Essen');
    expect(
      endOf(tester, rowOf('Milch'), ['Milch']),
      isNot('1 l'),
      reason: 'never the package size in Essen (K50)',
    );
    expect(endOf(tester, rowOf('Reis'), ['Reis']), isNot('400 g'));
    expectNoBasisInRows(tester);
  });

  searchTest('K12/K18/K50: in the Vorrat way "Zuletzt" shows the package '
      'size at the right end of line 2', (tester) async {
    await openSearch(
      tester,
      ways['Vorrat']!,
      vorrat: [
        vorratFood(
          'Reis',
          left: 0,
          initial: 400,
          manual: true,
          weight: '400 g',
        ),
      ],
    );
    expectTitle(tester, rowWith('Reis'), ['Reis'], exact: 'Reis');
    expect(
      endOf(tester, rowWith('Reis'), ['Reis']),
      '400 g',
      reason: 'the size at the right end of line 2, not behind the name (K50)',
    );
  });

  searchTest('K18: in the Vorrat way "Zuletzt" shows the package size "500g" '
      'as "500 g"', (tester) async {
    await openSearch(
      tester,
      ways['Vorrat']!,
      vorrat: [
        vorratFood('Reis', left: 0, initial: 500, manual: true, weight: '500g'),
      ],
    );
    final text = rowText(tester, rowWith('Reis'));
    expect(text, isNot(contains('500g')));
    expectTitle(tester, rowWith('Reis'), ['Reis'], exact: 'Reis');
    expect(endOf(tester, rowWith('Reis'), ['Reis']), '500 g');
  });
}
