import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../product_search_hub/acceptance/search_hub_scenario.dart'
    show fullLabel, hit, searchTest, vorratFood;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Sources: K113 and K114 in lib/features/inventory/CRITERIA.md (#1062): the
// bin and the other buttons of the bottom row stand in the dock.

void main() {
  testWidgets('K113: Vorrat item: the bin stands in the dock, left of the main '
      'button, with the keyboard open', (tester) async {
    await openItemPage(tester, skyr());
    expectOpensReady(tester);
    final dock = find.byKey(eatDockKey);
    expect(
      find.descendant(of: dock, matching: find.byKey(eatDockBinKey)),
      findsOneWidget,
    );
    expect(
      tester.getRect(find.byKey(eatDockBinKey)).right,
      lessThanOrEqualTo(tester.getRect(mainButton).left + 1),
      reason: 'the bin is left of the main button',
    );
    expect(mainText(tester), contains('Ins Tagebuch'));
  });

  testWidgets('K113: a tap on the bin closes the keyboard and opens the amount '
      'of K70 at once', (tester) async {
    await openItemPage(tester, skyr());
    expectOpensReady(tester);
    await tester.tap(find.byKey(eatDockBinKey));
    await dockSettle(tester);

    expect(keyboardOpen(tester), isFalse, reason: 'the keyboard closed');
    expect(
      find.byKey(const Key('inventory_item_amount_dialog_field')),
      findsOneWidget,
      reason: 'the amount of K70 is open',
    );
  });

  searchTest('K113: a food from the search, not in the Vorrat: no bin', (
    tester,
  ) async {
    await openApfelPage(tester);
    expectDock(tester);
    expect(find.byKey(eatDockBinKey), findsNothing);
  });

  searchTest('K113: search, own pack with a rest (S55): no bin', (
    tester,
  ) async {
    await openSearchPage(
      tester,
      'Skyr Natur',
      vorrat: [vorratFood('Skyr Natur', left: 97, manual: true)],
    );
    expectDock(tester);
    expect(find.byKey(eatDockBinKey), findsNothing);
  });

  searchTest('K113: search while collecting, a food in the Vorrat (S12): no '
      'bin', (tester) async {
    await openSearchPage(
      tester,
      'Skyr Natur',
      vorrat: [vorratFood('Skyr Natur', left: 97)],
      hits: [
        hit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
      ],
      collectingFirst: true,
    );
    expectDock(tester);
    expect(find.byKey(eatDockBinKey), findsNothing);
  });

  testWidgets('K113: a cooked meal: no bin in the dock; "Wegwerfen" stays in '
      'the card "Mahlzeit"', (tester) async {
    await openMealPage(tester, chili());
    expectDock(tester);
    expect(find.byKey(eatDockBinKey), findsNothing);
    expect(find.byKey(const Key('eat_meal_action_throw_away')), findsOneWidget);
  });

  searchTest('K114: a brand food that offers "In den Vorrat": the icon stands '
      'in the dock left of the main button', (tester) async {
    await openSearchPage(
      tester,
      'Skyr Natur Milbona',
      typed: 'Skyr',
      hits: [hit('Skyr Natur', brand: 'Milbona', nutrition: fullLabel(62))],
    );
    expectDock(tester);
    expect(
      find.descendant(
        of: find.byKey(eatDockKey),
        matching: find.byKey(eatDockToVorratKey),
      ),
      findsOneWidget,
    );
    expect(
      tester.getRect(find.byKey(eatDockToVorratKey)).right,
      lessThanOrEqualTo(tester.getRect(mainButton).left + 1),
    );
  });

  testWidgets('K114: a Vorrat item: the bin only, no icon "In den Vorrat"', (
    tester,
  ) async {
    await openItemPage(tester, skyr());
    expectDock(tester);
    expect(find.byKey(eatDockBinKey), findsOneWidget);
    expect(find.byKey(eatDockToVorratKey), findsNothing);
  });

  testWidgets('K114: bin and main button stay in the dock with the keyboard '
      'closed', (tester) async {
    await openItemPage(tester, skyr());
    expectOpensReady(tester);
    await closeKeyboard(tester);
    final dock = find.byKey(eatDockKey);
    expect(
      find.descendant(of: dock, matching: find.byKey(eatDockBinKey)),
      findsOneWidget,
    );
    expect(find.descendant(of: dock, matching: mainButton), findsOneWidget);
  });
}
