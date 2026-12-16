import 'package:flutter/widgets.dart' show Key, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';

import '../../../support/prepared_meal_test_data.dart';
import 'acceptance_harness.dart';
import 'plan_days_support.dart';
import 'search_plan_support.dart';

// Source: K45 in lib/features/inventory/CRITERIA.md (#942). Today is
// 2026-12-12, the top reads "Heute · Mittagessen" or a later day. The row with
// a past day at the top is not covered here.
void main() {
  testWidgets('K45: Vorrat item: "Haferflocken für heute geplant"', (
    tester,
  ) async {
    final item = haferflocken();
    final app = await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      now: planToday12,
    );
    await openEatPage(tester, grams: 60);

    await tester.tap(planPart);
    await settle(tester);

    expect(app.plans.plans, hasLength(1));
    expect(app.plans.plans.single.mealType, MealType.lunch);
    expect(find.text('Haferflocken für heute geplant'), findsOneWidget);
  });

  testWidgets('K45: cooked meal: "Linsencurry für heute geplant"', (
    tester,
  ) async {
    final meal = preparedMealTestData(
      name: 'Linsencurry',
      totalPortions: 4,
      remainingPortions: 4,
    );
    final app = await pumpVorrat(
      tester,
      items: [haferflocken()],
      openItemId: 'hafer-1',
      now: planToday12,
      preparedMeals: [meal],
      openMealId: meal.id,
    );
    await openMealEatPage(tester);

    await tester.tap(planPart);
    await settle(tester);

    expect(app.plans.plans, hasLength(1));
    expect(find.text('Linsencurry für heute geplant'), findsOneWidget);
  });

  final today = DateTime(2026, 12, 12, 12);

  testWidgets('K45: food "Apfel" from the search: "Apfel für heute geplant"', (
    tester,
  ) async {
    final run = await planFoodFromSearch(
      tester,
      name: 'Apfel',
      aiEstimated: false,
      now: today,
      loggedAt: today,
    );

    expect(run.plans.plans, hasLength(1));
    expect(find.text('Apfel für heute geplant'), findsOneWidget);
    expect(find.text('Für den Tag geplant'), findsNothing);
  });

  testWidgets('K45: AI estimate "Linsensuppe": "Linsensuppe für heute '
      'geplant"', (tester) async {
    final run = await planFoodFromSearch(
      tester,
      name: 'Linsensuppe',
      aiEstimated: true,
      now: today,
      loggedAt: today,
    );

    expect(run.plans.plans, hasLength(1));
    expect(find.text('Linsensuppe für heute geplant'), findsOneWidget);
    expect(find.text('Für den Tag geplant'), findsNothing);
  });

  testWidgets('K45: "Einplanen" on tomorrow, food from the search: "Apfel '
      'für morgen geplant"', (tester) async {
    final run = await planFoodFromSearch(
      tester,
      name: 'Apfel',
      aiEstimated: false,
      now: today,
      loggedAt: DateTime(2026, 12, 13, 12),
    );

    expect(run.plans.plans, hasLength(1));
    expect(find.text('Apfel für morgen geplant'), findsOneWidget);
    expect(find.text('Für den Tag geplant'), findsNothing);
  });

  testWidgets('K45: "Einplanen" on 2026-12-15, AI estimate: names the food '
      'and the date', (tester) async {
    final run = await planFoodFromSearch(
      tester,
      name: 'Linsensuppe',
      aiEstimated: true,
      now: today,
      loggedAt: DateTime(2026, 12, 15, 12),
    );

    expect(run.plans.plans, hasLength(1));
    // The date format is not fixed.
    final message = find.byWidgetPredicate((widget) {
      if (widget is! Text) return false;
      final text = widget.data ?? '';
      return text.startsWith('Linsensuppe für ') &&
          text.endsWith(' geplant') &&
          text.contains('15') &&
          !text.contains('heute') &&
          !text.contains('Tage');
    }, description: 'message "Linsensuppe für <date> geplant"');
    expect(message, findsOneWidget);
    expect(find.text('Für den Tag geplant'), findsNothing);
  });

  testWidgets('K45: "Einplanen" on tomorrow, Vorrat item: "Haferflocken für '
      'morgen geplant"', (tester) async {
    final item = haferflocken();
    final app = await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      now: today,
    );
    await openEatPage(tester, grams: 60);
    await tester.tap(find.byKey(const Key('eat_page_when_button')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('eat_page_when_pick_day')));
    await settle(tester);
    await tester.tap(find.text('13').last);
    await settle(tester);
    await tester.tap(find.text('OK').last);
    await settle(tester);
    await tester.tap(
      find.byKey(const Key('inventory_item_amount_dialog_confirm_button')),
    );
    await settle(tester);

    expect(app.plans.plans, hasLength(1));
    expect(find.text('Haferflocken für morgen geplant'), findsOneWidget);
    expect(find.text('Für den Tag geplant'), findsNothing);
  });
}
