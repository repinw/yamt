// M31 of lib/features/diary/CRITERIA.md (#1015 step 2): the nutrition table
// of the meal page sums incomplete values as the meal table of the Vorrat
// does: exact sums, a minimum ("mind. ...") where an entry lacks the value.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_nutrient_details.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';

import '../../inventory/acceptance/k152_harness.dart'
    show MealAmount, eatSkyrMitHafer;
import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

/// "mind. " and a value of the table: the no-break space between number and
/// unit is the one that the meal table of the Vorrat sets.
String _atLeast(String number) => 'mind. $number\u00A0g';

/// Putenbrust: every value known, with sugar 0,5 g and salt 0,2 g.
CalorieEntry _turkey() {
  final day = runDay(3);
  final at = DateTime(day.year, day.month, day.day, 12);
  return CalorieEntry.create(
    id: 'turkey',
    userId: 'user-1',
    name: 'Putenbrust',
    mealType: MealType.lunch,
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 200,
    per100Protein: 30,
    per100Carbs: 4,
    per100Fat: 8,
    loggedAt: at,
    createdAt: at,
    updatedAt: at,
    nutrientDetails: const CalorieNutrientDetails(
      per100Sugar: 0.5,
      per100Salt: 0.2,
    ),
  );
}

/// A quick entry: kcal and macros only, no sugar, no salt.
CalorieEntry _quick(String id) => food(
  id,
  'Schnell',
  MealType.lunch,
  kcal: 100,
  protein: 5,
  carbs: 6,
  fat: 2,
);

Future<String> _table(
  WidgetTester tester, {
  required List<CalorieEntry> eaten,
  List<CalorieEntry> planned = const [],
  bool withPlanned = false,
}) async {
  final harness = await mealDay(
    eaten: eaten,
    planned: planned,
    view: FoodListView.bars,
  );
  await harness.pumpHome(
    tester,
    location: AppRoutes.homeDiaryMealPath('lunch'),
  );
  if (planned.isNotEmpty) {
    final side = withPlanned
        ? MealPageKeys.switchWithPlanned
        : MealPageKeys.switchEaten;
    await tester.ensureVisible(find.byKey(side));
    await tester.tap(find.byKey(side));
    await settle(tester);
  }
  final table = find.byType(EatLabelTable);
  await tester.ensureVisible(table);
  await settle(tester);
  return textUnder(tester, table);
}

void main() {
  testWidgets('M31: Putenbrust and a quick entry: energy and macros are '
      'exact sums, sugar and salt a minimum', (tester) async {
    final text = await _table(tester, eaten: [_turkey(), _quick('q1')]);

    expect(text, contains('300 kcal'), reason: 'energy is the exact sum');
    expect(text, contains('35'), reason: 'protein 30 + 5 g');
    expect(text, contains('10'), reason: 'carbs 4 + 6 g');
    expect(text, isNot(contains(_atLeast('35'))));
    expect(text, isNot(contains(_atLeast('10'))));
    expect(text, contains(_atLeast('0,5')), reason: 'sugar is a minimum');
    expect(text, contains(_atLeast('0,2')), reason: 'salt is a minimum');
  });

  testWidgets('M31: every entry lists sugar: the sum is exact, no "mind."', (
    tester,
  ) async {
    final text = await _table(tester, eaten: [_turkey()]);

    expect(text, contains('0,5 g'));
    expect(text, isNot(contains('mind.')));
  });

  testWidgets('M31: "Mit Geplantem": a plan that lacks sugar and salt makes '
      'them a minimum', (tester) async {
    final eaten = [_turkey()];
    final planned = [
      food('p1', 'Skyr', MealType.lunch, kcal: 100, protein: 10),
    ];

    final eatenOnly = await _table(tester, eaten: eaten, planned: planned);
    expect(eatenOnly, isNot(contains('mind.')), reason: 'eaten only: exact');
    expect(eatenOnly, contains('0,5 g'));

    await tester.pumpWidget(const SizedBox.shrink());
    final withPlanned = await _table(
      tester,
      eaten: eaten,
      planned: planned,
      withPlanned: true,
    );
    expect(withPlanned, contains('300 kcal'));
    expect(withPlanned, contains(_atLeast('0,5')));
    expect(withPlanned, contains(_atLeast('0,2')));
  });

  group('M31, changed 2026-12-25: an entry whose own value is a minimum', () {
    /// "Skyr mit Hafer", 1 portion, saved by the eat page: Ballaststoffe
    /// "mind. 5 g". Moved to the meal time of these tests.
    Future<CalorieEntry> skyrEntry(WidgetTester tester) async {
      final eaten = (await eatSkyrMitHafer(
        tester,
        MealAmount.onePortion,
      )).entry;
      await tester.pumpWidget(const SizedBox.shrink());
      final day = runDay(3);
      final at = DateTime(day.year, day.month, day.day, 12);
      return eaten.copyWith(
        id: 'skyr-hafer-entry',
        userId: 'user-1',
        mealType: MealType.lunch,
        loggedAt: at,
      );
    }

    /// An exact entry: [name], [fiber] g of Ballaststoffe, nothing else.
    CalorieEntry exact(String name, double fiber) {
      final day = runDay(3);
      final at = DateTime(day.year, day.month, day.day, 12);
      return CalorieEntry.create(
        id: name,
        userId: 'user-1',
        name: name,
        mealType: MealType.lunch,
        consumedAmount: 100,
        consumedUnit: ConsumedUnit.grams,
        per100Kcal: 370,
        per100Protein: 13,
        per100Carbs: 59,
        per100Fat: 7,
        loggedAt: at,
        createdAt: at,
        updatedAt: at,
        nutrientDetails: CalorieNutrientDetails(per100Fiber: fiber),
      );
    }

    testWidgets('M31: the minimum "mind. 5 g" and "Haferflocken" 3 g exact '
        'sum to "mind. 8 g"', (tester) async {
      final skyr = await skyrEntry(tester);

      final text = await _table(
        tester,
        eaten: [skyr, exact('Haferflocken', 3)],
      );

      expect(text, contains(_atLeast('8')));
    });

    testWidgets('M31: "Haferflocken" 3 g and "Apfel" 2,4 g, both exact: '
        '"5,4 g", no "mind."', (tester) async {
      final text = await _table(
        tester,
        eaten: [exact('Haferflocken', 3), exact('Apfel', 2.4)],
      );

      expect(text, contains('5,4 g'));
      expect(text, isNot(contains('mind.')));
    });

    testWidgets('M31: the minimum "mind. 5 g" alone stays "mind. 5 g"', (
      tester,
    ) async {
      final skyr = await skyrEntry(tester);

      final text = await _table(tester, eaten: [skyr]);

      expect(text, contains(_atLeast('5')));
    });
  });
}
