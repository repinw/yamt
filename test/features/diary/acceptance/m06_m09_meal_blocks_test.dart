// M6 to M9 of lib/features/diary/CRITERIA.md (#1015 step 2): the meal blocks
// of the view "Balken": every meal time shows, heading with arrow and macro
// line, the macro line follows "Nach Plan", and no "+" per meal time.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

import 'acceptance_harness.dart';
import 'entry_macro_line_harness.dart' show macroLinesIn, tokensIn;
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

const _meals = ['breakfast', 'lunch', 'dinner', 'snack'];

String _name(String meal) => switch (meal) {
  'breakfast' => 'Frühstück',
  'lunch' => 'Mittagessen',
  'dinner' => 'Abendessen',
  _ => 'Snack',
};

final List<CalorieEntry> _lunchAndDinner = [
  food('l1', 'Nudeln', MealType.lunch, kcal: 300, protein: 10, carbs: 50),
  food('d1', 'Suppe', MealType.dinner, kcal: 200, protein: 5, hour: 19),
];

void main() {
  group('M6', () {
    testWidgets('M6: every meal time shows, also empty ones, in the order '
        'of the day', (tester) async {
      final harness = await mealDay(
        eaten: _lunchAndDinner,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);

      expect(blockOrder(tester), _meals);
    });

    testWidgets('M6: a day without any entry still shows all four meal '
        'blocks', (tester) async {
      final harness = await mealDay(view: FoodListView.bars);
      await harness.pumpDiary(tester);

      expect(blockOrder(tester), _meals);
    });

    testWidgets('M6: an empty meal time shows heading and bar only', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: _lunchAndDinner,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);

      final block = find.byKey(MealBarKeys.block('breakfast'));
      expect(
        find.descendant(
          of: block,
          matching: find.byKey(MealBarKeys.heading('breakfast')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: block,
          matching: find.byKey(MealBarKeys.bar('breakfast')),
        ),
        findsOneWidget,
      );
      expect(find.byKey(MealBarKeys.imageRow('breakfast')), findsNothing);
      expect(find.byKey(MealBarKeys.rowArrow('breakfast')), findsNothing);
    });

    for (final part in ['heading', 'bar']) {
      testWidgets('M6: a tap on the $part of an empty meal time opens its '
          'meal page', (tester) async {
        final harness = await mealDay(
          eaten: _lunchAndDinner,
          view: FoodListView.bars,
        );
        await harness.pumpHome(tester);

        final target = find.byKey(
          part == 'heading'
              ? MealBarKeys.heading('breakfast')
              : MealBarKeys.bar('breakfast'),
        );
        await tester.ensureVisible(target);
        await settle(tester);
        await tester.tap(target);
        await settle(tester);

        expect(find.byKey(MealPageKeys.page), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(MealPageKeys.title),
            matching: find.text('Frühstück'),
          ),
          findsOneWidget,
        );
      });
    }
  });

  group('M7', () {
    Future<void> pumpAllMeals(WidgetTester tester, {Locale? locale}) async {
      final harness = await mealDay(
        eaten: [
          food('b1', 'Müsli', MealType.breakfast, kcal: 100, protein: 3),
          ..._lunchAndDinner,
          food('s1', 'Nuss', MealType.snack, kcal: 50, fat: 4, hour: 22),
        ],
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester, locale: locale ?? const Locale('de'));
    }

    testWidgets('M7: a block shows heading (name, arrow right, macro '
        'line), bar and image row, top to bottom', (tester) async {
      await pumpAllMeals(tester);

      final heading = find.byKey(MealBarKeys.heading('lunch'));
      final name = tester.getRect(
        find.descendant(of: heading, matching: find.text('Mittagessen')),
      );
      final arrow = tester.getRect(
        find.byKey(MealBarKeys.headingArrow('lunch')),
      );
      final macro = tester.getRect(find.byKey(MealBarKeys.macroLine('lunch')));
      expect(arrow.left, greaterThanOrEqualTo(name.right - 1));
      expect(arrow.left - name.right, lessThan(24), reason: 'directly after');
      expect(macro.left, greaterThan(arrow.right), reason: 'on the right');
      expect(arrowPointsRight(tester), isTrue);
      final bar = tester.getRect(find.byKey(MealBarKeys.bar('lunch')));
      final row = tester.getRect(find.byKey(MealBarKeys.imageRow('lunch')));
      expect(tester.getRect(heading).bottom, lessThanOrEqualTo(bar.top + 1));
      expect(bar.bottom, lessThanOrEqualTo(row.top + 1));
      final down = tester.getRect(find.byKey(MealBarKeys.rowArrow('lunch')));
      expect(down.center.dx, greaterThan(row.center.dx), reason: 'right end');
      expect(down.right, lessThanOrEqualTo(row.right + 0.5));
      expect(
        keyedArrowPointsDown(tester, MealBarKeys.rowArrow('lunch')),
        isTrue,
      );
    });

    testWidgets('M7: the right end of the macro line stands where the bar '
        'ends, whatever the name', (tester) async {
      await pumpAllMeals(tester);

      for (final meal in _meals) {
        final tokens = tokensIn(
          tester,
          find.byKey(MealBarKeys.macroLine(meal)),
        );
        expect(tokens, isNotEmpty, reason: 'the macro line of $meal');
        final right = tokens
            .map((t) => t.rect.right)
            .reduce((a, b) => a > b ? a : b);
        expect(
          right,
          closeTo(tester.getRect(find.byKey(MealBarKeys.bar(meal))).right, 1.5),
          reason: '${_name(meal)}: macro line and bar end together',
        );
      }
    });

    testWidgets('M7: the macro line reads E, K, F with whole numbers', (
      tester,
    ) async {
      await pumpAllMeals(tester);

      expect(macroNumbers(tester, 'lunch'), [10, 50, 0]);
      expect(
        macroLinesIn(
          tokensIn(tester, find.byKey(MealBarKeys.macroLine('lunch'))),
          const ['E', 'K', 'F'],
        ),
        hasLength(1),
      );
    });

    testWidgets('M7: in English the macro line reads P, C, F', (tester) async {
      await pumpAllMeals(tester, locale: const Locale('en'));

      expect(
        macroLinesIn(
          tokensIn(tester, find.byKey(MealBarKeys.macroLine('lunch'))),
          const ['P', 'C', 'F'],
        ),
        hasLength(1),
      );
    });

    testWidgets('M7: no "+" and no add button in or beside a meal block', (
      tester,
    ) async {
      await pumpAllMeals(tester);

      for (final meal in _meals) {
        final block = find.byKey(MealBarKeys.block(meal));
        expect(
          find.descendant(of: block, matching: find.text('+')),
          findsNothing,
        );
        for (final icon in [Icons.add, Icons.add_rounded, Icons.add_circle]) {
          expect(
            find.descendant(of: block, matching: find.byIcon(icon)),
            findsNothing,
          );
        }
      }
    });
  });

  group('M8', () {
    final eaten = [
      food(
        'l1',
        'Putenbrust',
        MealType.lunch,
        kcal: 300,
        protein: 30,
        carbs: 40,
        fat: 10,
      ),
    ];
    final planned = [
      food(
        'p1',
        'Skyr',
        MealType.lunch,
        kcal: 100,
        protein: 20,
        carbs: 10,
        fat: 5,
      ),
    ];

    testWidgets('M8: with "Nach Plan" on the macro line adds the plans', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);

      expect(macroNumbers(tester, 'lunch'), [50, 50, 15]);
    });

    testWidgets('M8: with "Nach Plan" off the macro line counts eaten only', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpDiary(tester);

      await turnAfterPlanOff(tester);

      expect(macroNumbers(tester, 'lunch'), [30, 40, 10]);
    });
  });

  group('M9', () {
    Future<MealType> mealOfAddedFood(
      WidgetTester tester,
      FoodListView view,
    ) async {
      final harness = await mealDay(eaten: _lunchAndDinner, view: view);
      harness.now = DateTime(2026, 11, 19, 19);
      await harness.pumpHome(tester, signedIn: true);
      await tester.tap(find.byKey(HomeBottomNavBar.actionKey));
      await settle(tester);
      await addSkyrByQuickEntry(tester);
      final skyr = harness.log.entries.singleWhere((e) => e.name == 'Skyr');
      expect(skyr.loggedAt.day, 19);
      await tester.pumpWidget(const SizedBox.shrink());
      return skyr.mealType;
    }

    testWidgets('M9: "Essen" adds by the time of day as before this step: '
        'the same meal time in "Balken" as in "Liste"', (tester) async {
      final before = await mealOfAddedFood(tester, FoodListView.list);
      final now = await mealOfAddedFood(tester, FoodListView.bars);

      expect(now, before);
    });
  });
}

/// Whether the arrow after the name points right (it is never turned).
bool arrowPointsRight(WidgetTester tester) {
  final object = tester.renderObject(
    find.byKey(MealBarKeys.headingArrow('lunch')).first,
  );
  return object.getTransformTo(null).entry(0, 0) > 0;
}
