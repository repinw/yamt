import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../../product_search_hub/acceptance/search_hub_scenario.dart'
    show fullLabel, hit, plusOf, searchTest, typeSearch, vorratFood;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Source: K104 in lib/features/inventory/CRITERIA.md (#1062): the dock sits
// directly above the keyboard. The keyboard of the test is the view inset.

const _nutritionTable = Key('inventory_item_nutrition_table');

/// Lets a keyboard of [height] logical pixels rise, as the phone does.
void _raiseKeyboard(WidgetTester tester, double height) {
  tester.view.viewInsets = FakeViewPadding(
    bottom: height * tester.view.devicePixelRatio,
  );
  addTearDown(tester.view.resetViewInsets);
}

double _screenHeight(WidgetTester tester) =>
    tester.view.physicalSize.height / tester.view.devicePixelRatio;

void main() {
  testWidgets('K104: the dock has the number left, the portion list right of '
      'it, and below them the main button "Ins Tagebuch" with the kcal', (
    tester,
  ) async {
    await openItemPage(tester, magerquark());
    expectDock(tester);
    final number = tester.getRect(find.byKey(eatDockNumberKey));
    final field = tester.getRect(find.byKey(eatDockPortionFieldKey));
    final button = tester.getRect(mainButton);
    expect(
      number.right,
      lessThanOrEqualTo(field.left + 1),
      reason: 'number left',
    );
    expect(
      button.top,
      greaterThanOrEqualTo(number.bottom - 1),
      reason: 'below',
    );
    expect(mainText(tester), contains('Ins Tagebuch'));
    expect(mainText(tester), isNot(contains('kcal')), reason: 'K139');
    final dock = find.byKey(eatDockKey);
    for (final key in [
      eatDockNumberKey,
      eatDockPortionFieldKey,
      eatDockMainButtonKey,
    ]) {
      expect(
        find.descendant(of: dock, matching: find.byKey(key)),
        findsOneWidget,
        reason: '$key is in the dock',
      );
    }
  });

  testWidgets('K104: with the keyboard open the dock lies directly above it', (
    tester,
  ) async {
    await openItemPage(tester, magerquark());
    _raiseKeyboard(tester, 300);
    await dockSettle(tester);
    final bottom = tester.getBottomLeft(find.byKey(eatDockKey)).dy;
    expect(
      bottom,
      closeTo(_screenHeight(tester) - 300, 1),
      reason: 'the dock stands on the keyboard',
    );
  });

  testWidgets('K104: the table and the card "Artikel" stand in the part above '
      'the dock', (tester) async {
    await openItemPage(tester, magerquark());
    final dock = find.byKey(eatDockKey);
    expectDock(tester);
    expect(find.byKey(_nutritionTable), findsOneWidget);
    expect(
      find.descendant(of: dock, matching: find.byKey(_nutritionTable)),
      findsNothing,
      reason: 'the table is not in the dock',
    );
    expect(
      tester.getTopLeft(find.byKey(_nutritionTable)).dy,
      lessThan(tester.getTopLeft(dock).dy),
    );
    expect(find.byKey(const Key('eat_item_action_edit')), findsOneWidget);
  });

  testWidgets('K104: closing the keyboard keeps the page open, the dock moves '
      'to the bottom of the page', (tester) async {
    await openItemPage(tester, magerquark());
    _raiseKeyboard(tester, 300);
    await dockSettle(tester);
    await closeKeyboard(tester);
    tester.view.resetViewInsets();
    await dockSettle(tester);

    expectDock(tester);
    expect(
      tester.getBottomLeft(find.byKey(eatDockKey)).dy,
      closeTo(_screenHeight(tester), 1),
      reason: 'the dock is at the bottom of the page',
    );
    expect(find.byKey(_nutritionTable), findsOneWidget);
  });

  testWidgets('K104: one tap on the main button with the keyboard open saves '
      'and closes the page', (tester) async {
    final world = await openItemPage(tester, magerquark());
    expectOpensReady(tester);
    await tapMain(tester);

    expect(world.diary.entries, hasLength(1), reason: 'saved by one tap');
    expect(find.byKey(eatDockKey), findsNothing, reason: 'the page closed');
  });

  searchTest('K104: search, something collected, tap on a row: the main button '
      'reads "Hinzufügen", no "Planen"', (tester) async {
    await openSearchPage(
      tester,
      'Skyr Natur Milbona',
      typed: 'Skyr',
      hits: [
        hit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
        hit(
          'Skyr Natur',
          brand: 'Milbona',
          serving: 150,
          nutrition: fullLabel(62),
        ),
      ],
      collectingFirst: true,
    );
    expectDock(tester);
    expect(mainText(tester), contains('Hinzufügen'));
    expect(mainText(tester), isNot(contains('Ins Tagebuch')));
    expect(find.text('Planen'), findsNothing);
  });

  searchTest('K104: search, nothing collected: the main button reads "Ins '
      'Tagebuch"', (tester) async {
    await openApfelPage(tester);
    expectDock(tester);
    expect(mainText(tester), contains('Ins Tagebuch'));
  });

  searchTest('K104: a later day at the top: the main button reads '
      '"Einplanen"', (tester) async {
    await openApfelPage(
      tester,
      args: ProductSearchHubRouteArgs.diary(
        preselectedMealType: MealType.lunch,
        preselectedLoggedAt: today.add(const Duration(days: 1)),
      ),
    );
    expectDock(tester);
    expect(mainText(tester), contains('Einplanen'));
  });

  searchTest('K104: search, nothing collected, the plus on the own pack '
      '"Brötchen" (4 Stück, no weight) opens its page: "Hinzufügen", no '
      '"Planen"', (tester) async {
    await openCollecting(
      tester,
      essen,
      vorrat: [
        vorratFood('Brötchen', left: 4, unit: InventoryAmountUnit.piece),
      ],
      moreOverrides: [...EatMemory().provide],
    );
    tester.testTextInput.register();
    await typeSearch(tester, 'Brötchen');
    await tester.tap(plusOf('Brötchen'));
    await dockSettle(tester);

    expectDock(tester);
    expect(mainText(tester), contains('Hinzufügen'));
    expect(mainText(tester), isNot(contains('Ins Tagebuch')));
    expect(find.text('Planen'), findsNothing);
    expect(find.text('Einplanen'), findsNothing);
  });

  testWidgets('K104: a Vorrat meal: the main button reads "Ins Tagebuch"', (
    tester,
  ) async {
    await openMealPage(tester, chili());
    expectDock(tester);
    expect(mainText(tester), contains('Ins Tagebuch'));
  });
}
