import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

List<OffProductSearchResult> _foods() => [
  hit(
    'Apfel',
    brand: 'Vergro',
    serving: 90,
    nutrition: label(kcal: 58, fat: 10, carbs: 20, protein: 30),
  ),
  hit(
    'Reis',
    brand: 'Uncle',
    serving: 160,
    nutrition: label(kcal: 117, fat: 10, carbs: 20, protein: 30),
  ),
];

/// Essen, with "Vergro" 90 g and "Uncle" 160 g collected, the list open.
Future<void> _listWithTwo(WidgetTester tester) async {
  await openCollecting(tester, essen, hits: _foods());
  await typeSearch(tester, 'Apfel');
  await collect(tester, 'Vergro');
  await typeSearch(tester, 'Reis');
  await collect(tester, 'Uncle');
  await openList(tester, 2);
}

Future<void> _setAmount(WidgetTester tester, String food, String grams) async {
  await tester.tap(find.bySemanticsLabel('Menge $food ändern'));
  await settle(tester);
  await typeInSheet(tester, grams);
  await tester.tap(find.text('Übernehmen'));
  await settle(tester);
}

void main() {
  searchTest('K25: a tap on the name in the bar opens the list too', (
    tester,
  ) async {
    await openCollecting(tester, essen, hits: _foods());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await tester.tap(find.text(barText('Vergro', '90 g')));
    await settle(tester);
    expect(find.bySemanticsLabel('Zurück zur Suche'), findsWidgets);
  });

  searchTest('K26: the list shows day and meal, one row per food in the '
      'order collected, the sums and the button', (tester) async {
    await _listWithTwo(tester);
    expect(find.bySemanticsLabel('Zurück zur Suche'), findsWidgets);
    expect(find.text('Heute · Frühstück'), findsOneWidget);
    expect(find.text('Vergro'), findsOneWidget, reason: 'brand below');
    expect(find.text('Uncle'), findsOneWidget, reason: 'brand below');

    final apple = find.text('Apfel');
    final rice = find.text('Reis');
    expect(apple, findsOneWidget);
    expect(centerY(tester, apple), lessThan(centerY(tester, rice)));
    expect(find.text('90 g'), findsOneWidget);
    expect(find.text('52 kcal'), findsOneWidget);
    expect(find.text('160 g'), findsOneWidget);
    expect(find.text('187 kcal'), findsOneWidget);
    expect(find.textContaining('F 9'), findsWidgets);
    expect(find.textContaining('KH 18'), findsWidgets);
    expect(find.textContaining('E 27'), findsWidgets);
    expect(find.text('Noch etwas'), findsOneWidget);
    // Changed by #940 round 2 (S71): the row "Zusammen" is gone; the sum
    // stands in the table "Nährwerte" (s71_diary_list_table_test.dart).
    expect(find.text('Zusammen'), findsNothing);
    expect(find.text('Ins Tagebuch 239 kcal'), findsOneWidget);
  });

  searchTest('K26: a new amount changes row, sum and button', (tester) async {
    await _listWithTwo(tester);
    await _setAmount(tester, 'Apfel', '180');
    expect(find.text('180 g'), findsOneWidget);
    expect(find.text('104 kcal'), findsOneWidget);
    expect(find.text('Ins Tagebuch 292 kcal'), findsOneWidget);
  });

  searchTest('K24: a changed amount shows in the bar after the list', (
    tester,
  ) async {
    await _listWithTwo(tester);
    await _setAmount(tester, 'Reis', '200');
    await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
    await settle(tester);
    expect(find.text(barText('Uncle', '200 g')), findsOneWidget);
    expect(find.text('zusammen 286 kcal'), findsOneWidget);
  });

  searchTest('K26: an own pack cannot be raised above what is left', (
    tester,
  ) async {
    await openCollecting(
      tester,
      essen,
      vorrat: [vorratFood('Skyr', left: 100, initial: 500, serving: 150)],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');
    await openList(tester, 1);
    await _setAmount(tester, 'Skyr', '150');
    expect(find.text('150 g'), findsOneWidget);
    expect(find.text('Nur noch 100 g da'), findsOneWidget);
    expect(buttonEnabled(tester, find.textContaining('Ins Tagebuch')), isFalse);

    await _setAmount(tester, 'Skyr', '100');
    expect(find.text('Nur noch 100 g da'), findsNothing);
    expect(buttonEnabled(tester, find.textContaining('Ins Tagebuch')), isTrue);
  });

  for (final back in ['arrow', "phone's back"]) {
    searchTest('K26: the $back goes back to the search with the collection', (
      tester,
    ) async {
      await _listWithTwo(tester);
      if (back == 'arrow') {
        await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
        await settle(tester);
      } else {
        await phoneBack(tester);
      }
      expect(find.text('Gesammeltes verwerfen?'), findsNothing);
      expect(find.byKey(searchFieldKey), findsOneWidget);
      expect(barOf(2), findsWidgets);
    });
  }

  searchTest('K26: "Noch etwas" goes back to the search', (tester) async {
    await _listWithTwo(tester);
    await tester.tap(find.text('Noch etwas'));
    await settle(tester);
    expect(find.byKey(searchFieldKey), findsOneWidget);
    expect(barOf(2), findsWidgets);
  });

  searchTest('K27: removing a food takes it out; its plus is back', (
    tester,
  ) async {
    await _listWithTwo(tester);
    await tester.tap(find.bySemanticsLabel('Apfel entfernen'));
    await settle(tester);
    expect(find.text('Apfel'), findsNothing);
    expect(find.text('Ins Tagebuch 187 kcal'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Zurück zur Suche').first);
    await settle(tester);
    expect(barOf(1), findsWidgets);
    await typeSearch(tester, 'Apfel');
    expect(plusOf('Vergro'), findsOneWidget);
  });

  searchTest('K27: removing the last food closes the list, no bar, the hint '
      'of the way in', (tester) async {
    await openCollecting(tester, essen, hits: _foods());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await openList(tester, 1);
    await tester.tap(find.bySemanticsLabel('Apfel entfernen'));
    await settle(tester);
    expect(find.bySemanticsLabel('Zurück zur Suche'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Liste öffnen')), findsNothing);
    expect(find.text('Essen suchen'), findsOneWidget);
  });
}
