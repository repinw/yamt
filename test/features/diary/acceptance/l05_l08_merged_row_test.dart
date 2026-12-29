import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';

import 'entry_macro_line_harness.dart';

const _name = 'Eiweiss Sandwich';

DiaryMealEntry _sandwich(int index) => eaten(
  's$index',
  _name,
  protein: 8.4,
  carbs: 24.1,
  fat: 1.6,
  kcal: 149,
  amount: 56,
);

DiaryMealEntry _turkey() => eaten(
  'p',
  'Putenbrust',
  protein: 13.3,
  carbs: 0.6,
  fat: 1.2,
  kcal: 120,
  amount: 90,
);

DiaryMealEntry _rice() => eaten(
  'r',
  'Reis, gekocht',
  protein: 9.8,
  carbs: 100.4,
  fat: 0,
  kcal: 400,
  amount: 350,
);

/// Whether the words [run] follow each other somewhere in [tokens].
int _count(List<Tok> tokens, List<String> run) {
  var found = 0;
  for (var i = 0; i + run.length <= tokens.length; i += 1) {
    var same = true;
    for (var j = 0; j < run.length; j += 1) {
      if (tokens[i + j].text != run[j]) same = false;
    }
    if (same) found += 1;
  }
  return found;
}

/// The count badge: a text that is only a number and is drawn on the image,
/// left of the name.
Iterable<(String, Rect)> _badges(WidgetTester tester, Finder row) {
  final left = nameRect(tester, row, _name).left;
  return textsIn(
    tester,
    row,
  ).where((t) => RegExp(r'^\d+$').hasMatch(t.$1) && t.$2.center.dx < left);
}

void main() {
  testWidgets('L5: the same food twice shows a badge 2 and the sum', (
    tester,
  ) async {
    await pumpMeals(tester, [
      meal(MealType.lunch, entries: [_sandwich(1), _sandwich(2)]),
    ]);
    final row = entryRow('s1').first;
    final tokens = tokensIn(tester, row);
    final texts = textsIn(tester, row).map((t) => t.$1).toList();

    expect(find.text(_name), findsOneWidget);
    expect(_badges(tester, row).map((t) => t.$1), ['2']);
    expect(_count(tokens, ['112', 'g']), 1, reason: dump(tokens));
    expect(_count(tokens, ['298', 'kcal']), 1, reason: dump(tokens));
    // Not: "2 Einträge", "2×" in front of the amount.
    expect(texts.join(' '), isNot(contains('Einträge')));
    expect(texts.join(' '), isNot(contains('×')));
  });

  testWidgets('L5: the same food three times shows a badge 3', (tester) async {
    await pumpMeals(tester, [
      meal(MealType.lunch, entries: [_sandwich(1), _sandwich(2), _sandwich(3)]),
    ]);
    final row = entryRow('s1').first;

    expect(_badges(tester, row).map((t) => t.$1), ['3']);
    expect(_count(tokensIn(tester, row), ['168', 'g']), 1);
  });

  testWidgets('L6: no arrow at the right end of the merged row', (
    tester,
  ) async {
    await pumpMeals(tester, [
      meal(
        MealType.lunch,
        entries: [_sandwich(1), _sandwich(2), _turkey(), _rice()],
      ),
    ]);
    final row = entryRow('s1').first;
    final right = textRight(tester, row) - 24;

    for (final icon in iconsIn(tester, row)) {
      expect(
        icon.center.dx,
        lessThan(right),
        reason: 'an icon at the amount in the merged row',
      );
    }
  });

  testWidgets('L6 (K152): the amounts of merged and single eaten rows end '
      'together, their kcal in the bars under the pictures', (tester) async {
    await pumpMeals(tester, [
      meal(
        MealType.lunch,
        entries: [_sandwich(1), _sandwich(2), _turkey(), _rice()],
      ),
    ]);
    final merged = textRight(tester, entryRow('s1').first);
    final turkey = textRight(tester, entryRow('p'));
    final rice = textRight(tester, entryRow('r'));

    expect(merged, closeTo(turkey, 0.5), reason: 'merged row vs Putenbrust');
    expect(rice, closeTo(turkey, 0.5), reason: 'Reis vs Putenbrust');
    for (final row in [entryRow('s1').first, entryRow('p'), entryRow('r')]) {
      final piece = pieceRect(tester, row);
      expect(kcalRight(tester, row), lessThanOrEqualTo(piece.right));
      expect(piece.width, pieceRect(tester, entryRow('p')).width);
    }
  });

  testWidgets('L7: a tap opens the single entries, a second tap hides them', (
    tester,
  ) async {
    await pumpMeals(tester, [
      meal(MealType.lunch, entries: [_sandwich(1), _sandwich(2)]),
    ]);
    final all = find.byType(Scaffold);
    expect(_count(tokensIn(tester, all), ['56', 'g']), 0);

    await tester.tap(find.text(_name));
    await tester.pumpAndSettle();
    var tokens = tokensIn(tester, all);
    expect(_count(tokens, ['56', 'g']), 2, reason: dump(tokens));
    expect(_count(tokens, ['149', 'kcal']), 2, reason: dump(tokens));

    await tester.tap(find.text(_name).first);
    await tester.pumpAndSettle();
    tokens = tokensIn(tester, all);
    expect(_count(tokens, ['56', 'g']), 0, reason: dump(tokens));
    expect(find.text(_name), findsOneWidget);
    expect(_count(tokens, ['112', 'g']), 1);
  });

  testWidgets('L8: counted portions of one entry keep "2×" and get no badge', (
    tester,
  ) async {
    await pumpMeals(tester, [
      meal(
        MealType.lunch,
        entries: [
          eaten(
            'a',
            'Apfel',
            protein: 0.6,
            carbs: 14,
            fat: 0.2,
            kcal: 62,
            amount: 120,
            portionAmount: 60,
            portionLabel: 'Stück',
          ),
        ],
      ),
    ]);
    final row = entryRow('a');
    final texts = textsIn(tester, row);

    expect(
      texts.where((t) => t.$1.startsWith('2×') && t.$1.contains('60 g')),
      isNotEmpty,
      reason: texts.map((t) => t.$1).join(' | '),
    );
    final left = nameRect(tester, row, 'Apfel').left;
    expect(
      texts.where(
        (t) => RegExp(r'^\d+$').hasMatch(t.$1) && t.$2.center.dx < left,
      ),
      isEmpty,
      reason: 'no count badge on the image',
    );
  });
}
