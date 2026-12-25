import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../../product_search_hub/acceptance/generic_scenario.dart'
    show serverFood;
import '../../product_search_hub/acceptance/search_hub_scenario.dart'
    show fullLabel, hit, searchTest, typeSearch, vorratFood;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Sources: K109 and K110 in lib/features/inventory/CRITERIA.md (#1062): more
// typed than there is, and the amount a page starts with.

const _limitOf = 'Nur noch ';

Finder _line(String text) => find.byWidgetPredicate(
  (widget) => widget is Text && plainOf(widget) == text,
  description: 'the line "$text"',
);

/// The line stands directly above the number, inside the dock.
void _expectLine(WidgetTester tester, String text) {
  expect(_line(text), findsOneWidget, reason: 'the line "$text"');
  expect(
    find.descendant(of: find.byKey(eatDockKey), matching: _line(text)),
    findsOneWidget,
    reason: 'the line stands in the dock',
  );
  expect(
    tester.getBottomLeft(_line(text)).dy,
    lessThanOrEqualTo(tester.getTopLeft(find.byKey(eatDockNumberKey)).dy + 1),
    reason: 'directly above the number',
  );
  expect(mainEnabled(tester), isFalse, reason: 'the main button is locked');
}

void _expectNoLine(WidgetTester tester) {
  expect(find.textContaining(_limitOf), findsNothing);
  expect(mainEnabled(tester), isTrue, reason: 'the main button can be tapped');
}

void main() {
  group('K109: more typed than there is', () {
    testWidgets('K109: Skyr, 97 g: 1000 shows "Nur noch 97 g da", then 90 '
        'takes the line away', (tester) async {
      await openItemPage(
        tester,
        skyr(),
        before: [ateBefore('Skyr Natur', amount: 150)],
      );
      expectOpensReady(tester);
      await typeNumber(tester, '1000');
      _expectLine(tester, 'Nur noch 97 g da');

      await pressKeys(tester, [
        'delete',
        'delete',
        'delete',
        'delete',
        '9',
        '0',
      ]);
      expect(numberText(tester), '90');
      _expectNoLine(tester);
    });

    searchTest('K109: search, own pack Skyr with 97 g left (S55): 1000 g', (
      tester,
    ) async {
      await openSearchPage(
        tester,
        'Skyr Natur',
        vorrat: [vorratFood('Skyr Natur', left: 97, manual: true)],
      );
      expectOpensReady(tester);
      await typeNumber(tester, '1000');
      _expectLine(tester, 'Nur noch 97 g da');
    });

    searchTest('K109: search while collecting, Skyr lies in the Vorrat '
        '(S12): 1000 g', (tester) async {
      await openSearchPage(
        tester,
        'Skyr Natur',
        vorrat: [vorratFood('Skyr Natur', left: 97)],
        hits: [
          hit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
        ],
        collectingFirst: true,
      );
      expectOpensReady(tester);
      await typeNumber(tester, '1000');
      _expectLine(tester, 'Nur noch 97 g da');
    });

    searchTest('K109: search, brand Skyr not in the Vorrat: 1000 g shows no '
        'line, the button can be tapped', (tester) async {
      await openSearchPage(
        tester,
        'Skyr Natur Milbona',
        typed: 'Skyr',
        hits: [hit('Skyr Natur', brand: 'Milbona', nutrition: fullLabel(62))],
      );
      expectOpensReady(tester);
      await typeNumber(tester, '1000');
      _expectNoLine(tester);
    });

    searchTest('K109: search, generic Apfel: 5 "Klein (90 g)" shows no line', (
      tester,
    ) async {
      await openApfelPage(tester);
      expectOpensReady(tester);
      await typeNumber(tester, '5');
      expect(portionFieldText(tester), 'Klein (90 g)');
      _expectNoLine(tester);
    });

    testWidgets('K109: meal Chili, 1140 g left, "Gramm": 1200', (tester) async {
      await openMealPage(tester, chili());
      expectOpensReady(tester);
      await openPortionList(tester);
      await pickPortion(tester, 'Gramm');
      await typeNumber(tester, '1200');
      _expectLine(tester, 'Nur noch 1140 g da');
    });

    testWidgets('K109: meal Chili, 3 portions left, "Portion": 4', (
      tester,
    ) async {
      await openMealPage(tester, chili());
      expectOpensReady(tester);
      await typeNumber(tester, '4');
      _expectLine(tester, 'Nur noch 3 Portionen da');
    });

    testWidgets('K109: Milch, 600 ml left: 800 ml', (tester) async {
      await openItemPage(tester, milch());
      expectOpensReady(tester);
      await typeNumber(tester, '800');
      _expectLine(tester, 'Nur noch 600 ml da');
    });

    testWidgets('K109: Eier, 3 Stück left: 4', (tester) async {
      await openItemPage(tester, eier(left: 3));
      expectOpensReady(tester);
      await typeNumber(tester, '4');
      _expectLine(tester, 'Nur noch 3 Stück da');
    });
  });

  group('K110: the amount a page starts with', () {
    testWidgets('K110: Vorrat Magerquark, eaten 250 g last time: 250, Gramm', (
      tester,
    ) async {
      await openItemPage(
        tester,
        magerquark(),
        before: [ateBefore('Bio Magerquark Natur', amount: 250)],
      );
      expectOpensReady(tester, number: '250');
      expect(portionFieldText(tester), 'Gramm');
    });

    searchTest('K110: search, generic Apfel, never eaten: 1, Klein (90 g)', (
      tester,
    ) async {
      await openApfelPage(tester);
      expectOpensReady(tester, number: '1');
      expect(portionFieldText(tester), 'Klein (90 g)');
    });

    searchTest('K110: search, brand food with Portion 30 g, never eaten: 1, '
        'Portion (30 g)', (tester) async {
      await openSearchPage(
        tester,
        'Skyr Natur Milbona',
        typed: 'Skyr',
        hits: [
          hit(
            'Skyr Natur',
            brand: 'Milbona',
            serving: 30,
            nutrition: fullLabel(62),
          ),
        ],
      );
      expectOpensReady(tester, number: '1');
      expect(portionFieldText(tester), 'Portion (30 g)');
    });

    searchTest('K110: search, brand Skyr not in the Vorrat, eaten 200 g last '
        'time: 200, Gramm', (tester) async {
      await openSearchPage(
        tester,
        'Skyr Natur Milbona',
        typed: 'Skyr',
        hits: [hit('Skyr Natur', brand: 'Milbona', nutrition: fullLabel(62))],
        before: [ateBefore('Skyr Natur', brand: 'Milbona', amount: 200)],
      );
      expectOpensReady(tester, number: '200');
      expect(portionFieldText(tester), 'Gramm');
    });

    searchTest('K110: search, "200g apfel" typed, eaten 90 g last time: 200, '
        'Gramm', (tester) async {
      await openApfelPage(
        tester,
        typed: '200g apfel',
        before: [ateBefore('Apfel', amount: 90)],
      );
      expectOpensReady(tester, number: '200');
      expect(portionFieldText(tester), 'Gramm');
    });

    searchTest('K110: search, Apfel eaten as 2x Klein last time: 2, Klein '
        '(90 g)', (tester) async {
      await openApfelPage(
        tester,
        before: [ateBefore('Apfel', amount: 180, portion: 'Klein')],
      );
      expectOpensReady(tester, number: '2');
      expect(portionFieldText(tester), 'Klein (90 g)');
    });

    testWidgets('K110: Skyr, 97 g left, eaten 150 g last time: 97, Gramm, no '
        '"Nur noch" line', (tester) async {
      await openItemPage(
        tester,
        skyr(),
        before: [ateBefore('Skyr Natur', amount: 150)],
      );
      expectOpensReady(tester, number: '97');
      expect(portionFieldText(tester), 'Gramm');
      _expectNoLine(tester);
    });

    testWidgets('K110: Skyr in packs of 500 g, ate 1 Packung last time, 300 g '
        'left: 300, Gramm', (tester) async {
      await openItemPage(
        tester,
        skyr(left: 300, serving: null),
        before: [ateBefore('Skyr Natur', amount: 500, portion: 'Packung')],
      );
      expectOpensReady(tester, number: '300');
      expect(portionFieldText(tester), 'Gramm');
    });

    testWidgets('K110: meal Chili, 3 portions left: 1, Portion (380 g)', (
      tester,
    ) async {
      await openMealPage(tester, chili());
      expectOpensReady(tester, number: '1');
      expect(portionFieldText(tester), 'Portion (380 g)');
    });

    testWidgets('K110: meal with only 0,5 portions left: 0,5, Portion (...)', (
      tester,
    ) async {
      await openMealPage(tester, chili(portions: 0.5));
      expectOpensReady(tester, number: '0,5');
      expect(portionFieldText(tester), startsWith('Portion ('));
    });

    testWidgets('K110: Mehl with neither portion nor last amount: 1, Gramm', (
      tester,
    ) async {
      await openItemPage(tester, stockFood('Mehl', left: 1000));
      expectOpensReady(tester, number: '1');
      expect(portionFieldText(tester), 'Gramm');
    });

    testWidgets('K110: Eier, no weight per piece, never eaten: 1, Stück', (
      tester,
    ) async {
      await openItemPage(tester, eier());
      expectOpensReady(tester, number: '1');
      expect(portionFieldText(tester), 'Stück');
    });

    searchTest('K110: Apfel eaten as 2x Klein, "Klein" deleted since: 180, '
        'Gramm', (tester) async {
      // The same Apfel of the server, without the portion "Klein".
      final withoutKlein = serverFood(
        id: 'apfel',
        name: 'Apfel',
        note: 'roh',
        icon: 'apfel',
        kcal: 58,
        fat: 0.5,
        carbs: 11.7,
        protein: 0.42,
        portions: const [
          ('medium', '1 Stück, mittel', 125.0, true),
          ('large', '1 Stück, groß', 165.0, true),
        ],
      );
      await openApfelPage(
        tester,
        server: withoutKlein,
        before: [ateBefore('Apfel', amount: 180, portion: 'Klein')],
      );
      expectOpensReady(tester, number: '180');
      expect(portionFieldText(tester), 'Gramm');
    });
    testWidgets('K110: I ate 250 g, then the diary entry was changed to 100 g: '
        'the page still starts with 250', (tester) async {
      final world = await openItemPage(tester, magerquark(left: 900));
      expectOpensReady(tester);
      await openPortionList(tester);
      await pickPortion(tester, 'Gramm');
      await pressKeys(tester, [...List.filled(6, 'delete'), '2', '5', '0']);
      await tapMain(tester);
      final entry = world.diary.entries.single;
      await world.diary.saveEntry(entry.copyWith(consumedAmount: 100));

      await tester.tap(find.byKey(const Key('inventory_acceptance_open_item')));
      await dockSettle(tester);
      expectOpensReady(tester, number: '250');
      expect(portionFieldText(tester), 'Gramm');
      expect(await listOf(tester), contains('Zuletzt (250 g)'));
    });

    testWidgets('K110: I ate 250 g, then the diary entry was deleted: the '
        'page still starts with 250', (tester) async {
      final world = await openItemPage(tester, magerquark(left: 900));
      expectOpensReady(tester);
      await openPortionList(tester);
      await pickPortion(tester, 'Gramm');
      await pressKeys(tester, [...List.filled(6, 'delete'), '2', '5', '0']);
      await tapMain(tester);
      await world.diary.deleteEntry(world.diary.entries.single.id);
      expect(world.diary.entries, isEmpty);

      await tester.tap(find.byKey(const Key('inventory_acceptance_open_item')));
      await dockSettle(tester);
      expectOpensReady(tester, number: '250');
      expect(await listOf(tester), contains('Zuletzt (250 g)'));
    });

    testWidgets('K110: eaten from the Vorrat, the memory holds the total and '
        'a plain amount has no portion name', (tester) async {
      final memory = EatMemory();
      await openItemPage(tester, magerquark(), memory: memory);
      expectOpensReady(tester);
      await openPortionList(tester);
      await pickPortion(tester, 'Gramm');
      await pressKeys(tester, [...List.filled(6, 'delete'), '2', '5', '0']);
      await tapMain(tester);
      final last = memory.lastOf('Bio Magerquark Natur');
      expect(last?.amount, 250);
      expect(last?.label, isNull);
    });

    searchTest('K110: Skyr Natur by two brands: 200 g of "Milbona" does not '
        'start the page of the other brand', (tester) async {
      final memory = EatMemory(
        before: [ateBefore('Skyr Natur', brand: 'Milbona', amount: 200)],
      );
      await openSearchPage(
        tester,
        'Skyr Natur Ehrmann',
        typed: 'Skyr',
        hits: [hit('Skyr Natur', brand: 'Ehrmann', nutrition: fullLabel(62))],
        memory: memory,
      );
      expectOpensReady(tester, number: '1');
      expect(portionFieldText(tester), 'Gramm');
      expect(
        (await listOf(tester)).where((row) => row.startsWith('Zuletzt')),
        isEmpty,
      );
    });

    testWidgets('K110: Eier without a weight, 2 eaten: the page starts with 1 '
        '"Stück" and has no "Zuletzt"', (tester) async {
      final memory = EatMemory();
      final world = await openItemPage(tester, eier(), memory: memory);
      expectOpensReady(tester, number: '1');
      await pressKeys(tester, ['2']);
      await tapMain(tester);
      expect(world.diary.entries, hasLength(1));

      await tester.tap(find.byKey(const Key('inventory_acceptance_open_item')));
      await dockSettle(tester);
      expectOpensReady(tester, number: '1');
      expect(portionFieldText(tester), 'Stück');
      expect(
        (await listOf(tester)).where((row) => row.startsWith('Zuletzt')),
        isEmpty,
      );
    });

    searchTest('K110: a plan saved with "Einplanen" does not count as last '
        'time', (tester) async {
      final memory = EatMemory();
      await openApfelPage(
        tester,
        memory: memory,
        args: ProductSearchHubRouteArgs.diary(
          preselectedMealType: MealType.lunch,
          preselectedLoggedAt: today.add(const Duration(days: 1)),
        ),
      );
      expectOpensReady(tester, number: '1');
      expect(mainText(tester), contains('Einplanen'));
      await tapMain(tester);

      expect(memory.recorded, isEmpty, reason: 'a plan is not eaten');
      expect(memory.lastOf('Apfel'), isNull);
    });

    searchTest('K110: a food collected with the plus and saved into the '
        'diary counts as last time', (tester) async {
      final memory = EatMemory();
      final app = await openCollecting(
        tester,
        essen,
        hits: [
          hit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
        ],
        moreOverrides: [...memory.provide],
      );
      await typeSearch(tester, 'Apfel');
      await collect(tester, 'Vergro');
      await tester.tap(find.text('Ins Tagebuch'));
      await dockSettle(tester);

      expect(app.diary.entries.single.consumedAmount, 90);
      final last = memory.lastOf('Apfel', brand: 'Vergro');
      expect(last?.amount, 90, reason: 'the amount the list saved');
      expect(last?.unit, ConsumedUnit.grams);
    });
  });
}
