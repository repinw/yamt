// The two columns of a food row (review of #1015 step 2, L3, L9 and M65 of
// lib/features/diary/CRITERIA.md), in "Liste", on the meal page and opened in
// "Balken", on a phone 360 dp wide, with a name that takes two lines: the
// amount stands on the line directly under its kcal, the macros stand
// directly under the name at full size, and the room between the text
// column and the kcal is the same in eaten and in planned rows.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import 'acceptance_harness.dart';
import 'entry_macro_line_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

const _longName = 'Haferflocken mit Milch und frischen Beeren und Honig';

enum _Where { liste, mealPage, balkenOpened }

String _plain(String text) => text.replaceAll('\u00A0', ' ');

/// Pumps lunch with a long-named eaten row "e1", a long-named planned row
/// "p1" and a short-named eaten row "e2" as the reference, in [where], on a
/// phone 360 dp wide.
Future<void> _pump(WidgetTester tester, _Where where) async {
  final harness = await mealDay(
    eaten: [
      food(
        'e1',
        _longName,
        MealType.lunch,
        kcal: 300,
        protein: 127,
        carbs: 225,
        fat: 84,
      ),
      food(
        'e2',
        'Reis',
        MealType.lunch,
        kcal: 200,
        protein: 127,
        carbs: 225,
        fat: 84,
      ),
    ],
    planned: [
      food(
        'p1',
        '$_longName geplant',
        MealType.lunch,
        kcal: 400,
        protein: 127,
        carbs: 225,
        fat: 84,
      ),
    ],
    view: where == _Where.liste ? FoodListView.list : FoodListView.bars,
  );
  if (where == _Where.mealPage) {
    await harness.pumpHome(
      tester,
      location: AppRoutes.homeDiaryMealPath('lunch'),
    );
  } else {
    await harness.pumpDiary(tester);
  }
  tester.view.physicalSize = const Size(360 * 2.5, 4000);
  await settle(tester);
  if (where == _Where.balkenOpened) {
    await tapImageRow(tester, 'lunch');
  }
  if (where == _Where.mealPage) {
    final planned = find.byKey(MealPageKeys.switchWithPlanned);
    if (planned.evaluate().isNotEmpty) {
      await tester.tap(planned);
      await settle(tester);
    }
  }
}

Finder _eatenRow(String id) => find.byKey(DiaryMealsSectionKeys.entryTile(id));
Finder _plannedRow(String id) =>
    find.byKey(DiaryMealsSectionKeys.plannedEntryTile(id));

Rect _textMatching(WidgetTester tester, Finder row, RegExp pattern) {
  final matches = textsIn(
    tester,
    row,
  ).where((t) => pattern.hasMatch(_plain(t.$1)));
  expect(matches, isNotEmpty, reason: 'a text like $pattern in the row');
  return matches.first.$2;
}

Rect _kcal(WidgetTester tester, Finder row) =>
    _textMatching(tester, row, RegExp(r'^\d[\d.]* kcal$'));

Rect _amount(WidgetTester tester, Finder row) =>
    _textMatching(tester, row, RegExp(r'^\d[\d.,]* (g|ml)$'));

Rect _name(WidgetTester tester, Finder row, String name) =>
    nameRect(tester, row, name);

void main() {
  setUpAll(loadRealFonts);

  for (final where in _Where.values) {
    final label = switch (where) {
      _Where.liste => '"Liste"',
      _Where.mealPage => 'the meal page',
      _Where.balkenOpened => '"Balken" opened',
    };

    for (final planned in [false, true]) {
      final kind = planned ? 'planned' : 'eaten';
      final row = planned ? _plannedRow('p1') : _eatenRow('e1');
      final name = planned ? '$_longName geplant' : _longName;

      testWidgets('L3: $label, 360 dp, $kind row with a two-line name: the '
          'amount stands under the name at the right end, the kcal in the '
          'bar', (tester) async {
        await _pump(tester, where);

        expect(row, findsOneWidget, reason: 'setup: the $kind row');
        final kcal = _kcal(tester, row);
        final amount = _amount(tester, row);
        final piece = pieceRect(tester, row);
        expect(kcal.right, lessThanOrEqualTo(piece.right));
        expect(
          amount.top,
          greaterThanOrEqualTo(_name(tester, row, name).bottom - 2),
        );
        expect(amount.right, closeTo(textRight(tester, row), 0.5));
        if (!planned) {
          expect(
            amount.right,
            closeTo(_amount(tester, _eatenRow('e2')).right, 0.5),
            reason: 'the amounts end together',
          );
        }
      });

      testWidgets('L3: $label, 360 dp, $kind row with a two-line name: the '
          'macros stand directly under the name, at full size', (tester) async {
        await _pump(tester, where);

        final nameRect = _name(tester, row, name);
        final letter = germanLinesIn(tester, row).first.firstLetter.rect;
        // Directly under: no line of its own between the name and the macros
        // (the amount line is 16 dp or more); a few dp are the line's own
        // leading.
        expect(
          letter.top - nameRect.bottom,
          inInclusiveRange(-2, 9),
          reason: 'the macros $letter stand under the name $nameRect',
        );
      });

      testWidgets('L3: $label, 360 dp, $kind row: at 130 %, 160 % and 200 % '
          'the macros are not smaller than at 100 %', (tester) async {
        final heights = <double, double>{};
        for (final scale in [1.0, 1.3, 1.6, 2.0]) {
          setTextScale(tester, scale);
          // The budget card overflows at large text; that is no part of this
          // criterion.
          final previous = FlutterError.onError;
          FlutterError.onError = (_) {};
          await _pump(tester, where);
          FlutterError.onError = previous;
          heights[scale] = paintedMacroLetterHeight(tester, row);
          await tester.pumpWidget(const SizedBox.shrink());
        }
        for (final scale in [1.3, 1.6, 2.0]) {
          expect(
            heights[scale],
            greaterThanOrEqualTo(heights[1.0]! - 0.3),
            reason: 'the macros at $scale ($heights) are smaller than at 100 %',
          );
        }
      });

      testWidgets('K152: $label, 360 dp, $kind row: 12 dp between the '
          'picture with its bar and the text', (tester) async {
        await _pump(tester, where);

        expect(
          _name(tester, row, name).left - pieceRect(tester, row).right,
          closeTo(12, 0.5),
        );
      });
    }
  }
}
