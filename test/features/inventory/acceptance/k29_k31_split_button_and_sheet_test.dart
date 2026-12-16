import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import 'acceptance_harness.dart';
import 'plan_days_support.dart';

// Source: K29-K31 and K41 in lib/features/inventory/CRITERIA.md (#942).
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

  testWidgets('K29: the plan button has a part "Planen" and an arrow', (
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

  testWidgets('K30: "Planen" plans today, Mittagessen, 60 g at once', (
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

  testWidgets('K31: the arrow opens "Für welche Tage?" with the food name', (
    tester,
  ) async {
    await openHafer(tester);

    await openDaysSheet(tester);

    expect(planSheetTitle, findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.textContaining('Haferflocken'),
      ),
      findsWidgets,
      reason: 'the sheet names the food',
    );
    expect(planConfirm, findsOneWidget);
    // Must not: meal chips, an amount field in the sheet.
    expect(find.byType(ChoiceChip), findsNothing);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      ),
      findsNothing,
    );
  });

  testWidgets('K31: the sheet is the standard sheet: handle, X, fixed button', (
    tester,
  ) async {
    await openHafer(tester);

    await openDaysSheet(tester);

    expect(find.byType(AppSheet), findsOneWidget);
    expect(find.byKey(AppSheet.handleKey), findsOneWidget);
    expect(find.byKey(AppSheet.closeKey), findsOneWidget, reason: 'the X');
    expect(
      find.descendant(
        of: find.byKey(AppSheet.scrollKey),
        matching: planConfirm,
      ),
      findsNothing,
      reason: 'the confirm button is fixed at the bottom, not in the scroll',
    );
  });

  Future<void> expectClosedWithoutPlan(
    WidgetTester tester,
    VorratAcceptance app,
  ) async {
    expect(planSheetTitle, findsNothing);
    expect(app.plans.plans, isEmpty);
    expect(
      find.byKey(const Key('inventory_item_amount_dialog_confirm_button')),
      findsOneWidget,
      reason: 'the eat page stays open',
    );
    expect(find.textContaining('60'), findsWidgets);
  }

  testWidgets('K31: the X closes the sheet, nothing is planned', (
    tester,
  ) async {
    final app = await openHafer(tester);
    await openDaysSheet(tester);

    await tester.tap(find.byKey(AppSheet.closeKey));
    await settle(tester);

    await expectClosedWithoutPlan(tester, app);
  });

  testWidgets('K31: a tap beside the sheet closes it, nothing is planned', (
    tester,
  ) async {
    final app = await openHafer(tester);
    await openDaysSheet(tester);

    await tester.tapAt(const Offset(10, 10));
    await settle(tester);

    await expectClosedWithoutPlan(tester, app);
  });

  testWidgets('K31: system back closes the sheet, nothing is planned', (
    tester,
  ) async {
    final app = await openHafer(tester);
    await openDaysSheet(tester);

    await tester.binding.handlePopRoute();
    await settle(tester);

    await expectClosedWithoutPlan(tester, app);
  });

  testWidgets('K31: dragging the sheet down closes it, nothing is planned', (
    tester,
  ) async {
    final app = await openHafer(tester);
    await openDaysSheet(tester);

    await tester.fling(find.byType(AppSheet), const Offset(0, 600), 2000);
    await settle(tester);

    await expectClosedWithoutPlan(tester, app);
  });

  testWidgets('K41: the arrow part is as high as "Planen", edges flush', (
    tester,
  ) async {
    await openHafer(tester);

    // The visible shapes, not the 48 dp tap targets around them.
    final planShape = tester.getRect(
      find.descendant(of: planPart, matching: find.byType(Material)).first,
    );
    final arrowShape = tester.getRect(
      find.descendant(of: planArrow, matching: find.byType(Material)).first,
    );

    expect(arrowShape.height, closeTo(planShape.height, 0.5));
    expect(arrowShape.top, closeTo(planShape.top, 0.5));
    expect(arrowShape.bottom, closeTo(planShape.bottom, 0.5));
  });

  testWidgets('K41: at text scale 2.0 both parts stay equally high, flush', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openHafer(tester);

    final planShape = tester.getRect(
      find.descendant(of: planPart, matching: find.byType(Material)).first,
    );
    final arrowShape = tester.getRect(
      find.descendant(of: planArrow, matching: find.byType(Material)).first,
    );

    expect(arrowShape.height, closeTo(planShape.height, 0.5));
    expect(arrowShape.top, closeTo(planShape.top, 0.5));
    expect(arrowShape.bottom, closeTo(planShape.bottom, 0.5));
  });
}
