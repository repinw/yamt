import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import 'p13_pick_harness.dart';

// P21 (pulling down, errors in the sheet) and P25 (offline). Needs the
// window of #940. Pulling by hand and the real keyboard are phone only.

Future<PickWindow> _open(
  WidgetTester tester, {
  PickSeams seams = const PickSeams(),
  int foods = 3,
}) async {
  final w = await PickWindow.open(
    tester,
    run: oneLine('240 g Reis (roh)'),
    stock: [
      macroFood('lang', 'Langkornreis', 800),
      for (var i = 0; i < foods; i++) macroFood('f$i', 'Food $i', 100 + i),
    ],
    seams: seams,
  );
  await w.tapCard('Hab ich');
  return w;
}

void main() {
  group('P21', () {
    testWidgets('P21: pull down with the list at its top: the sheet closes, '
        'the line and the card are unchanged', (tester) async {
      final w = await _open(tester);

      await tester.drag(find.byKey(pickGripKey), const Offset(0, 800));
      await tester.pumpAndSettle();

      expect(w.sheet, findsNothing);
      expect(w.card, findsOneWidget);
      expect((await w.line('l')).settlement, isA<LineOpen>());
    });

    testWidgets('P21: pull down with the list scrolled: the list scrolls up, '
        'the sheet stays', (tester) async {
      final w = await _open(tester, foods: 40);
      await tester.drag(find.byKey(pickListKey), const Offset(0, -900));
      await tester.pumpAndSettle();

      await tester.drag(find.byKey(pickListKey), const Offset(0, 300));
      await tester.pumpAndSettle();

      expect(w.sheet, findsOneWidget);
    });

    testWidgets('P21: the back button closes the sheet, nothing changes', (
      tester,
    ) async {
      final w = await _open(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(w.sheet, findsNothing);
      expect((await w.stored()).reservations, isEmpty);
    });

    testWidgets('P21: a food that cannot be put into the Vorrat: the text '
        'stands in the sheet, not in a snackbar', (tester) async {
      final w = await _open(
        tester,
        seams: const PickSeams(
          plainFoods: [PlainFood('reis-roh', 'Reis, roh')],
        ),
      );
      w.harness.cook.inventory.saves = false;

      await w.tap(pickPlain('reis-roh'));

      expect(
        w.sheetText,
        contains('Wir konnten das Lebensmittel nicht in den Vorrat legen.'),
      );
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('P21: the search fails while I type: "Produktsuche '
        'fehlgeschlagen." in the sheet', (tester) async {
      final w = await _open(tester, seams: const PickSeams(searchFails: true));

      await w.type('chinak');

      expect(w.sheetText, contains('Produktsuche fehlgeschlagen.'));
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('P25', () {
    testWidgets('P25: offline: "Passt vielleicht" and "Alles im Vorrat" as '
        'online, no card with the plain food', (tester) async {
      final w = await _open(
        tester,
        seams: const PickSeams(
          offline: true,
          plainFoods: [PlainFood('reis-roh', 'Reis, roh')],
        ),
      );

      expect(find.text('Passt vielleicht'), findsOneWidget);
      expect(find.text('Alles im Vorrat'), findsOneWidget);
      expect(w.pickRow('lang'), findsOneWidget);
      expect(w.screen, isNot(contains('typische Werte')));
    });

    testWidgets('P25: offline, a typed word: my Vorrat foods that fit and the '
        'offline text', (tester) async {
      final w = await _open(tester, seams: const PickSeams(offline: true));

      await w.type('Langkorn');

      expect(w.pickRow('lang'), findsOneWidget);
      expect(
        w.sheetText,
        contains(
          'Ohne Verbindung keine Suche. Sobald du online bist, wird erneut '
          'gesucht.',
        ),
      );
    });

    testWidgets('P25: offline, "Mit KI schätzen": "Die Schätzung hat nicht '
        'geklappt. Bitte versuche es erneut." in the sheet', (tester) async {
      final w = await _open(tester, seams: const PickSeams(offline: true));

      await w.tap(
        find.descendant(of: w.sheet, matching: find.text('Mit KI schätzen')),
      );

      expect(
        w.sheetText,
        contains('Die Schätzung hat nicht geklappt. Bitte versuche es erneut.'),
      );
    });
  });
}
