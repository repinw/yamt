import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';

import 'entry_macro_line_harness.dart';

// The rows of the table in L1: protein, carbs, fat as stored, and the three
// whole numbers the macro line shows, in its order fat, carbs, protein.
const _rounding = <(double, double, double, List<int>)>[
  (33.6, 42.6, 31.7, [32, 43, 34]),
  (13.3, 0.6, 1.2, [1, 1, 13]),
  (36, 15, 0.9, [1, 15, 36]),
  (16.8, 48.2, 3.2, [3, 48, 17]),
  (9.8, 100.4, 0, [0, 100, 10]),
  (4.5, 0.4, 0.5, [1, 0, 5]),
  (2.49, 12.5, 99.5, [100, 13, 2]),
];

// The meals of L3: four eaten rows in two meals.
Future<void> _pumpL3(WidgetTester tester) => pumpMeals(tester, [
  meal(
    MealType.lunch,
    entries: [
      eaten('p', 'Putenbrust', protein: 13.3, carbs: 0.6, fat: 1.2),
      eaten('r', 'Reis, gekocht', protein: 9.8, carbs: 100.4, fat: 0),
      eaten(
        'e',
        'Lachs-Fenchel-Kartoffel-Eintopf',
        protein: 33.6,
        carbs: 42.6,
        fat: 31.7,
      ),
    ],
  ),
  meal(
    MealType.dinner,
    entries: [
      eaten(
        's',
        'Eiweiss Sandwich',
        meal: MealType.dinner,
        protein: 16.8,
        carbs: 48.2,
        fat: 3.2,
      ),
    ],
  ),
]);

void main() {
  for (final (index, row) in _rounding.indexed) {
    final (protein, carbs, fat, shown) = row;
    testWidgets(
      'L1: $protein / $carbs / $fat g shows F ${shown[0]} K ${shown[1]} '
      'E ${shown[2]}',
      (tester) async {
        await pumpMeals(tester, [
          meal(
            MealType.lunch,
            entries: [
              eaten(
                'e$index',
                'Testessen',
                protein: protein,
                carbs: carbs,
                fat: fat,
              ),
            ],
          ),
        ]);
        final tile = entryRow('e$index');
        final tokens = tokensIn(tester, tile);
        final lines = germanLinesIn(tester, tile);

        expect(
          lines,
          hasLength(1),
          reason: 'macro line F K E in: ${dump(tokens)}',
        );
        expect(lines.single.values, shown);
        // Not in the line: "g", "·", a decimal comma, "P".
        expect(lines.single.next?.text, isNot('g'), reason: 'no "g" after E');
        expect(
          textsIn(tester, tile).map((t) => t.$1).join(' '),
          allOf(isNot(contains('·')), isNot(matches(r'\d,\d'))),
        );
        expect(tokens.map((t) => t.text), isNot(contains('P')));
      },
    );
  }

  for (final brightness in Brightness.values) {
    for (final always in [true, false]) {
      testWidgets(
        'L2 (${brightness.name}): letters grey, numbers coloured, with "Makros '
        'immer bunt" ${always ? 'on' : 'off'}',
        (tester) async {
          final base = brightness == Brightness.dark
              ? AppTheme.dark()
              : AppTheme.light();
          await pumpMeals(tester, [
            meal(
              MealType.lunch,
              entries: [eaten('e', 'Nudeln', protein: 34, carbs: 43, fat: 32)],
            ),
          ], theme: base.withAllMacrosColored(value: always));
          final tile = entryRow('e');
          final context = tester.element(tile);
          final grey = Theme.of(context).colorScheme.onSurfaceVariant;
          final colors = MetricAccentColors.of(context);
          final lines = germanLinesIn(tester, tile);

          expect(lines, hasLength(1), reason: dump(tokensIn(tester, tile)));
          final line = lines.single;
          expect(line.firstLetter.color, grey, reason: 'letter F');
          expect(line.secondLetter.color, grey, reason: 'letter K');
          expect(line.thirdLetter.color, grey, reason: 'letter E');
          expect(line.firstNumber.color, colors.fat, reason: '32');
          expect(line.secondNumber.color, colors.carbs, reason: '43');
          expect(line.thirdNumber.color, colors.protein, reason: '34');
        },
      );
    }
  }

  testWidgets('L3: E, K and F stand in fixed columns, numbers right-aligned', (
    tester,
  ) async {
    await _pumpL3(tester);
    final lines = germanLinesIn(tester, find.byType(Scaffold));

    expect(
      lines,
      hasLength(4),
      reason: dump(tokensIn(tester, find.byType(Scaffold))),
    );
    expect(lines.map((l) => l.values), [
      [1, 1, 13],
      [0, 100, 10],
      [32, 43, 34],
      [3, 48, 17],
    ]);
    double spread(Iterable<double> xs) =>
        xs.reduce((a, b) => a > b ? a : b) - xs.reduce((a, b) => a < b ? a : b);
    expect(spread(lines.map((l) => l.firstLetter.rect.left)), lessThan(0.5));
    expect(spread(lines.map((l) => l.secondLetter.rect.left)), lessThan(0.5));
    expect(spread(lines.map((l) => l.thirdLetter.rect.left)), lessThan(0.5));
    expect(spread(lines.map((l) => l.firstNumber.rect.right)), lessThan(0.5));
    expect(spread(lines.map((l) => l.secondNumber.rect.right)), lessThan(0.5));
    expect(spread(lines.map((l) => l.thirdNumber.rect.right)), lessThan(0.5));
  });

  testWidgets('L4: one thin line between F and K, one between K and E', (
    tester,
  ) async {
    await _pumpL3(tester);
    for (final id in ['p', 'r', 'e', 's']) {
      final tile = entryRow(id);
      final found = germanLinesIn(tester, tile);
      expect(found, hasLength(1), reason: 'macro line in row $id');
      final line = found.single;
      final separators = separatorsIn(tester, tile);

      expect(separators, hasLength(2), reason: 'two lines in row $id');
      final sorted = [...separators]
        ..sort((a, b) => a.center.dx.compareTo(b.center.dx));
      expect(
        sorted[0].center.dx,
        allOf(
          greaterThan(line.firstNumber.rect.right),
          lessThan(line.secondLetter.rect.left),
        ),
        reason: 'first line between F and K in row $id',
      );
      expect(
        sorted[1].center.dx,
        allOf(
          greaterThan(line.secondNumber.rect.right),
          lessThan(line.thirdLetter.rect.left),
        ),
        reason: 'second line between K and E in row $id',
      );
      for (final separator in sorted) {
        expect(separator.width, lessThanOrEqualTo(2), reason: 'thin');
        expect(separator.height, greaterThan(0));
      }
    }
  });
}
