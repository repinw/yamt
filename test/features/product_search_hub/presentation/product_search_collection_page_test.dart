import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_amount_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../acceptance/collect_scenario.dart';
import '../acceptance/search_hub_harness.dart';
import '../acceptance/search_hub_scenario.dart';

/// The main button of the page for one own pack.
const _confirmKey = Key('inventory_item_amount_dialog_confirm_button');

Future<void> _pickMeal(WidgetTester tester, MealType meal) async {
  await tester.tap(find.byKey(EatWhenMenu.buttonKey));
  await settle(tester);
  await tester.tap(find.byKey(EatWhenMenu.mealKey(meal)));
  await settle(tester);
}

void main() {
  searchTest('the list: another meal changes the label and the save', (
    tester,
  ) async {
    final app = await openCollecting(tester, essen, hits: appleAndRice());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await openList(tester, 1);
    expect(find.text('Heute · Frühstück'), findsOneWidget);

    await _pickMeal(tester, MealType.dinner);
    expect(find.text('Heute · Abendessen'), findsOneWidget);
    await tester.tap(find.textContaining('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries.single.mealType, MealType.dinner);
    expect(find.byKey(openPageButtonKey), findsOneWidget);
  });

  searchTest('the list: another day moves the entries to that day', (
    tester,
  ) async {
    final app = await openCollecting(tester, essen, hits: appleAndRice());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await openList(tester, 1);

    await tester.tap(find.byKey(EatWhenMenu.buttonKey));
    await settle(tester);
    await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
    await settle(tester);
    await tester.tap(find.text('20'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(find.text('Heute · Frühstück'), findsNothing);

    await tester.tap(find.textContaining('Ins Tagebuch'));
    await settle(tester);
    final entry = app.diary.entries.single;
    expect(DateUtils.dateOnly(entry.loggedAt), DateTime(2026, 12, 20));
    expect(entry.mealType, MealType.breakfast);
  });

  searchTest('the day and meal of the list also hold for the bar', (
    tester,
  ) async {
    final app = await openCollecting(tester, essen, hits: appleAndRice());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await openList(tester, 1);
    await _pickMeal(tester, MealType.lunch);
    await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
    await settle(tester);

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);
    expect(app.diary.entries.single.mealType, MealType.lunch);
  });

  group('a later day plans (K30)', () {
    final laterDay = ProductSearchHubRouteArgs.diary(
      preselectedMealType: MealType.lunch,
      preselectedLoggedAt: DateTime(2026, 12, 24, 12),
    );

    searchTest('a new food is planned, not eaten, and not kept', (
      tester,
    ) async {
      final app = await openCollecting(tester, laterDay, hits: appleAndRice());
      await typeSearch(tester, 'Apfel');
      await collect(tester, 'Vergro');
      await tester.tap(find.text('Einplanen'));
      await settle(tester);

      expect(app.diary.entries, isEmpty);
      expect(app.planned.plans.map((plan) => plan.name), ['Apfel']);
      expect(app.planned.plans.single.consumedAmount, 90);
      expect(
        DateUtils.dateOnly(app.planned.plans.single.loggedAt),
        DateTime(2026, 12, 24),
      );
      expect(app.vorrat.items, isEmpty, reason: 'a plan takes no stock');
      expect(find.byKey(openPageButtonKey), findsOneWidget);
    });

    searchTest('an own pack is planned and its stock stays', (tester) async {
      final app = await openCollecting(
        tester,
        laterDay,
        vorrat: [vorratFood('Skyr', serving: 150)],
      );
      await typeSearch(tester, 'Skyr');
      await collect(tester, 'Skyr');
      await tester.tap(find.text('Einplanen'));
      await settle(tester);

      expect(app.diary.entries, isEmpty);
      expect(app.planned.plans.map((plan) => plan.name), ['Skyr']);
      expect(app.vorrat.items.single.currentAmount, 500);
    });
  });

  group('a row tap while collecting (K29)', () {
    searchTest('on an own pack: the page opens, its amount joins', (
      tester,
    ) async {
      await openCollecting(
        tester,
        essen,
        hits: appleAndRice(),
        vorrat: [vorratFood('Skyr', serving: 150)],
      );
      await typeSearch(tester, 'Apfel');
      await collect(tester, 'Vergro');
      await typeSearch(tester, 'Skyr');
      await tester.tap(
        find.descendant(of: rowOf('Skyr'), matching: find.text('Skyr')),
      );
      await settle(tester);
      expect(find.byKey(EatAmountRuler.fieldKey), findsOneWidget);
      await tester.enterText(find.byKey(EatAmountRuler.fieldKey), '80');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(_confirmKey));
      await settle(tester);

      expect(find.byKey(searchFieldKey), findsOneWidget, reason: 'back');
      expect(barOf(2), findsWidgets, reason: 'the amount joined');
      expect(find.text(barText('Skyr', '80 g')), findsOneWidget);
    });

    searchTest('on a food that is collected: its amount changes, no second '
        'row', (tester) async {
      await openCollecting(
        tester,
        essen,
        vorrat: [vorratFood('Skyr', serving: 150)],
      );
      await typeSearch(tester, 'Skyr');
      await collect(tester, 'Skyr');
      expect(find.text(barText('Skyr', '150 g')), findsOneWidget);
      await typeSearch(tester, 'Skyr');
      await tester.tap(
        find.descendant(of: rowOf('Skyr'), matching: find.text('Skyr')),
      );
      await settle(tester);
      await tester.enterText(find.byKey(EatAmountRuler.fieldKey), '80');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(_confirmKey));
      await settle(tester);

      expect(barOf(1), findsWidgets, reason: 'still one food');
      expect(find.text(barText('Skyr', '80 g')), findsOneWidget);
    });
  });
}
