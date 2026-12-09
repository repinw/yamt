import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';

import 'entry_macro_line_harness.dart';

const _rows = <(double, double, double, List<int>)>[
  (33.6, 42.6, 31.7, [34, 43, 32]),
  (4.5, 0.4, 0.5, [5, 0, 1]),
];

void main() {
  for (final (index, row) in _rows.indexed) {
    final (protein, carbs, fat, shown) = row;
    testWidgets(
      'L13: in English $protein / $carbs / $fat g shows P ${shown[0]} '
      'C ${shown[1]} F ${shown[2]}',
      (tester) async {
        await pumpMeals(tester, [
          meal(
            MealType.lunch,
            entries: [
              eaten(
                'e$index',
                'Pasta',
                protein: protein,
                carbs: carbs,
                fat: fat,
              ),
            ],
          ),
        ], locale: const Locale('en'));
        final tile = entryRow('e$index');
        final tokens = tokensIn(tester, tile);
        final lines = macroLinesIn(tokens, const ['P', 'C', 'F']);

        expect(lines, hasLength(1), reason: dump(tokens));
        expect(lines.single.values, shown);
        // Not: "E" or "K" in English.
        expect(tokens.map((t) => t.text), isNot(contains('E')));
        expect(tokens.map((t) => t.text), isNot(contains('K')));
        expect(separatorsIn(tester, tile), hasLength(2));
      },
    );
  }
}
