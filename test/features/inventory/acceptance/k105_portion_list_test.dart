import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../product_search_hub/acceptance/search_hub_scenario.dart'
    show searchTest;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Source: K105 in lib/features/inventory/CRITERIA.md (#1062): the portion
// list of a food, from the top.

const _new = '+ Neue Portion';

void main() {
  Future<void> vorratList(
    WidgetTester tester,
    InventoryItem item,
    List<String> expected, {
    List<EatenBefore> before = const [],
  }) async {
    await openItemPage(tester, item, before: before);
    expectDock(tester);
    expect(await listOf(tester), expected);
  }

  testWidgets('K105: Magerquark, 320 g left, Portion 150 g, last 250 g', (
    tester,
  ) async {
    await vorratList(
      tester,
      magerquark(),
      [
        'Gramm',
        '¼ Packung (125 g)',
        'Portion (150 g)',
        '½ Packung (250 g)',
        'Zuletzt (250 g)',
        'Alles (320 g)',
        _new,
      ],
      before: [ateBefore('Bio Magerquark Natur', amount: 250)],
    );
  });

  testWidgets('K105: search Apfel, Klein, Mittel, Groß, never eaten', (
    tester,
  ) async {
    await openApfelPage(tester);
    expectDock(tester);
    expect(await listOf(tester), [
      'Gramm',
      'Klein (90 g)',
      'Mittel (125 g)',
      'Groß (165 g)',
      _new,
    ]);
  });

  testWidgets('K105: Skyr, 97 g left, Portion 150 g (left out: more than is '
      'left), last 50 g', (tester) async {
    await vorratList(
      tester,
      skyr(),
      ['Gramm', 'Zuletzt (50 g)', 'Alles (97 g)', _new],
      before: [ateBefore('Skyr Natur', amount: 50)],
    );
  });

  testWidgets('K105: Milch, 600 ml left, last 200 ml', (tester) async {
    await vorratList(
      tester,
      milch(),
      [
        'Milliliter',
        '¼ Packung (250 ml)',
        '½ Packung (500 ml)',
        'Zuletzt (200 ml)',
        'Alles (600 ml)',
        _new,
      ],
      before: [ateBefore('Milch', amount: 200, unit: ConsumedUnit.milliliters)],
    );
  });

  testWidgets('K105: Eier, 10 Stück, weight per piece 60 g known', (
    tester,
  ) async {
    await vorratList(tester, eier(pieceWeight: 60), [
      'Gramm',
      'Stück (60 g)',
      'Alles (10 Stück)',
      _new,
    ]);
  });

  testWidgets('K105: Eier, 10 Stück, no weight: no "Gramm", the main button '
      'shows no kcal', (tester) async {
    await vorratList(tester, eier(), ['Stück', 'Alles (10 Stück)', _new]);
    expect(mainText(tester), isNot(contains('kcal')));
  });

  testWidgets('K105: Skyr, packs of 500 g, 1000 g left, Portion 150 g, never '
      'eaten: package rows among the portions', (tester) async {
    await vorratList(tester, skyr(left: 1000, initial: 1000, quantity: 2), [
      'Gramm',
      '¼ Packung (125 g)',
      'Portion (150 g)',
      '½ Packung (250 g)',
      'Packung (500 g)',
      'Alles (1000 g)',
      _new,
    ]);
  });

  testWidgets('K105: Skyr, one pack of 500 g, 500 g left: no "Packung 500 g" '
      '(same as "Alles")', (tester) async {
    await vorratList(tester, skyr(left: 500, serving: null), [
      'Gramm',
      '¼ Packung (125 g)',
      '½ Packung (250 g)',
      'Alles (500 g)',
      _new,
    ]);
  });

  testWidgets('K105: Skyr, one pack of 500 g, 200 g left: no "½ Packung", no '
      '"Packung"', (tester) async {
    await vorratList(tester, skyr(left: 200, serving: null), [
      'Gramm',
      '¼ Packung (125 g)',
      'Alles (200 g)',
      _new,
    ]);
  });

  testWidgets('K105: "Zuletzt" and "Alles" are not there for a food from the '
      'search that I never ate', (tester) async {
    await openApfelPage(tester);
    expectDock(tester);
    final rows = await listOf(tester);
    expect(rows.where((r) => r.startsWith('Zuletzt')), isEmpty);
    expect(rows.where((r) => r.startsWith('Alles')), isEmpty);
  });

  searchTest('K105: Apfel eaten as 2x Klein: "Zuletzt 180 g" is in the list, '
      'picking it gives 180 "Gramm"', (tester) async {
    await openApfelPage(
      tester,
      before: [ateBefore('Apfel', amount: 180, portion: 'Klein')],
    );
    expectDock(tester);
    final rows = await listOf(tester);
    expect(rows, contains('Zuletzt (180 g)'));
    await pickPortion(tester, 'Zuletzt (180 g)');
    expect(numberText(tester), '180');
    expect(portionFieldText(tester), 'Gramm');
  });

  testWidgets('K105: eating 2 Eier without a weight: the diary gets Eier '
      'without kcal, the Vorrat loses 2 Stück', (tester) async {
    final world = await openItemPage(tester, eier());
    expectOpensReady(tester);
    await pressKeys(tester, ['2']);
    await tapMain(tester);

    expect(world.diary.entries, hasLength(1));
    expect(world.diary.entries.single.name, 'Eier');
    expect(world.diary.entries.single.totalKcal, 0);
    expect(world.vorrat.items.single.currentAmount, 8 * 1000);
  });
}
