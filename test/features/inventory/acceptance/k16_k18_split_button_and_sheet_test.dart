import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';

import 'acceptance_harness.dart';
import 'plan_days_support.dart';

// Source: K16-K18 in lib/features/inventory/CRITERIA.md (#942, user decision
// 2026-12-09). The sheet and the arrow do not exist yet.
void main() {
  Future<VorratAcceptance> openHafer(WidgetTester tester) async {
    final item = haferflocken();
    final app = await pumpVorrat(
      tester,
      items: [item],
      openItemId: item.id,
      now: planToday,
    );
    await openEatPage(tester, grams: 60);
    return app;
  }

  testWidgets('K16: the plan button has a part "Planen" and an arrow', (
    tester,
  ) async {
    await openHafer(tester);

    expect(planPart, findsOneWidget);
    expect(
      find.descendant(of: planPart, matching: find.text('Planen')),
      findsOneWidget,
    );
    expect(planArrow, findsOneWidget, reason: 'an arrow beside "Planen"');
  });

  testWidgets('K17: "Planen" plans today, Mittagessen, 60 g at once', (
    tester,
  ) async {
    final app = await openHafer(tester);

    await tester.tap(planPart);
    await settle(tester);

    expect(find.byType(DatePickerDialog), findsNothing);
    expect(planSheetTitle, findsNothing);
    expect(find.text('Für welche Tage?'), findsNothing);
    expect(
      app.plans.plans,
      hasLength(1),
      reason: 'one plan is saved without a further question',
    );
    final plan = app.plans.plans.single;
    expect(plan.name, 'Haferflocken');
    expect(plan.loggedAt.year, 2026);
    expect(plan.loggedAt.month, 12);
    expect(plan.loggedAt.day, 9);
    expect(plan.mealType, MealType.lunch);
    expect(plan.consumedAmount, 60);
    expect(
      find.byKey(const Key('inventory_item_amount_dialog_confirm_button')),
      findsNothing,
      reason: 'the eat page closes',
    );
  });

  testWidgets('K18: the arrow opens "Für welche Tage?" with the food name', (
    tester,
  ) async {
    await openHafer(tester);

    await openDaysSheet(tester);

    expect(planSheetTitle, findsOneWidget);
    expect(find.text('Für welche Tage?'), findsOneWidget);
    expect(find.textContaining('Planen'), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.textContaining('Haferflocken'),
      ),
      findsWidgets,
      reason: 'the kicker holds "Planen" and the food name',
    );
    expect(planConfirm, findsOneWidget);
    // Must not: meal chips, an amount field in the sheet.
    expect(find.byType(ChoiceChip), findsNothing);
    // The eat page under the sheet keeps its own amount field.
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      findsNothing,
    );
  });

  testWidgets('K18: closing the sheet plans nothing, the page keeps 60 g', (
    tester,
  ) async {
    final app = await openHafer(tester);
    await openDaysSheet(tester);

    // Closing keeps the eat page open with 60 g.
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);

    expect(planSheetTitle, findsNothing);
    expect(app.plans.plans, isEmpty);
    expect(
      find.byKey(const Key('inventory_item_amount_dialog_confirm_button')),
      findsOneWidget,
    );
    expect(find.textContaining('60'), findsWidgets);
  });
}
