import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'collect_scenario.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _vorrat = ProductSearchHubRouteArgs.inventory();

int _sum(CollectApp app, String name, int Function(InventoryItem) pick) => [
  for (final item in app.vorrat.items)
    if (item.name == name) pick(item),
].fold(0, (sum, value) => sum + value);

Future<void> _tapAmount(WidgetTester tester, Pattern label) async {
  await tester.tap(find.bySemanticsLabel(label).first);
  await settle(tester);
}

void main() {
  searchTest('K33: a product with a pack of 500 g: 1 Packung, 500 g', (
    tester,
  ) async {
    await openCollecting(
      tester,
      _vorrat,
      hits: [
        hit('Skyr', brand: 'Milbona', size: '500 g', nutrition: fullLabel(63)),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Milbona');
    expect(textWithAnySpace('1 Packung, 500 g'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing, reason: 'asks nothing');
  });

  searchTest('K33: an own pack with 200 g left of 500 g: a new full pack', (
    tester,
  ) async {
    await openCollecting(
      tester,
      _vorrat,
      vorrat: [vorratFood('Skyr', left: 200, initial: 500, weight: '500 g')],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');
    expect(textWithAnySpace('1 Packung, 500 g'), findsOneWidget);
  });

  searchTest('K36: a product without a package size asks first', (
    tester,
  ) async {
    await openCollecting(
      tester,
      _vorrat,
      hits: [hit('Weizenmehl', nutrition: fullLabel(340))],
    );
    await typeSearch(tester, 'Mehl');
    await collect(tester, 'Weizenmehl');
    expect(find.text('Wie viel Weizenmehl?'), findsOneWidget);
    expect(find.text('500 g'), findsOneWidget);
    expect(find.text('1 kg'), findsOneWidget);
    expect(find.text('Hinzufügen'), findsOneWidget, reason: 'S78');
    expect(buttonEnabled(tester, find.text('Hinzufügen')), isFalse);
    expect(find.text('Dazunehmen'), findsNothing, reason: 'S78');
    expect(find.bySemanticsLabel(RegExp('Liste öffnen')), findsNothing);
  });

  // Changed by round 3 (S84, K60): a tap on "1 kg" collects at once and
  // reads "1 kg"; the button is "Hinzufügen" (S78).
  final answers = <String, String>{'"1 kg"': '1 kg', 'a typed 750': '750 g'};
  for (final entry in answers.entries) {
    searchTest('K36: ${entry.key}: ${entry.value} collected', (tester) async {
      await openCollecting(
        tester,
        _vorrat,
        hits: [hit('Weizenmehl', nutrition: fullLabel(340))],
      );
      await typeSearch(tester, 'Mehl');
      await collect(tester, 'Weizenmehl');
      if (entry.key == '"1 kg"') {
        await tester.tap(find.text('1 kg'));
        await settle(tester);
      } else {
        await typeInSheet(tester, '750');
        expect(find.text('Hinzufügen'), findsOneWidget, reason: 'S78');
        expect(buttonEnabled(tester, find.text('Hinzufügen')), isTrue);
        await tester.tap(find.text('Hinzufügen'));
        await settle(tester);
      }
      expect(barOf(1), findsWidgets);
      expect(find.text(entry.value), findsOneWidget);
    });
  }

  searchTest('K36: closing the sheet collects nothing', (tester) async {
    await openCollecting(
      tester,
      _vorrat,
      hits: [hit('Weizenmehl', nutrition: fullLabel(340))],
    );
    await typeSearch(tester, 'Mehl');
    await collect(tester, 'Weizenmehl');
    await tester.tapAt(const Offset(200, 40));
    await settle(tester);
    expect(find.text('Wie viel Weizenmehl?'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Liste öffnen')), findsNothing);
  });

  searchTest('K36: in the way in Essen the plus never asks', (tester) async {
    await openCollecting(
      tester,
      essen,
      hits: [hit('Weizenmehl', nutrition: fullLabel(340))],
    );
    await typeSearch(tester, 'Mehl');
    await collect(tester, 'Weizenmehl');
    expect(find.text('Wie viel Weizenmehl?'), findsNothing);
    expect(barOf(1), findsWidgets);
  });

  searchTest('K34: the list shows packs and unit, a sheet changes the '
      'number of packs', (tester) async {
    await openCollecting(
      tester,
      _vorrat,
      hits: [
        hit(
          'Magerquark',
          brand: 'Milbona',
          size: '250 g',
          nutrition: fullLabel(67),
        ),
      ],
    );
    await typeSearch(tester, 'quark');
    await collect(tester, 'Magerquark Milbona');
    await openList(tester, 1);
    expect(find.text('Magerquark'), findsOneWidget);
    expect(find.text('Milbona'), findsOneWidget, reason: 'brand below');
    expect(find.text('1 Packung'), findsOneWidget);
    expect(find.text('250 g'), findsOneWidget);
    expect(find.text('In den Vorrat'), findsOneWidget, reason: 'no kcal');
    expect(find.textContaining('kcal'), findsNothing);
    expect(find.text('Noch etwas'), findsOneWidget);

    await _tapAmount(tester, RegExp('^Anzahl .* ändern'));
    await typeInSheet(tester, '2');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect(find.text('2 Packungen'), findsOneWidget);
    expect(find.text('je 250 g'), findsOneWidget);
  });

  searchTest('K34 (K60): a loose food of 1000 g shows "1 kg"', (tester) async {
    await openCollecting(
      tester,
      _vorrat,
      hits: [hit('Reis', brand: 'Uncle', nutrition: fullLabel(350))],
    );
    await typeSearch(tester, 'Reis');
    await collect(tester, 'Uncle');
    await tester.tap(find.text('1 kg'));
    await settle(tester);
    await openList(tester, 1);
    expect(find.text('1 kg'), findsOneWidget);
    expect(find.text('1000 g'), findsNothing);
  });

  searchTest('K37: "In den Vorrat" puts packs and loose food into the '
      'Vorrat and closes the search', (tester) async {
    final app = await openCollecting(
      tester,
      _vorrat,
      vorrat: [vorratFood('Skyr', left: 200, initial: 500, weight: '500 g')],
      hits: [
        hit(
          'Magerquark',
          brand: 'Milbona',
          size: '250 g',
          nutrition: fullLabel(67),
        ),
        hit('Weizenmehl', nutrition: fullLabel(340)),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');
    await typeSearch(tester, 'quark');
    await collect(tester, 'Magerquark Milbona');
    await typeSearch(tester, 'Mehl');
    await collect(tester, 'Weizenmehl');
    await tester.tap(find.text('1 kg'));
    await settle(tester);
    await openList(tester, 3);
    await _tapAmount(tester, RegExp('^Anzahl Magerquark ändern'));
    await typeInSheet(tester, '2');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect(app.vorrat.items.length, 1, reason: 'nothing saved before');

    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);

    expect(_sum(app, 'Skyr', (i) => i.currentAmount), 700);
    expect(_sum(app, 'Magerquark', (i) => i.currentAmount), 500);
    expect(_sum(app, 'Magerquark', (i) => i.quantity), 2);
    expect(_sum(app, 'Weizenmehl', (i) => i.currentAmount), 1000);
    expect(find.byKey(searchFieldKey), findsNothing, reason: 'search closed');
    expect(find.byKey(openPageButtonKey), findsOneWidget);
  });
}
