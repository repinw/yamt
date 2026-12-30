import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_plan_days_grid.dart';
import 'package:yamt/features/diary/presentation/diary_plan_details_page.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plan_days_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/food_snack_bar_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../../inventory/acceptance/acceptance_harness.dart' show settle;
import 'am_harness.dart';

// Source: AM10 in lib/features/diary/CRITERIA.md (user 2026-12-29, "alle
// ähnliche seiten umbauen"). The plan is for tomorrow, 13.12., Frühstück.

List<String> _when(WidgetTester tester) =>
    textsUnder(tester, whenText).map(plainWords).toList();

/// Finds [words], also with the spaces that hold a date together.
Finder _message(String words) => find.byWidgetPredicate(
  (widget) => widget is Text && plainWords(widget.data ?? '') == words,
);

Future<void> _pickMeal(WidgetTester tester, MealType meal) async {
  await tester.tap(whenPill);
  await settle(tester);
  final choice = find.byKey(EatWhenMenu.mealKey(MealType.sectionOrder.first));
  expect(
    tester.getTopLeft(choice).dy,
    greaterThanOrEqualTo(tester.getRect(whenText).bottom),
    reason: 'the choice lies below the day and the meal',
  );
  await tester.tap(find.byKey(EatWhenMenu.mealKey(meal)));
  await settle(tester);
}

Future<void> _pickDay(WidgetTester tester, String day) async {
  await tester.tap(whenPill);
  await settle(tester);
  await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
  await settle(tester);
  expect(find.text('Verschieben auf'), findsOneWidget);
  await tester.tap(find.text(day));
  await tester.tap(find.text('OK'));
  await settle(tester);
}

