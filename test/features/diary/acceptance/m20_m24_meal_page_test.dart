// M20 to M24 of lib/features/diary/CRITERIA.md (#1015 step 2): the meal page
// that opens from the heading or the bar of a meal block.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/home/presentation/widgets/home_action_panel.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';

import 'acceptance_harness.dart';
import 'entry_macro_line_harness.dart' show textsIn;
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

final List<CalorieEntry> _eaten = [
  food(
    'e1',
    'Putenbrust',
    MealType.lunch,
    kcal: 200,
    protein: 30,
    carbs: 40,
    fat: 10,
  ),
  food('e2', 'Reis, gekocht', MealType.lunch, kcal: 100),
];
final List<CalorieEntry> _planned = [
  food('p1', 'Skyr', MealType.lunch, kcal: 100, protein: 20, carbs: 10, fat: 5),
];

Future<void> _openLunchPage(WidgetTester tester) async {
  await tester.tap(find.byKey(MealBarKeys.heading('lunch')));
  await settle(tester);
  expect(find.byKey(MealPageKeys.page), findsOneWidget, reason: 'setup');
}

Finder get _page => find.byKey(MealPageKeys.page);

Finder _inPage(Finder finder) => find.descendant(of: _page, matching: finder);

double _top(WidgetTester tester, Finder finder) =>
    tester.getRect(finder.first).top;

int _firstNumber(WidgetTester tester, DiaryBudgetMacroKind kind) => int.parse(
  RegExp(r'\d+')
      .firstMatch(textUnder(tester, find.byKey(MealPageKeys.macroTile(kind))))!
      .group(0)!,
);

List<int> _tileNumbers(WidgetTester tester) => [
  // As the tiles stand: fat, carbs, protein.
  for (final kind in DiaryBudgetMacroKind.values.reversed)
    _firstNumber(tester, kind),
];

