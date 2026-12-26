import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'prepared_meal_edit_header.dart';

import 'acceptance_harness.dart' show settle;
import 'meal_edit_harness.dart';

// Source: K19 and K20 in lib/features/inventory/CRITERIA.md (issue #903,
// bug 1). Common setup: "100 g Mehl" and "50 g Mehl" cooked into 4 Portionen
// from the one Vorrat item "Mehl" (200 g before, 50 g left).

Future<MealEditApp> _pump(WidgetTester tester) => pumpMealEdit(
  tester,
  items: [flour('mehl', 200)],
  rows: [
    (name: 'Mehl', grams: 100, from: ['mehl']),
    (name: 'Mehl', grams: 50, from: ['mehl']),
  ],
);

/// The meal's detail page after a save: opened anew.
Future<void> _detailPage(WidgetTester tester) => reopenMeal(tester);

void main() {
  group('K19: saving the edited meal', () {
    testWidgets('K19: the 100 g ingredient to 120 g: "Mehl" 120 g and "Mehl" '
        '50 g, no open row', (tester) async {
      final app = await _pump(tester);
      await openEditor(tester);
      await openAmountField(tester, 0);
      await typeAmount(tester, 0, '120');

      await saveEditor(tester);

      expect(storedIngredients(app), ['120 g Mehl', '50 g Mehl']);
      expect(app.meal.pendingRecipeIngredients, isEmpty);
      await _detailPage(tester);
      expect(find.text('120 g'), findsOneWidget);
      expect(find.text('50 g'), findsOneWidget);
      expect(find.text('Mehl'), findsNWidgets(2));
    });

    testWidgets('K19: the portions from 4 to 2: 2 Portionen, both "Mehl" '
        'ingredients, each filling its own row', (tester) async {
      final app = await _pump(tester);
      await openEditor(tester);

      await fewerPortions(tester, 2);
      await saveEditor(tester);

      expect(app.meal.totalPortions, 2);
      expect(app.meal.remainingPortions, 2);
      expect(storedIngredients(app), ['100 g Mehl', '50 g Mehl']);
      expect(app.meal.pendingRecipeIngredients, isEmpty);
      expect(
        app.meal.components.map(
          (component) => component.pendingRecipeIngredient,
        ),
        ['100 g Mehl', '50 g Mehl'],
        reason: 'each ingredient fills its own recipe row',
      );
      await _detailPage(tester);
      expect(find.text('Mehl'), findsNWidgets(2));
      expect(find.textContaining('2\u00a0Portionen im Vorrat'), findsOneWidget);
    });

    testWidgets('K19: nothing but the name: the new name, both "Mehl" '
        'ingredients unchanged', (tester) async {
      final app = await _pump(tester);
      await openEditor(tester);

      await tester.enterText(
        find.byKey(PreparedMealEditHeader.nameKey),
        'Pfannkuchen mit Mehl',
      );
      await settle(tester);
      await saveEditor(tester);

      expect(app.meal.name, 'Pfannkuchen mit Mehl');
      expect(storedIngredients(app), ['100 g Mehl', '50 g Mehl']);
      expect(app.meal.totalPortions, 4);
      expect(app.stock('mehl'), 50, reason: 'the Vorrat is unchanged');
      await _detailPage(tester);
      expect(find.text('Pfannkuchen mit Mehl'), findsWidgets);
      expect(find.text('Mehl'), findsNWidgets(2));
    });
  });

  group('K20: never more than the Vorrat holds', () {
    testWidgets('K20: 100 g one to 150 g, 50 g one unchanged: allowed, the '
        'save works, 0 g left', (tester) async {
      final app = await _pump(tester);
      await openEditor(tester);
      await openAmountField(tester, 0);
      await typeAmount(tester, 0, '150');

      await saveEditor(tester);

      expect(storedIngredients(app), ['150 g Mehl', '50 g Mehl']);
      expect(app.stock('mehl'), 0);
    });

    testWidgets('K20: 100 g one to 151 g or more: not reachable, the two '
        'together stay at 200 g at most', (tester) async {
      final app = await _pump(tester);
      await openEditor(tester);
      await openAmountField(tester, 0);

      // K155: a number the food cannot take leaves the amount before typing.
      await typeAmount(tester, 0, '151');
      expect(amountInRow(0, '100 g'), findsOneWidget);
      await typeAmount(tester, 0, '200');
      expect(amountInRow(0, '100 g'), findsOneWidget);
      expect(amountInRow(1, '50 g'), findsOneWidget);

      await saveEditor(tester);
      expect(storedIngredients(app), ['100 g Mehl', '50 g Mehl']);
      expect(app.stock('mehl'), 50);
    });

    testWidgets('K20: 50 g one removed, then 100 g one to 200 g: allowed, the '
        'save works, 0 g left', (tester) async {
      final app = await _pump(tester);
      await openEditor(tester);
      await removeEditorRow(tester, 1);
      await openAmountField(tester, 0);

      await typeAmount(tester, 0, '200');

      expect(amountInRow(0, '200 g'), findsOneWidget);
      await saveEditor(tester);
      expect(storedIngredients(app), ['200 g Mehl']);
      expect(app.stock('mehl'), 0);
      expect(app.meal.pendingRecipeIngredients, ['50 g Mehl']);
      await _detailPage(tester);
      expect(openRow('50 g Mehl'), findsOneWidget);
    });

    testWidgets('K20: 100 g one to 50 g, then 50 g one to 150 g: allowed, '
        '200 g together', (tester) async {
      final app = await _pump(tester);
      await openEditor(tester);
      await openAmountField(tester, 0);
      await typeAmount(tester, 0, '50');
      await openAmountField(tester, 1);

      await typeAmount(tester, 1, '150');

      expect(amountInRow(0, '50 g'), findsOneWidget);
      expect(amountInRow(1, '150 g'), findsOneWidget);
      await saveEditor(tester);
      expect(storedIngredients(app), ['50 g Mehl', '150 g Mehl']);
      expect(app.stock('mehl'), 0);
    });
  });
}
