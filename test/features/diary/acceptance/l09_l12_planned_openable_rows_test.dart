import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';

import 'entry_macro_line_harness.dart';

const _sandwich = 'Eiweiss Sandwich';
const _bowl = 'Reisbowl';

DiaryMealEntry _sandwichEntry(int index) => eaten(
  's$index',
  _sandwich,
  protein: 8.4,
  carbs: 24.1,
  fat: 1.6,
  kcal: 149,
  amount: 56,
);

// A several-food entry. Its foods: 10,5 / 20,4 / 3,5 and 2,2 / 7,7 / 0,4.
DiaryMealEntry _bowlEntry() => eaten(
  'c',
  _bowl,
  protein: 12.7,
  carbs: 28.1,
  fat: 3.9,
  kcal: 300,
  foods: const [
    CalorieEntryBundleComponentLike(
      'Basmatireis',
      protein: 10.5,
      carbs: 20.4,
      fat: 3.5,
    ),
    CalorieEntryBundleComponentLike(
      'Hähnchenbrust',
      protein: 2.2,
      carbs: 7.7,
      fat: 0.4,
    ),
  ],
);

DiaryMealEntry _turkey() =>
    eaten('p', 'Putenbrust', protein: 13.3, carbs: 0.6, fat: 1.2, kcal: 120);

DiaryMealEntry _plan() => eaten(
  'pl',
  'Skyr',
  meal: MealType.dinner,
  protein: 16.5,
  carbs: 5.6,
  fat: 0.2,
  kcal: 90,
  amount: 150,
);

/// The icons of [row] that stand at its right end.
int _arrowsAtTheEnd(WidgetTester tester, Finder row) {
  final right = tester.getRect(row).right - 48;
  return iconsIn(tester, row).where((icon) => icon.center.dx >= right).length;
}

/// The icons of [row] that stand directly after its name, on its line.
int _arrowsAfterName(WidgetTester tester, Finder row, String name) {
  final name0 = nameTokensRect(tester, row, name);
  return iconsIn(tester, row)
      .where(
        (icon) =>
            icon.left >= name0.right - 1 &&
            icon.left - name0.right <= 24 &&
            icon.center.dy >= name0.top &&
            icon.center.dy <= name0.bottom,
      )
      .length;
}

/// The icons of [row] that stand right of where its name starts.
int _iconsRightOfNameStart(WidgetTester tester, Finder row, String name) {
  final left = nameRect(tester, row, name).left;
  return iconsIn(tester, row).where((icon) => icon.center.dx > left).length;
}

/// The painted words of the name, not the space the text could fill.
Rect nameTokensRect(WidgetTester tester, Finder row, String name) {
  final words = name.split(' ');
  final tokens = tokensIn(tester, row);
  Rect? rect;
  for (final word in words) {
    final inRow = tokens.where((t) => t.text == word && t.wholeText == name);
    if (inRow.isEmpty) continue;
    rect = rect == null
        ? inRow.first.rect
        : rect.expandToInclude(inRow.first.rect);
  }
  expect(rect, isNotNull, reason: 'the name "$name" in the row');
  return rect!;
}

Iterable<(String, Rect)> _badges(WidgetTester tester, Finder row, String name) {
  final left = nameRect(tester, row, name).left;
  return textsIn(
    tester,
    row,
  ).where((t) => RegExp(r'^\d+$').hasMatch(t.$1) && t.$2.center.dx < left);
}

