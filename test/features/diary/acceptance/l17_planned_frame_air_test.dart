// L17 (#1015): the dashed frame of a planned row has air around its content.
//
// Seams the builder must provide (assumed here, named in the report):
//  - [planFrame]: key of the CustomPaint that draws the dashed frame of the
//    plan. Rule: the frame is painted exactly along the edge of that render
//    box (the frame rect is that box, no extra inflating).
//  - [rowImage]: key of the food image box of a row (eaten or planned).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';

import 'entry_macro_line_harness.dart';

Key planFrame(String planId) =>
    ValueKey<String>('diary-meal-plan-frame-$planId');

Key rowImage(String entryId) => ValueKey<String>('diary-row-image-$entryId');

DiaryMealEntry _putenbrust() => eaten(
  'p',
  'Putenbrust',
  meal: MealType.dinner,
  protein: 13.3,
  carbs: 0.6,
  fat: 1.2,
  kcal: 120,
  amount: 130,
);

DiaryMealEntry _skyr(String id) => eaten(
  id,
  'Skyr',
  meal: MealType.dinner,
  protein: 16.5,
  carbs: 5.6,
  fat: 0.2,
  kcal: 90,
  amount: 150,
);

Future<void> _pump(
  WidgetTester tester, {
  List<DiaryMealEntry> entries = const [],
  List<DiaryMealEntry>? planned,
}) => pumpMeals(
  tester,
  [
    meal(MealType.dinner, entries: entries, planned: planned ?? [_skyr('pl')]),
  ],
  withAcceptButton: true,
  planPortionTexts: const {'pl': '150 g', 'pl2': '150 g'},
);

void main() {
  testWidgets('L17: equal air between frame and image at top and bottom, '
      'more than on the left, clearly more than 1 px', (tester) async {
    await _pump(tester, entries: [_putenbrust()]);
    final frame = tester.getRect(find.byKey(planFrame('pl')));
    // The picture with its kcal bar (K153).
    final image = pieceRect(tester, plannedRow('pl'));
    final top = image.top - frame.top;
    final bottom = frame.bottom - image.bottom;
    final left = image.left - frame.left;
    expect(top, greaterThan(4), reason: 'air at the top');
    expect(left, greaterThan(4), reason: 'air on the left');
    expect(bottom, closeTo(top, 0.5), reason: 'bottom equals top');
    expect(
      top,
      greaterThan(left),
      reason: 'the word "Geplant" makes the row higher (GP7)',
    );
  });

  testWidgets('L17: the check button is at least that far from the frame at '
      'top, bottom and right', (tester) async {
    await _pump(tester, entries: [_putenbrust()]);
    final frame = tester.getRect(find.byKey(planFrame('pl')));
    final image = tester.getRect(find.byKey(rowImage('pl')));
    final air = image.left - frame.left;
    final button = tester.getRect(
      find.byKey(DiaryMealsSectionKeys.planAcceptButton('pl')),
    );
    expect(air, greaterThan(4));
    // The 48 dp tap box may stand up to 2 dp closer than the 44 dp image.
    final topAir = button.top - frame.top;
    final bottomAir = frame.bottom - button.bottom;
    expect(topAir, greaterThan(0));
    expect(bottomAir, greaterThan(0));
    expect(topAir, greaterThanOrEqualTo(air - 2 - 0.5));
    expect(bottomAir, greaterThanOrEqualTo(air - 2 - 0.5));
    expect(frame.right - button.right, greaterThanOrEqualTo(air - 0.5));
  });

  testWidgets('L17: image and macro columns of Skyr stand under those of '
      'Putenbrust', (tester) async {
    await _pump(tester, entries: [_putenbrust()]);
    final eatenImage = tester.getRect(find.byKey(rowImage('p')));
    final planImage = tester.getRect(find.byKey(rowImage('pl')));
    expect(planImage.left, closeTo(eatenImage.left, 0.5));
    final eatenLine = germanLinesIn(tester, entryRow('p')).single;
    final planLine = germanLinesIn(tester, plannedRow('pl')).single;
    for (final (a, b) in [
      (planLine.firstLetter, eatenLine.firstLetter),
      (planLine.secondLetter, eatenLine.secondLetter),
      (planLine.thirdLetter, eatenLine.thirdLetter),
    ]) {
      expect(
        a.rect.left,
        closeTo(b.rect.left, 0.5),
        reason: 'column ${a.text}',
      );
    }
  });

  testWidgets('L17: the frame does not overlap the row above', (tester) async {
    await _pump(tester, entries: [_putenbrust()]);
    final frame = tester.getRect(find.byKey(planFrame('pl')));
    expect(
      frame.top,
      greaterThanOrEqualTo(tester.getRect(entryRow('p')).bottom - 0.5),
    );
  });

  testWidgets('L17: the frame does not overlap a row below', (tester) async {
    await _pump(
      tester,
      entries: [_putenbrust()],
      planned: [_skyr('pl'), _skyr('pl2')],
    );
    final first = tester.getRect(find.byKey(planFrame('pl')));
    final second = tester.getRect(find.byKey(planFrame('pl2')));
    expect(second.top, greaterThanOrEqualTo(first.bottom - 0.5));
  });

  testWidgets('L17: as first row the frame does not cover the meal heading', (
    tester,
  ) async {
    await _pump(tester);
    final frame = tester.getRect(find.byKey(planFrame('pl')));
    final heading = tester.getRect(find.text('Abendessen').first);
    expect(frame.top, greaterThanOrEqualTo(heading.bottom - 0.5));
  });
}
