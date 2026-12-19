// M30 of lib/features/diary/CRITERIA.md (#1015 step 2): the meal page shows
// loading, then the food list's load error, never a false empty meal. The
// page is opened by its address, so that it starts before the day's data.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

const _loadError = 'Mahlzeiten konnten nicht geladen werden';
const _retry = 'Erneut versuchen';

final String _lunch = AppRoutes.homeDiaryMealPath('lunch');

Finder get _page => find.byKey(MealPageKeys.page);

/// Nothing that stands for a meal: no macro tile, no heading, no table.
void _expectNoFalseMeal(WidgetTester tester) {
  for (final kind in DiaryBudgetMacroKind.values) {
    expect(
      find.byKey(MealPageKeys.macroTile(kind)),
      findsNothing,
      reason: 'no macro tile at 0 while the meal is not known',
    );
  }
  expect(find.byKey(MealPageKeys.eatenHeading), findsNothing);
  expect(find.byKey(MealPageKeys.plannedHeading), findsNothing);
  expect(find.byType(EatLabelTable), findsNothing, reason: 'no table of zeros');
  expect(
    find.text('Noch nichts gegessen'),
    findsNothing,
    reason: 'no empty meal',
  );
}

void main() {
  testWidgets('M30: while the day loads the page shows a loading state, not '
      'an empty meal', (tester) async {
    final harness = await mealDay(
      eaten: [food('e1', 'Putenbrust', MealType.lunch, protein: 30)],
      view: FoodListView.bars,
    );
    final never = Completer<void>();
    harness.log.onReadEntriesForDay = (day) async {
      await never.future;
      return const [];
    };
    await harness.pumpHome(tester, location: _lunch);

    expect(_page, findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(MealPageKeys.title),
        matching: find.text('Mittagessen'),
      ),
      findsOneWidget,
    );
    _expectNoFalseMeal(tester);
    expect(find.byKey(MealPageKeys.loading), findsOneWidget);
  });

  testWidgets('M30: a failed load shows the load error with "Erneut '
      'versuchen" on the page, not an empty meal', (tester) async {
    final harness = await mealDay(
      eaten: [food('e1', 'Putenbrust', MealType.lunch, protein: 30)],
      view: FoodListView.bars,
    );
    harness.log.onReadEntriesForDay = (day) async =>
        throw StateError('the day cannot be read');
    await harness.pumpHome(tester, location: _lunch);

    expect(_page, findsOneWidget);
    expect(
      find.descendant(of: _page, matching: find.text(_loadError)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _page, matching: find.text(_retry)),
      findsOneWidget,
    );
    _expectNoFalseMeal(tester);
    expect(find.byKey(MealPageKeys.loading), findsNothing);
  });

  testWidgets('M30: "Erneut versuchen" with a load that works shows the '
      'meal time as in M20', (tester) async {
    final harness = await mealDay(
      eaten: [food('e1', 'Putenbrust', MealType.lunch, protein: 30)],
      view: FoodListView.bars,
    );
    harness.log.onReadEntriesForDay = (day) async =>
        throw StateError('the day cannot be read');
    await harness.pumpHome(tester, location: _lunch);
    expect(
      find.descendant(of: _page, matching: find.text(_loadError)),
      findsOneWidget,
      reason: 'setup',
    );

    harness.log.onReadEntriesForDay = null;
    await tester.tap(find.descendant(of: _page, matching: find.text(_retry)));
    await settle(tester);

    expect(find.text(_loadError), findsNothing);
    expect(find.byKey(MealPageKeys.eatenHeading), findsOneWidget);
    expect(find.byKey(DiaryMealsSectionKeys.entryTile('e1')), findsOneWidget);
    expect(
      find.byKey(MealPageKeys.macroTile(DiaryBudgetMacroKind.protein)),
      findsOneWidget,
    );
    expect(find.byType(EatLabelTable), findsOneWidget);
  });
}