void main() {
  testWidgets(
    'L9: a planned row gets the same macro line in the same columns',
    (tester) async {
      await pumpMeals(tester, [
        meal(
          MealType.dinner,
          entries: [
            eaten(
              'b',
              'Brot',
              meal: MealType.dinner,
              protein: 9.8,
              carbs: 100.4,
              fat: 0,
            ),
          ],
          planned: [_plan()],
        ),
      ]);
      final plan = plannedRow('pl');
      final lines = germanLinesIn(tester, plan);

      expect(lines, hasLength(1), reason: dump(tokensIn(tester, plan)));
      final line = lines.single;
      expect(line.values, [0, 6, 17]);
      final context = tester.element(plan);
      final grey = Theme.of(context).colorScheme.onSurfaceVariant;
      final colors = MetricAccentColors.of(context);
      expect(line.firstLetter.color, grey);
      expect(line.firstNumber.color, colors.fat);
      expect(line.secondNumber.color, colors.carbs);
      expect(line.thirdNumber.color, colors.protein);
      expect(separatorsIn(tester, plan), hasLength(2));

      // The same columns as the eaten row of the meal.
      final eatenLine = germanLinesIn(tester, entryRow('b')).single;
      expect(
        line.firstLetter.rect.left,
        closeTo(eatenLine.firstLetter.rect.left, 0.5),
      );
      expect(
        line.secondLetter.rect.left,
        closeTo(eatenLine.secondLetter.rect.left, 0.5),
      );
      expect(
        line.thirdLetter.rect.left,
        closeTo(eatenLine.thirdLetter.rect.left, 0.5),
      );
    },
  );

  testWidgets('L10: a several-food entry has a badge, no arrow at the right, '
      'its kcal in the bar, and opens on a tap', (tester) async {
    await pumpMeals(tester, [
      meal(MealType.lunch, entries: [_bowlEntry(), _turkey()]),
    ]);
    final row = entryRow('c');

    expect(_badges(tester, row, _bowl), isNotEmpty, reason: 'a count badge');
    expect(_arrowsAtTheEnd(tester, row), 0);
    expect(
      kcalRight(tester, row),
      lessThanOrEqualTo(pieceRect(tester, row).right),
      reason: 'the kcal in the bar (K152)',
    );
    expect(
      pieceRect(tester, row).width,
      pieceRect(tester, entryRow('p')).width,
    );

    expect(find.text('Basmatireis'), findsNothing);
    await tester.tap(find.text(_bowl));
    await tester.pumpAndSettle();
    expect(find.text('Basmatireis'), findsOneWidget);
    expect(find.text('Hähnchenbrust'), findsOneWidget);
    await tester.tap(find.text(_bowl));
    await tester.pumpAndSettle();
    expect(find.text('Basmatireis'), findsNothing);
    expect(find.text('Hähnchenbrust'), findsNothing);
  });

  for (final (locale, count) in [
    (const Locale('de'), '3 Lebensmittel'),
    (const Locale('en'), '3 foods'),
  ]) {
    testWidgets('L10: a three-food entry shows its count only on the badge '
        '(${locale.languageCode})', (tester) async {
      final handle = tester.ensureSemantics();
      final three = eaten(
        'c3',
        _bowl,
        protein: 14,
        carbs: 30,
        fat: 4,
        kcal: 320,
        foods: const [
          CalorieEntryBundleComponentLike(
            'Basmatireis',
            protein: 10.5,
            carbs: 20.4,
            fat: 3.5,
          ),
          CalorieEntryBundleComponentLike(
            'Hähnchenbrust',
            protein: 2.2,
            carbs: 7.7,
            fat: 0.4,
          ),
          CalorieEntryBundleComponentLike(
            'Brokkoli',
            protein: 1.3,
            carbs: 1.9,
            fat: 0.1,
          ),
        ],
      );
      await pumpMeals(tester, [
        meal(MealType.lunch, entries: [three, _turkey()]),
      ], locale: locale);
      final row = entryRow('c3');

      // The count is on the badge.
      expect(_badges(tester, row, _bowl).map((b) => b.$1), contains('3'));
      // No visible amount text, in no language.
      for (final text in ['3 Lebensmittel', '3 foods']) {
        expect(find.text(text), findsNothing, reason: text);
      }
      expect(
        textsIn(tester, row).where((t) => t.$1.contains('Lebensmittel')),
        isEmpty,
      );
      expect(
        textsIn(tester, row).where((t) => RegExp(r'\bfoods?\b').hasMatch(t.$1)),
        isEmpty,
      );
      // A screen reader hears the count once: as the badge label.
      final heard = <String>[];
      void collect(SemanticsNode node) {
        final label = node.label;
        if (label.contains(count)) heard.add(label);
        node.visitChildren((child) {
          collect(child);
          return true;
        });
      }

      collect(tester.getSemantics(row));
      expect(heard, hasLength(1), reason: 'heard: $heard');
      handle.dispose();
    });
  }

  testWidgets('L11: rows that open have an arrow directly after the name', (
    tester,
  ) async {
    await pumpMeals(tester, [
      meal(
        MealType.lunch,
        entries: [
          _sandwichEntry(1),
          _sandwichEntry(2),
          _bowlEntry(),
          _turkey(),
        ],
        planned: [_plan()],
      ),
    ]);

    expect(
      _arrowsAfterName(tester, entryRow('s1').first, _sandwich),
      1,
      reason: 'merged row',
    );
    expect(
      _arrowsAfterName(tester, entryRow('c'), _bowl),
      1,
      reason: 'several-food entry',
    );
    expect(_arrowsAtTheEnd(tester, entryRow('s1').first), 0);
    expect(_arrowsAtTheEnd(tester, entryRow('c')), 0);
  });

  testWidgets('L11: single entries and planned single entries have no arrow', (
    tester,
  ) async {
    await pumpMeals(tester, [
      meal(
        MealType.lunch,
        entries: [
          _sandwichEntry(1),
          _sandwichEntry(2),
          _bowlEntry(),
          _turkey(),
        ],
        planned: [_plan()],
      ),
    ]);

    expect(_iconsRightOfNameStart(tester, entryRow('p'), 'Putenbrust'), 0);
    expect(_iconsRightOfNameStart(tester, plannedRow('pl'), 'Skyr'), 0);
  });

  testWidgets('L12: sub rows show the new macro line', (tester) async {
    await pumpMeals(tester, [
      meal(
        MealType.lunch,
        entries: [_sandwichEntry(1), _sandwichEntry(2), _bowlEntry()],
      ),
    ]);
    await tester.tap(find.text(_sandwich));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_bowl));
    await tester.pumpAndSettle();

    final all = find.byType(Scaffold);
    final lines = germanLinesIn(tester, all);
    expect(lines.map((l) => l.values.join('/')).toList()..sort(), [
      // Merged row, its two entries, the several-food entry, its two foods.
      '0/8/2',
      '2/24/8',
      '2/24/8',
      '3/48/17',
      '4/20/11',
      '4/28/13',
    ], reason: dump(tokensIn(tester, all)));

    final context = tester.element(all);
    final grey = Theme.of(context).colorScheme.onSurfaceVariant;
    final colors = MetricAccentColors.of(context);
    for (final line in lines) {
      expect(line.firstLetter.color, grey);
      expect(line.secondLetter.color, grey);
      expect(line.thirdLetter.color, grey);
      expect(line.firstNumber.color, colors.fat);
      expect(line.secondNumber.color, colors.carbs);
      expect(line.thirdNumber.color, colors.protein);
    }
    // Two thin lines in every macro line.
    expect(separatorsIn(tester, all), hasLength(lines.length * 2));
    // The sub rows share their columns.
    final leftmost = lines
        .map((l) => l.firstLetter.rect.left)
        .reduce((a, b) => a < b ? a : b);
    final indented = lines
        .where((l) => l.firstLetter.rect.left > leftmost + 0.5)
        .toList();
    expect(indented, hasLength(4), reason: 'four sub rows are indented');
    for (final line in indented) {
      expect(
        line.firstLetter.rect.left,
        closeTo(indented.first.firstLetter.rect.left, 0.5),
      );
      expect(
        line.secondLetter.rect.left,
        closeTo(indented.first.secondLetter.rect.left, 0.5),
      );
      expect(
        line.thirdLetter.rect.left,
        closeTo(indented.first.thirdLetter.rect.left, 0.5),
      );
    }
  });
}
