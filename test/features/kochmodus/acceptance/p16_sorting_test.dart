import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'p13_pick_harness.dart';

// P16: "Alles im Vorrat" can be sorted: "Neu dazu" first, then "A–Z". Needs
// the window of #940. Rows of the table that need other ways into the Vorrat
// than the entry date (a receipt scanned today, a kept rest) are not here.

final _monday = DateTime.utc(2026, 12, 14);
final _tuesday = DateTime.utc(2026, 12, 15);
final _today = DateTime.utc(2026, 12, 23);

Future<PickWindow> _open(WidgetTester tester, List<InventoryItem> stock) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine('240 g Reis (roh)'),
    stock: stock,
  );
  await w.tapCard('Hab ich');
  return w;
}

/// The ids of [ids] ordered from the top of the sheet to the bottom.
List<String> _order(PickWindow w, List<String> ids) {
  final tops = {
    for (final id in ids) id: w.tester.getTopLeft(w.pickRow(id)).dy,
  };
  return ids.toList()..sort((a, b) => tops[a]!.compareTo(tops[b]!));
}

Future<void> _choose(PickWindow w, String choice) async {
  await w.tap(find.byKey(pickSortKey));
  await w.tap(find.text(choice));
}

void main() {
  group('P16', () {
    testWidgets('P16: the first time "Neu dazu": Möhren on Monday, then '
        'Chinakohl on Tuesday: Chinakohl, Möhren', (tester) async {
      final w = await _open(tester, [
        macroFood('moehren', 'Möhren', 800, entry: _monday),
        macroFood('china', 'Chinakohl', 850, entry: _tuesday),
      ]);

      expect(
        find.descendant(
          of: find.byKey(pickSortKey),
          matching: find.text('Neu dazu'),
        ),
        findsOneWidget,
      );
      expect(_order(w, ['moehren', 'china']), ['china', 'moehren']);
    });

    testWidgets('P16: foods that came at the same moment stand A–Z', (
      tester,
    ) async {
      final w = await _open(tester, [
        macroFood('zwiebel', 'Zwiebel', 500, entry: _today),
        macroFood('moehren', 'Möhren', 800, entry: _today),
        macroFood('apfel', 'Apfel', 300, entry: _today),
      ]);

      expect(_order(w, ['zwiebel', 'moehren', 'apfel']), [
        'apfel',
        'moehren',
        'zwiebel',
      ]);
    });

    testWidgets('P16: a second pack of Möhren added today stands as added '
        'today, above Chinakohl of Tuesday', (tester) async {
      final w = await _open(tester, [
        macroFood('moehren', 'Möhren', 800, entry: _monday),
        macroFood('china', 'Chinakohl', 850, entry: _tuesday),
        macroFood('moehren2', 'Möhren', 400, entry: _today),
      ]);

      expect(_order(w, ['moehren', 'china', 'moehren2']), [
        'moehren2',
        'china',
        'moehren',
      ]);
    });

    testWidgets('P16: "A–Z" sorts by the name the row shows', (tester) async {
      final w = await _open(tester, [
        macroFood('moehren', 'Möhren', 800, entry: _tuesday),
        macroFood('china', 'Chinakohl', 850, entry: _monday),
        macroFood('apfel', 'Apfel', 300, entry: _today),
      ]);

      await _choose(w, 'A–Z');

      expect(_order(w, ['moehren', 'china', 'apfel']), [
        'apfel',
        'china',
        'moehren',
      ]);
    });

    testWidgets('P16: my choice stays for the next opening', (tester) async {
      final w = await _open(tester, [
        macroFood('moehren', 'Möhren', 800, entry: _tuesday),
        macroFood('china', 'Chinakohl', 850, entry: _monday),
      ]);
      await _choose(w, 'A–Z');
      Navigator.of(tester.element(w.sheet)).pop();
      await w.harness.idle(tester);
      await tester.pumpAndSettle();

      await w.tapCard('Hab ich');

      expect(_order(w, ['moehren', 'china']), ['china', 'moehren']);
    });

    testWidgets('P16: the sorting does not touch "Passt vielleicht"', (
      tester,
    ) async {
      final w = await _open(tester, [
        macroFood('lang', 'Langkornreis', 800, entry: _monday),
        macroFood('basmati', 'Basmatireis', 800, entry: _tuesday),
        macroFood('moehren', 'Möhren', 800, entry: _today),
      ]);
      final before = _order(w, ['lang', 'basmati']);

      await _choose(w, 'A–Z');

      expect(_order(w, ['lang', 'basmati']), before);
    });

    testWidgets('P16: no sorting by the date of expiry', (tester) async {
      final w = await _open(tester, [macroFood('moehren', 'Möhren', 800)]);

      await w.tap(find.byKey(pickSortKey));

      expect(w.screen, contains('A–Z'));
      expect(w.screen, isNot(contains('Läuft bald ab')));
    });
  });
}
