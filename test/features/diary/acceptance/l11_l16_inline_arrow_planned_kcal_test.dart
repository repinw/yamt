import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import 'entry_macro_line_harness.dart';

const _short = 'Eiweiss Sandwich';
const _two = 'Schnelles Ägyptisches Koshari';
const _long =
    'Schnelles Ägyptisches Koshari mit Linsen Reis Kichererbsen '
    'Röstzwiebeln und scharfer Tomatensauce nach Omas Rezept';

const _foods = [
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
];

DiaryMealEntry _several(String id, String name) => eaten(
  id,
  name,
  protein: 12.7,
  carbs: 28.1,
  fat: 3.9,
  kcal: 300,
  foods: _foods,
);

DiaryMealEntry _sandwich(int i) => eaten(
  's$i',
  _short,
  protein: 8.4,
  carbs: 24.1,
  fat: 1.6,
  kcal: 149,
  amount: 56,
);

/// The paragraph that draws [name] (it may end in the arrow, if inline).
RenderParagraph _nameParagraph(WidgetTester tester, Finder row, String name) {
  final matches = find
      .descendant(of: row, matching: find.byType(RichText))
      .evaluate()
      .map((e) => e.renderObject)
      .whereType<RenderParagraph>()
      .where((p) => p.text.toPlainText().startsWith(name));
  expect(matches, isNotEmpty, reason: 'the name "$name" in the row');
  return matches.first;
}

/// The painted words of the name, with the line each stands in.
List<Tok> _words(WidgetTester tester, Finder row, String name) {
  final words = name.split(' ');
  return tokensIn(tester, row)
      .where((t) => words.contains(t.text) && t.wholeText.startsWith(name))
      .toList();
}

/// The one icon of [row] that is the open arrow.
Rect _arrow(WidgetTester tester, Finder row) {
  final icons = iconsIn(tester, row);
  expect(icons, hasLength(1), reason: 'one arrow in the row');
  return icons.single;
}

Future<void> _narrow(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 2400);
  await tester.pump();
}

