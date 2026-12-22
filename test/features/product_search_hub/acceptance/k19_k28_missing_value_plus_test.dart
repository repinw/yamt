import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

import '../support/fake_search_vorrat.dart';
import 'search_hub_scenario.dart';

void main() {
  final cases = <String, (GlobalFoodNutrition, bool)>{
    'kcal, fat, carbs, protein all known': (
      label(kcal: 52, fat: 0.2, carbs: 11, protein: 0.3),
      true,
    ),
    'no fat value': (label(kcal: 52, carbs: 11, protein: 0.3), false),
    'fat 0 g, the rest known': (
      label(kcal: 52, fat: 0, carbs: 11, protein: 0.3),
      true,
    ),
    'no kcal value': (label(fat: 0.2, carbs: 11, protein: 0.3), false),
    'no protein value': (label(kcal: 52, fat: 0.2, carbs: 11), false),
    'no carbs value': (label(kcal: 52, fat: 0.2, protein: 0.3), false),
  };
  for (final way in ['Essen', 'Vorrat']) {
    for (final entry in cases.entries) {
      final (nutrition, plus) = entry.value;
      searchTest('K19/K28: $way, a hit with ${entry.key}: '
          '${plus ? 'plus' : 'no plus'}', (tester) async {
        await openSearch(
          tester,
          ways[way]!,
          hits: [hit('Apfel', brand: 'Vergro', nutrition: nutrition)],
        );
        await typeSearch(tester, 'Apfel');
        expect(rowOf('Vergro'), findsOneWidget, reason: 'the row shows');
        expect(plusOf('Vergro'), plus ? findsOneWidget : findsNothing);
      });
    }
  }
}
