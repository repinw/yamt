// K26 (U15, S71): the list in the diary shows the app's table "Nährwerte"
// (EatMealTable) with the sum of all foods at the amounts of the list, no row
// "Zusammen" any more, and the button keeps its kcal. The Vorrat list has no
// table.
import 'package:flutter/widgets.dart' show Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_meal_table.dart';

import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'round2_harness.dart';
import 'search_hub_scenario.dart';

/// Apfel 100 g: 60 kcal, F 10, KH 20, E 30. Reis 150 g: 120 kcal per 100 g,
/// F 4, KH 30, E 2.
List<OffProductSearchResult> _foods() => [
  hit(
    'Apfel',
    brand: 'Vergro',
    serving: 100,
    nutrition: label(kcal: 60, fat: 10, carbs: 20, protein: 30),
  ),
  hit(
    'Reis',
    brand: 'Uncle',
    serving: 150,
    nutrition: label(kcal: 120, fat: 4, carbs: 30, protein: 2),
  ),
];

final Finder _table = find.byKey(EatMealTable.tableKey);

/// All texts of the table, one string.
String _tableText(WidgetTester tester) {
  expect(_table, findsOneWidget, reason: 'the table "Nährwerte" shows');
  final texts = find.descendant(of: _table, matching: find.byType(Text));
  return [
    for (var i = 0; i < texts.evaluate().length; i++)
      tester.widget<Text>(texts.at(i)).data ??
          tester.widget<Text>(texts.at(i)).textSpan?.toPlainText() ??
          '',
  ].join(' | ').replaceAll('\u00a0', ' ');
}

Future<void> _list(WidgetTester tester) async {
  await openCollecting(tester, essen, hits: _foods());
  await typeSearch(tester, 'Apfel');
  await collect(tester, 'Vergro');
  await typeSearch(tester, 'Reis');
  await collect(tester, 'Uncle');
  await openList(tester, 2);
}

void main() {
  searchTest('K26 (U15): Apfel 100 g and Reis 150 g: the table says "gesamt '
      '250 g" and the sums, under "Noch etwas"', (tester) async {
    await _list(tester);

    final text = _tableText(tester);
    expect(text, contains('gesamt 250 g'));
    // Together: 240 kcal, F 16, KH 65, E 33.
    for (final sum in ['240', '16', '65', '33']) {
      expect(text, contains(sum), reason: 'the sum $sum shows');
    }
    expect(
      centerY(tester, _table),
      greaterThan(centerY(tester, find.text('Noch etwas'))),
      reason: 'the table stands below "Noch etwas"',
    );
  });

  searchTest('K26 (S71): "Zusammen" is gone, the button keeps its kcal', (
    tester,
  ) async {
    await _list(tester);

    expect(find.text('Zusammen'), findsNothing);
    expect(find.text('Ins Tagebuch 240 kcal'), findsOneWidget);
  });

  searchTest('K26 (U15): a new amount changes the table ("gesamt 350 g")', (
    tester,
  ) async {
    await _list(tester);
    await tester.tap(find.bySemanticsLabel('Menge Apfel ändern'));
    await settle(tester);
    await typeInSheet(tester, '200');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);

    final text = _tableText(tester);
    expect(text, contains('gesamt 350 g'));
    // Together: 300 kcal, F 26, KH 85, E 63.
    for (final sum in ['300', '26', '85', '63']) {
      expect(text, contains(sum), reason: 'the sum $sum shows');
    }
    expect(find.text('Ins Tagebuch 300 kcal'), findsOneWidget);
  });

  searchTest('K26 (U15): removing a food changes the table ("gesamt 100 g")', (
    tester,
  ) async {
    await _list(tester);
    await tester.tap(find.bySemanticsLabel('Reis entfernen'));
    await settle(tester);

    final text = _tableText(tester);
    expect(text, contains('gesamt 100 g'));
    expect(text, isNot(contains('gesamt 250 g')));
    expect(find.text('Ins Tagebuch 60 kcal'), findsOneWidget);
  });

  searchTest('K26 (S71): the Vorrat list has no table "Nährwerte"', (
    tester,
  ) async {
    await openCollecting(
      tester,
      ways['Vorrat']!,
      vorrat: [
        vorratFood('Skyr', manual: true, serving: 100),
        vorratFood('Quark', manual: true, serving: 150),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collectFood(tester, 'Vorrat', 'Skyr');
    await typeSearch(tester, 'Quark');
    await collectFood(tester, 'Vorrat', 'Quark');
    await openList(tester, 2);

    expect(find.text('Noch etwas'), findsOneWidget, reason: 'the list is open');
    expect(_table, findsNothing);
  });
}