void main() {
  group('M20', () {
    testWidgets('M20: the page shows title, three macro tiles, "Gegessen", '
        '"Geplant", switch with table, and the fixed button, top to '
        'bottom', (tester) async {
      final harness = await mealDay(
        eaten: _eaten,
        planned: _planned,
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);

      await _openLunchPage(tester);

      expect(_inPage(find.byKey(MealPageKeys.title)), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(MealPageKeys.title),
          matching: find.text('Mittagessen'),
        ),
        findsOneWidget,
      );
      final tops = [
        _top(tester, find.byKey(MealPageKeys.title)),
        _top(
          tester,
          find.byKey(MealPageKeys.macroTile(DiaryBudgetMacroKind.protein)),
        ),
        _top(tester, find.byKey(MealPageKeys.eatenHeading)),
        _top(tester, find.byKey(DiaryMealsSectionKeys.entryTile('e1'))),
        _top(tester, find.byKey(MealPageKeys.plannedHeading)),
        _top(tester, find.byKey(DiaryMealsSectionKeys.plannedEntryTile('p1'))),
        _top(tester, find.byKey(MealPageKeys.switchEaten)),
        _top(tester, find.byType(EatLabelTable)),
      ];
      expect(tops, [...tops]..sort(), reason: 'top to bottom');
      expect(find.byKey(DiaryMealsSectionKeys.entryTile('e2')), findsOneWidget);
      expect(
        tester.getRect(find.byKey(MealPageKeys.addButton)).top,
        greaterThan(tops.last),
        reason: 'the button stands at the bottom',
      );
    });

    testWidgets('M20: a meal time without plans has no "Geplant", one '
        'without eaten entries no "Gegessen"', (tester) async {
      final harness = await mealDay(
        eaten: _eaten,
        planned: [food('p9', 'Quark', MealType.dinner, kcal: 100, hour: 19)],
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);

      await _openLunchPage(tester);
      expect(find.byKey(MealPageKeys.plannedHeading), findsNothing);
      expect(find.byKey(MealPageKeys.eatenHeading), findsOneWidget);

      await tester.tap(find.byTooltip('Zurück'));
      await settle(tester);
      await tester.tap(find.byKey(MealBarKeys.heading('dinner')));
      await settle(tester);
      expect(find.byKey(MealPageKeys.eatenHeading), findsNothing);
      expect(find.byKey(MealPageKeys.plannedHeading), findsOneWidget);
    });

    testWidgets('M20: its entries look like the rows of "Liste"', (
      tester,
    ) async {
      final list = await mealDay(
        eaten: _eaten,
        planned: _planned,
        view: FoodListView.list,
      );
      await list.pumpHome(tester);
      final inList = [
        for (final (text, _) in textsIn(
          tester,
          find.byKey(DiaryMealsSectionKeys.entryTile('e1')).first,
        ))
          text,
      ];
      await tester.pumpWidget(const SizedBox.shrink());

      final harness = await mealDay(
        eaten: _eaten,
        planned: _planned,
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);
      await _openLunchPage(tester);

      expect(inList, isNotEmpty, reason: 'setup');
      expect([
        for (final (text, _) in textsIn(
          tester,
          _inPage(find.byKey(DiaryMealsSectionKeys.entryTile('e1'))).first,
        ))
          text,
      ], inList);
    });

    testWidgets('M20: the back arrow and the back key close the page and '
        'the diary stands on the same day', (tester) async {
      final harness = await mealDay(eaten: _eaten, view: FoodListView.bars);
      await harness.pumpHome(tester);
      final dayBefore = dayLabelLines(tester);

      await _openLunchPage(tester);
      await tester.tap(find.byTooltip('Zurück'));
      await settle(tester);
      expect(_page, findsNothing);
      expect(dayLabelLines(tester), dayBefore);

      await _openLunchPage(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(_page, findsNothing);
      expect(dayLabelLines(tester), dayBefore);
    });
  });

  group('M21', () {
    testWidgets('M21: the nutrition table is the one of the eat page', (
      tester,
    ) async {
      final harness = await mealDay(
        eaten: _eaten,
        planned: _planned,
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);

      await _openLunchPage(tester);

      expect(_inPage(find.byType(EatLabelTable)), findsOneWidget);
    });
  });

  group('M22', () {
    Future<void> expectSelected(WidgetTester tester, Key side) async {
      expect(
        find.descendant(
          of: find.byKey(side),
          matching: find.byKey(MealPageKeys.switchSelected),
        ),
        findsOneWidget,
      );
    }

    testWidgets('M22: "Nach Plan" on in the diary: the switch starts on '
        '"Mit Geplantem"; the other side changes the table at once, not '
        'the diary', (tester) async {
      final harness = await mealDay(
        eaten: _eaten,
        planned: _planned,
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);
      final diaryNumbers = macroNumbers(tester, 'lunch');

      await _openLunchPage(tester);
      await expectSelected(tester, MealPageKeys.switchWithPlanned);
      final withPlans = textUnder(tester, find.byType(EatLabelTable));

      await tester.tap(find.byKey(MealPageKeys.switchEaten));
      await settle(tester);

      await expectSelected(tester, MealPageKeys.switchEaten);
      expect(textUnder(tester, find.byType(EatLabelTable)), isNot(withPlans));
      await tester.tap(find.byTooltip('Zurück'));
      await settle(tester);
      expect(macroNumbers(tester, 'lunch'), diaryNumbers);
    });

    testWidgets('M22: "Nach Plan" off in the diary: the switch starts on '
        '"Gegessen" and the table counts eaten entries only', (tester) async {
      final harness = await mealDay(
        eaten: _eaten,
        planned: _planned,
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);
      await turnAfterPlanOff(tester);

      await _openLunchPage(tester);

      await expectSelected(tester, MealPageKeys.switchEaten);
      final eatenOnly = textUnder(tester, find.byType(EatLabelTable));
      await tester.tap(find.byKey(MealPageKeys.switchWithPlanned));
      await settle(tester);
      expect(textUnder(tester, find.byType(EatLabelTable)), isNot(eatenOnly));
    });

    testWidgets('M22: where "Nach Plan" is not shown (a past day with '
        'plans) the switch starts on "Mit Geplantem"', (tester) async {
      final harness = await mealDay(
        eaten: [
          food('e1', 'Putenbrust', MealType.lunch, kcal: 200, dayOffset: 2),
        ],
        planned: [food('p1', 'Skyr', MealType.lunch, kcal: 100, dayOffset: 2)],
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);
      await tester.tap(find.byKey(DiaryDayNavigatorKeys.previous));
      await settle(tester);

      await _openLunchPage(tester);

      await expectSelected(tester, MealPageKeys.switchWithPlanned);
    });
  });

  group('M23', () {
    testWidgets('M23: the macro tiles read 15 / 50 / 50 with plans and '
        '10 / 40 / 30 eaten only', (tester) async {
      final harness = await mealDay(
        eaten: _eaten,
        planned: _planned,
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);
      await _openLunchPage(tester);

      await tester.tap(find.byKey(MealPageKeys.switchWithPlanned));
      await settle(tester);
      expect(_tileNumbers(tester), [15, 50, 50]);

      await tester.tap(find.byKey(MealPageKeys.switchEaten));
      await settle(tester);
      expect(_tileNumbers(tester), [10, 40, 30]);
    });
  });

  group('M24', () {
    testWidgets('M24: the diary today: the action button opens the side '
        'menu and pushes the diary to the left', (tester) async {
      final harness = await mealDay(eaten: _eaten, view: FoodListView.bars);
      await harness.pumpHome(tester);
      final before = dashboardRect(tester).left;

      await tester.tap(find.byKey(HomeBottomNavBar.actionKey));
      await settle(tester);

      expect(find.byType(HomeActionPanel), findsOneWidget);
      expect(dashboardRect(tester).left, lessThan(before));
    });

    testWidgets('M24: the page has no bottom bar and a fixed "Hinzufügen" '
        'that stays while the page scrolls', (tester) async {
      final harness = await mealDay(
        eaten: [
          for (var i = 0; i < 30; i += 1)
            food('e$i', 'Essen $i', MealType.lunch, kcal: 5),
        ],
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);
      await _openLunchPage(tester);

      expect(find.byType(HomeBottomNavBar), findsNothing);
      expect(find.byKey(MealPageKeys.addButton).hitTestable(), findsOneWidget);
      expect(find.text('Hinzufügen'), findsOneWidget);
      final before = tester.getRect(find.byKey(MealPageKeys.addButton));

      await tester.drag(_page, const Offset(0, -400));
      await settle(tester);

      expect(tester.getRect(find.byKey(MealPageKeys.addButton)), before);
    });

    testWidgets('M24: "Hinzufügen" opens the usual side menu over the '
        'page, which moves left; no jump back, no sheet', (tester) async {
      final harness = await mealDay(eaten: _eaten, view: FoodListView.bars);
      await harness.pumpHome(tester);
      await _openLunchPage(tester);
      final before = tester.getRect(_page).left;

      await tester.tap(find.byKey(MealPageKeys.addButton));
      await settle(tester);

      expect(find.byType(HomeActionPanel), findsOneWidget);
      expect(_page, findsOneWidget, reason: 'the page stays');
      expect(tester.getRect(_page).left, lessThan(before));
    });

    for (final meal in ['breakfast', 'snack']) {
      testWidgets('M24: food added from the page of "$meal" lands at that '
          'meal time on Thursday, and the page shows it', (tester) async {
        final harness = await mealDay(view: FoodListView.bars);
        harness.now = DateTime(2026, 11, 19, 19);
        await harness.pumpHome(tester, signedIn: true);
        await tester.tap(mealPageTarget(meal));
        await settle(tester);
        await tester.tap(find.byKey(MealPageKeys.addButton));
        await settle(tester);

        await addSkyrByQuickEntry(tester);

        final skyr = harness.log.entries.singleWhere((e) => e.name == 'Skyr');
        expect(skyr.mealType.name, meal);
        expect(skyr.loggedAt.day, 19);
        expect(_page, findsOneWidget, reason: 'the page shows again');
        expect(_inPage(find.text('Skyr')), findsWidgets);
      });
    }

    testWidgets('M24: on another day the food lands on that day', (
      tester,
    ) async {
      final harness = await mealDay(view: FoodListView.bars);
      await harness.pumpHome(tester, signedIn: true);
      await tester.tap(find.byKey(DiaryDayNavigatorKeys.previous));
      await settle(tester);
      await tester.tap(mealPageTarget('breakfast'));
      await settle(tester);
      await tester.tap(find.byKey(MealPageKeys.addButton));
      await settle(tester);

      await addSkyrByQuickEntry(tester);

      final skyr = harness.log.entries.singleWhere((e) => e.name == 'Skyr');
      expect(skyr.mealType, MealType.breakfast);
      expect(skyr.loggedAt.day, 18, reason: 'Wednesday, not today');
    });
  });
}