void main() {
  testWidgets('L11: a one-line name has the arrow right after its last word, '
      'in that line', (tester) async {
    await pumpMeals(tester, [
      meal(
        MealType.lunch,
        entries: [_sandwich(1), _sandwich(2), _several('c', 'Reisbowl')],
      ),
    ]);
    for (final (row, name) in [
      (entryRow('s1').first, _short),
      (entryRow('c'), 'Reisbowl'),
    ]) {
      final words = _words(tester, row, name);
      final last = words.last.rect;
      final arrow = _arrow(tester, row);
      final gap = arrow.left - last.right;
      expect(
        gap,
        inInclusiveRange(-0.5, 16),
        reason: '$name: gap after the word',
      );
      expect(arrow.center.dy, inInclusiveRange(last.top, last.bottom));
    }
  });

  testWidgets('L11: a two-line name has the arrow after the last word in the '
      'second line, not in the first', (tester) async {
    await pumpMeals(tester, [
      meal(MealType.lunch, entries: [_several('c', _two)]),
    ]);
    await _narrow(tester, 440);
    final row = entryRow('c');
    final words = _words(tester, row, _two);
    final first = words.first.rect;
    final last = words.last.rect;
    expect(last.top, greaterThan(first.bottom - 2), reason: 'two lines');
    expect(
      words.where((w) => w.rect.top < first.bottom - 2).length,
      lessThan(words.length),
    );
    final arrow = _arrow(tester, row);
    expect(arrow.center.dy, inInclusiveRange(last.top, last.bottom));
    expect(arrow.left - last.right, inInclusiveRange(-0.5, 16));
    // Nothing at the end of the first line.
    expect(arrow.center.dy, greaterThan(first.bottom));
  });

  testWidgets('L11: a name cut with an ellipsis keeps the arrow visible after '
      'the dots', (tester) async {
    await pumpMeals(tester, [
      meal(MealType.lunch, entries: [_several('c', _long)]),
    ]);
    await _narrow(tester, 300);
    final row = entryRow('c');
    final paragraph = _nameParagraph(tester, row, _long);
    expect(paragraph.didExceedMaxLines, isTrue, reason: 'name is cut');
    final box = tester.getRect(row);
    final arrow = _arrow(tester, row);
    expect(arrow.width, greaterThan(0));
    expect(arrow.left, greaterThanOrEqualTo(box.left));
    expect(arrow.right, lessThanOrEqualTo(box.right));
    // In a line of the name, after its last painted word and the "…".
    final nameTop = paragraph.localToGlobal(Offset.zero).dy;
    final nameBottom = nameTop + paragraph.size.height;
    expect(arrow.center.dy, inInclusiveRange(nameTop, nameBottom));
    final painted = _words(tester, row, _long).where((w) => w.rect.width > 0);
    final lastWord = painted.last.rect;
    expect(arrow.left - lastWord.right, inInclusiveRange(0, 40));
    // The kcal stay right of the arrow.
    expect(kcalRight(tester, row), greaterThan(arrow.right));
  });

  testWidgets('L16: kcal of a planned row stand at the height of an eaten '
      'row, amount under them, kcal left of the check button', (tester) async {
    await pumpMeals(
      tester,
      [
        meal(
          MealType.dinner,
          entries: [
            eaten(
              'p',
              'Putenbrust',
              meal: MealType.dinner,
              protein: 13.3,
              carbs: 0.6,
              fat: 1.2,
              kcal: 120,
              amount: 130,
            ),
          ],
          planned: [
            eaten(
              'pl',
              'Skyr',
              meal: MealType.dinner,
              protein: 16.5,
              carbs: 5.6,
              fat: 0.2,
              kcal: 90,
              amount: 150,
            ),
          ],
        ),
      ],
      withAcceptButton: true,
      planPortionTexts: const {'pl': '150 g'},
    );
    final eatenRow = entryRow('p');
    final plan = plannedRow('pl');

    Rect kcalOf(Finder row) =>
        tokensIn(tester, row).singleWhere((t) => t.text == 'kcal').rect;
    Rect amountOf(Finder row, String n) =>
        textsIn(tester, row).firstWhere((t) => t.$1.contains(n)).$2;

    final eatenKcal = kcalOf(eatenRow);
    final planKcal = kcalOf(plan);
    final eatenName = nameRect(tester, eatenRow, 'Putenbrust');
    final planName = nameRect(tester, plan, 'Skyr');

    // Same height relative to the first name line.
    expect(
      planKcal.center.dy - planName.center.dy,
      closeTo(eatenKcal.center.dy - eatenName.center.dy, 1.5),
      reason: 'kcal line vs name line, planned vs eaten',
    );
    // Not centred: at the top of the row, like the eaten one.
    expect(
      planKcal.top - tester.getRect(plan).top,
      lessThan(tester.getRect(plan).height / 2 - planKcal.height / 2 - 2),
      reason: 'not vertically centred',
    );

    // The amount text under the kcal, as in the eaten row.
    final eatenAmount = amountOf(eatenRow, '130');
    final planAmount = amountOf(plan, '150');
    expect(planAmount.top, greaterThanOrEqualTo(planKcal.bottom - 1));
    expect(
      planAmount.top - planKcal.bottom,
      closeTo(eatenAmount.top - eatenKcal.bottom, 1.5),
    );

    // The kcal left of the check button, which keeps its place and size.
    final button = tester.getRect(
      find.byKey(DiaryMealsSectionKeys.planAcceptButton('pl')),
    );
    expect(planKcal.right, lessThanOrEqualTo(button.left + 0.5));
    expect(button.right, lessThanOrEqualTo(tester.getRect(plan).right));
    expect(
      button.center.dy,
      inInclusiveRange(tester.getRect(plan).top, tester.getRect(plan).bottom),
    );
  });

  testWidgets('L16: kcal of a planned row without an amount text stand in the '
      'first name line, not centred in the row', (tester) async {
    await pumpMeals(tester, [
      meal(
        MealType.dinner,
        entries: [
          eaten(
            'p',
            'Putenbrust',
            meal: MealType.dinner,
            protein: 13.3,
            carbs: 0.6,
            fat: 1.2,
            kcal: 120,
            amount: 130,
          ),
        ],
        planned: [
          eaten(
            'pl',
            'Test',
            meal: MealType.dinner,
            protein: 0,
            carbs: 0,
            fat: 0,
            kcal: 500,
          ),
        ],
      ),
    ], withAcceptButton: true);
    final eatenRow = entryRow('p');
    final plan = plannedRow('pl');
    Rect kcalOf(Finder row) =>
        tokensIn(tester, row).singleWhere((t) => t.text == 'kcal').rect;

    final eatenOffset =
        kcalOf(eatenRow).center.dy -
        nameRect(tester, eatenRow, 'Putenbrust').center.dy;
    final planOffset =
        kcalOf(plan).center.dy - nameRect(tester, plan, 'Test').center.dy;
    expect(planOffset, closeTo(eatenOffset, 1.5), reason: 'same offset');
    final button = tester.getRect(
      find.byKey(DiaryMealsSectionKeys.planAcceptButton('pl')),
    );
    expect(kcalOf(plan).right, lessThanOrEqualTo(button.left + 0.5));
  });
}