Future<void> _undo(WidgetTester tester) async {
  await tester.tap(find.text('Rückgängig'));
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('AM10: "13. Dez." above "Frühstück" as text, "Verschieben" '
      'alone at the right end; a tap on the text does nothing', (tester) async {
    await openPlan(tester, plannedHaferflocken());

    expect(_when(tester), ['13. Dez.', 'Frühstück']);
    expect(textsUnder(tester, whenPill), ['Verschieben']);
    expect(find.text('Planen'), findsNothing);
    final row = tester.getRect(find.byKey(const Key('eat_head_top_row')));
    expect(row.right - tester.getRect(whenPill).right, lessThan(48));

    await tester.tap(whenText, warnIfMissed: false);
    await settle(tester);
    expect(find.byKey(EatWhenMenu.pickDayKey), findsNothing);
  });

  testWidgets(
    'GP3: the values of a planned quick entry stand under "Geplant"',
    (tester) async {
      await openPlan(tester, kuchen());
      expect(find.text('Geplant'), findsOneWidget);
      expect(find.text('Gegessen'), findsNothing);
    },
  );

  testWidgets('AM10: "Verschieben", "Abendessen": the plan moves at once, the '
      'page stays, "Rückgängig" puts it back', (tester) async {
    final account = await openPlan(tester, plannedHaferflocken());
    await _pickMeal(tester, MealType.dinner);

    expect(account.plans.plans.single.mealType, MealType.dinner);
    expect(account.plans.plans.single.loggedAt, DateTime(2026, 12, 13, 8));
    expect(_when(tester), ['13. Dez.', 'Abendessen']);
    expectFoodSnackBar(
      tester,
      'Haferflocken zum Abendessen verschoben',
      'Haferflocken',
    );
    expect(mainText(tester), 'Wie geplant gegessen');
    expect(mainEnabled(tester), isFalse);

    await _undo(tester);
    expect(account.plans.plans.single.mealType, MealType.breakfast);
    expect(_when(tester), ['13. Dez.', 'Frühstück']);
  });

  testWidgets('AM10: the calendar is titled "Verschieben auf"; 15 December '
      'moves the plan, the page stays, "Rückgängig" puts it back', (
    tester,
  ) async {
    final account = await openPlan(tester, plannedHaferflocken());
    await _pickDay(tester, '15');

    expect(account.plans.plans.single.loggedAt, DateTime(2026, 12, 15, 8));
    expect(_when(tester), ['15. Dez.', 'Frühstück']);
    expectFoodSnackBar(
      tester,
      'Haferflocken auf den 15. Dez. verschoben',
      'Haferflocken',
    );
    expect(mainEnabled(tester), isFalse);
    expect(_message('Geht erst am 15. Dez.'), findsOneWidget);

    await _undo(tester);
    expect(account.plans.plans.single.loggedAt, DateTime(2026, 12, 13, 8));
    expect(_when(tester), ['13. Dez.', 'Frühstück']);
  });

  testWidgets('AM10: 12 December: "Heute" above "Frühstück", "Auf heute '
      'verschoben", "Wie geplant gegessen" can be tapped', (tester) async {
    final account = await openPlan(tester, plannedHaferflocken());
    await _pickDay(tester, '12');

    expect(account.plans.plans.single.loggedAt, DateTime(2026, 12, 12, 8));
    expect(_when(tester), ['Heute', 'Frühstück']);
    expectFoodSnackBar(
      tester,
      'Haferflocken auf heute verschoben',
      'Haferflocken',
    );
    expect(mainText(tester), 'Wie geplant gegessen');
    expect(mainEnabled(tester), isTrue);
  });

  testWidgets('AM10: moved away from a day that is empty then, "Auch planen '
      'für…" still plans the copy', (tester) async {
    final account = await openPlan(tester, plannedHaferflocken());
    await _pickDay(tester, '15');
    final copy = find.byKey(DiaryPlanDetailsPage.copyKey);
    await tester.ensureVisible(copy);
    await settle(tester);
    await tester.tap(copy);
    await settle(tester);
    await tester.tap(
      find.byKey(DiaryPlanDaysGrid.dayKey(DateTime(2026, 12, 17))),
    );
    await settle(tester);
    await tester.tap(find.byKey(DiaryPlanDaysSheet.confirmKey));
    await settle(tester);

    expect(
      account.plans.plans.map((plan) => DateUtils.dateOnly(plan.loggedAt)),
      unorderedEquals([DateTime(2026, 12, 15), DateTime(2026, 12, 17)]),
    );
    expectFoodSnackBar(tester, 'An 1 weiteren Tag geplant', 'Haferflocken');
  });

  testWidgets('AM10: moved to Abendessen and to today, "Wie geplant gegessen" '
      'logs it at Abendessen today', (tester) async {
    final account = await openPlan(tester, plannedHaferflocken());
    await _pickMeal(tester, MealType.dinner);
    await _pickDay(tester, '12');

    expect(_when(tester), ['Heute', 'Abendessen']);
    expectFoodSnackBar(
      tester,
      'Haferflocken auf heute verschoben',
      'Haferflocken',
    );
    expect(mainText(tester), 'Wie geplant gegessen');
    expect(mainEnabled(tester), isTrue);

    await tester.tap(find.byKey(DiaryPlanDetailsPage.acceptButtonKey));
    await settle(tester);
    expect(account.plans.plans, isEmpty);
    final eaten = account.log.entries.single;
    expect(eaten.mealType, MealType.dinner);
    expect(DateUtils.dateOnly(eaten.loggedAt), DateTime(2026, 12, 12));
  });

  testWidgets('AM10: removed after a move to another day, "Rückgängig" brings '
      'the plan back at the new day', (tester) async {
    final account = await openPlan(tester, plannedHaferflocken());
    await _pickDay(tester, '15');
    final remove = find.byKey(DiaryPlanDetailsPage.removeKey);
    await tester.ensureVisible(remove);
    await settle(tester);
    await tester.tap(remove);
    await settle(tester);
    expect(account.plans.plans, isEmpty);

    await _undo(tester);
    expect(account.plans.plans.single.loggedAt, DateTime(2026, 12, 15, 8));
  });

  testWidgets('AM10: a typed 80 stays typed and unsaved while the plan moves; '
      '"Plan speichern" keeps the new place', (tester) async {
    final account = await openPlan(tester, plannedHaferflocken());
    await dockEnterAmount(tester, '80');
    await settle(tester);
    await _pickMeal(tester, MealType.dinner);
    await _pickDay(tester, '15');

    expect(account.plans.plans.single.consumedAmount, 60);
    expect(account.plans.plans.single.mealType, MealType.dinner);
    expect(numberText(tester), '80');
    expect(mainText(tester), 'Plan speichern');

    await tester.tap(find.byKey(DiaryPlanDetailsPage.acceptButtonKey));
    await settle(tester);
    expectFoodSnackBar(tester, 'Plan geändert', 'Haferflocken');
    final saved = account.plans.plans.single;
    expect(saved.consumedAmount, 80);
    expect(saved.mealType, MealType.dinner);
    expect(saved.loggedAt, DateTime(2026, 12, 15, 8));
  });

  testWidgets('AM10: a move that cannot be saved says so and shows the old '
      'day and meal again', (tester) async {
    final account = await openPlan(tester, plannedHaferflocken());
    account.plans.writeShouldFail = true;
    await _pickMeal(tester, MealType.dinner);
    expect(find.text('Plan konnte nicht geändert werden'), findsOneWidget);
    expect(_when(tester), ['13. Dez.', 'Frühstück']);

    await _pickDay(tester, '15');
    expect(_when(tester), ['13. Dez.', 'Frühstück']);
    expect(account.plans.plans.single.loggedAt, DateTime(2026, 12, 13, 8));
  });

  testWidgets('AM10: text size 2.0: every word whole, "Verschieben" in a '
      'second row at the right end', (tester) async {
    await openPlan(tester, plannedHaferflocken());
    useScreen(tester, 2);
    await settle(tester);

    for (final (words, within) in [
      ('13. Dez.', whenText),
      ('Frühstück', whenText),
      ('Verschieben', whenPill),
    ]) {
      final text = paragraphOf(words, within: within);
      expectShownInFull(tester, text);
      expectNotClipped(tester, text, words);
      expectPartsOnOneLine(tester, text, [words]);
    }
    final text = tester.getRect(whenText);
    final button = tester.getRect(whenPill);
    // It does not fit beside "13. Dez." above "Frühstück" at this size.
    expect(button.top, greaterThanOrEqualTo(text.bottom - 0.5));
    expect(button.right, inInclusiveRange(360 - 48, 360));
    expect(tester.takeException(), isNull);
  });
}
