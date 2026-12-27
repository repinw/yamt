// P5: after "Planen" no window, dialog or sheet about missing ingredients
// comes; only the message "<Name> für … geplant" with "Rückgängig" stays, and
// it can be tapped. The Vorrat holds none of the ingredients. Today is
// Wednesday 2026-12-23.
//
// Red for the right reason today: after planning, the dialog "1 Zutat fehlt.
// Auf die Einkaufsliste setzen?" (ShoppingPlanNeedsDialog) comes and covers
// the message.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_entry_ink_well.dart';
import 'package:yamt/features/inventory/data/recipe_version_repository.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_plan_needs_dialog.dart';

import 'acceptance_harness.dart';
import 'list_harness.dart';
import 'recipe_plan_harness.dart';
import 'version_harness.dart' show versionOf;

void _expectNoWindow() {
  expect(find.byType(ShoppingPlanNeedsDialog), findsNothing);
  expect(find.byType(Dialog), findsNothing);
  expect(find.textContaining('fehlt'), findsNothing);
  expect(find.textContaining('Einkaufsliste'), findsNothing);
}

/// The message is there and "Rückgängig" in it removes every plan just made.
Future<void> _expectMessageAndUndo(
  WidgetTester tester,
  PlanWorld world, {
  required int plans,
  String? name,
}) async {
  _expectNoWindow();
  if (name != null) {
    expect(find.textContaining('$name für'), findsOneWidget);
  }
  expect(find.textContaining('geplant'), findsOneWidget);
  expect(await world.plans(), hasLength(plans));
  await world.app.tapText(tester, 'Rückgängig');
  expect(await world.plans(), isEmpty);
}

Future<void> _pickThursdayAndConfirm(
  WidgetTester tester,
  PlanWorld world,
) async {
  await tester.tap(find.byKey(PlanKeys.day(24)));
  await world.app.settle(tester);
  await tester.tap(find.byKey(PlanKeys.submit));
  await world.app.settle(tester);
}

void main() {
  testWidgets('P5: "Planen" on the recipe page, Thursday: only the message '
      'with "Rückgängig"', (tester) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);
    await world.app.openRecipe(tester, 'shakshuka');
    await world.openSheet(tester);

    await _pickThursdayAndConfirm(tester, world);

    await _expectMessageAndUndo(tester, world, name: 'Shakshuka', plans: 1);
  });

  testWidgets('P5: the long press on its Kochbuch row, "Planen": only the '
      'message', (tester) async {
    final world = await PlanWorld.open(tester);
    await world.start(tester);

    await tester.longPress(find.byKey(ListKeys.row('shakshuka')));
    await world.app.settle(tester);
    await world.app.tapText(tester, 'Planen');
    await _pickThursdayAndConfirm(tester, world);

    await _expectMessageAndUndo(tester, world, name: 'Shakshuka', plans: 1);
  });

  testWidgets('P5: the long press on its card in "Favoriten", "Planen": only '
      'the message', (tester) async {
    final world = await PlanWorld.open(
      tester,
      recipes: [listRecipe('shakshuka', 'Shakshuka', kcal: 324, pinned: true)],
    );
    await world.start(tester);
    await world.app.chooseRow(tester, CardRow.favourites);

    await tester.longPress(find.byKey(ListKeys.card('shakshuka')));
    await world.app.settle(tester);
    await tester.tap(find.byKey(CookbookEntryInkWell.planKey));
    await world.app.settle(tester);
    await _pickThursdayAndConfirm(tester, world);

    await _expectMessageAndUndo(tester, world, name: 'Shakshuka', plans: 1);
  });

  testWidgets('P5: two days with the Fassung "Scharf" selected: one message '
      'for both days, no window', (tester) async {
    final world = await PlanWorld.open(tester);
    await world.real(
      () =>
          RecipeVersionRepository(
            scope: (
              householdId: 'h1',
              firestore: world.app.kitchen.firestore,
              cipher: world.app.kitchen.cipher,
            ),
          ).save(
            versionOf(
              withEstimate(
                listRecipe(
                  'shakshuka',
                  'Shakshuka',
                  lines: const ['300 g Reis', '1 Dose Mais'],
                ),
                kcal: 380,
                protein: 20,
                carbs: 18,
                fat: 24,
              ),
              id: 'scharf',
              name: 'Scharf',
            ),
          ),
    );
    await world.start(tester);
    await world.app.openRecipe(tester, 'shakshuka');
    await tester.tap(find.byKey(const ValueKey<String>('recipe-version')));
    await world.app.settle(tester);
    await tester.tap(
      find.byKey(const ValueKey<String>('recipe-version-scharf')),
    );
    await world.app.settle(tester);
    await world.openSheet(tester);
    await tester.tap(find.byKey(PlanKeys.day(24)));
    await world.app.settle(tester);
    await tester.tap(find.byKey(PlanKeys.day(26)));
    await world.app.settle(tester);
    await tester.tap(find.byKey(PlanKeys.meal(MealType.dinner)));
    await world.app.settle(tester);
    await tester.tap(find.byKey(PlanKeys.submit));
    await world.app.settle(tester);

    _expectNoWindow();
    expect(find.text('Shakshuka für 2 Tage geplant'), findsOneWidget);
    expect(await world.plans(), hasLength(2));
    await world.app.tapText(tester, 'Rückgängig');
    expect(await world.plans(), isEmpty);
  });

  testWidgets('P5: the Vorlage "Müsli-Schale" planned from its page: only the '
      'message with its name', (tester) async {
    final world = await PlanWorld.open(
      tester,
      recipes: [listVorlage('bowl', 'Müsli-Schale')],
    );
    await world.start(tester);
    await world.app.openRecipe(tester, 'bowl');
    await world.openSheet(tester);

    await _pickThursdayAndConfirm(tester, world);

    await _expectMessageAndUndo(tester, world, name: 'Müsli-Schale', plans: 1);
  });

  testWidgets('P5: the Vorlage "Müsli-Schale" planned by a long press: only '
      'the message', (tester) async {
    final world = await PlanWorld.open(
      tester,
      recipes: [listVorlage('bowl', 'Müsli-Schale')],
    );
    await world.start(tester);
    await world.app.chooseRow(tester, CardRow.templates);

    await tester.longPress(find.byKey(ListKeys.card('bowl')));
    await world.app.settle(tester);
    await tester.tap(find.byKey(CookbookEntryInkWell.planKey));
    await world.app.settle(tester);
    await world.app.tapText(tester, 'OK');

    // The day picker's message names no recipe today; only the message and
    // its "Rückgängig" are asked for here.
    await _expectMessageAndUndo(tester, world, plans: 1);
  });
}
