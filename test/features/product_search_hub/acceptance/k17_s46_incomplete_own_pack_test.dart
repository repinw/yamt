// K17 (S46): an own pack that lacks kcal, fat, carbs or protein hides no brand
// hit, even when both have the same barcode. Both rows show, and only the
// brand hit has the plus (K19, S38).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

import '../support/fake_search_vorrat.dart';
import 'search_hub_scenario.dart';

const _code = '4056489123456';

Future<void> _search(
  WidgetTester tester, {
  required GlobalFoodNutrition own,
}) async {
  await openSearch(
    tester,
    ways['Essen']!,
    vorrat: [
      vorratFood(
        'Haferflocken',
        brand: 'Crownfield',
        left: 450,
        barcode: _code,
        nutrition: own,
      ),
    ],
    hits: [
      hit(
        'Haferflocken',
        brand: 'Crownfield',
        code: _code,
        nutrition: label(kcal: 372, fat: 7, carbs: 59, protein: 13.5),
      ),
    ],
  );
  await typeSearch(tester, 'Haferflocken');
}

void main() {
  final lacking = <String, GlobalFoodNutrition>{
    'fat': label(kcal: 372, carbs: 59, protein: 13.5),
    'carbs': label(kcal: 372, fat: 7, protein: 13.5),
    'protein': label(kcal: 372, fat: 7, carbs: 59),
    'kcal': label(fat: 7, carbs: 59, protein: 13.5),
  };
  for (final entry in lacking.entries) {
    searchTest('K17 (S46): an own pack without ${entry.key} hides no brand '
        'hit with its barcode; only the brand hit has the plus', (
      tester,
    ) async {
      await _search(tester, own: entry.value);

      expect(rowOf('Crownfield'), findsNWidgets(2), reason: 'both rows show');
      expect(find.text('Bestimmte Marke'), findsOneWidget);
      expect(plusOf('Crownfield'), findsOneWidget, reason: 'one plus only');
      expect(
        tester.getCenter(plusOf('Crownfield')).dy,
        greaterThan(tester.getCenter(find.text('Bestimmte Marke')).dy),
        reason: 'the plus belongs to the brand hit, below its heading',
      );
    });
  }
}
