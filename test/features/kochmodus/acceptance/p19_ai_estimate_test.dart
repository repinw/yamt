import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import 'p13_pick_harness.dart';

// P19: "Mit KI schätzen" from "Hab ich" does what "Egal, irgendeins" did.
// Needs the window of #940.

Future<PickWindow> _open(
  WidgetTester tester,
  String answer,
  String line,
  PickSeams seams,
) async {
  final w = await PickWindow.open(tester, run: oneLine(line), seams: seams);
  await w.tapCard(answer);
  return w;
}

Finder _ai(PickWindow w) =>
    find.descendant(of: w.sheet, matching: find.text('Mit KI schätzen'));

void main() {
  group('P19', () {
    testWidgets('P19: "Hab ich", tap "Mit KI schätzen": the line gets exactly '
        'what it needs at once, no further page, the sheet closes', (
      tester,
    ) async {
      final w = await _open(
        tester,
        'Hab ich',
        '240 g Reis',
        const PickSeams(plainFoods: [PlainFood('reis-roh', 'Reis, roh')]),
      );

      await w.tap(_ai(w));

      expect(w.sheet, findsNothing);
      expect(find.byKey(pickAiPageKey), findsNothing);
      expect((await w.stored()).reservations.values.single, 240);
    });

    testWidgets('P19: while it works "Wir suchen typische Werte …" stands '
        'above the two buttons', (tester) async {
      final queries = PickQueries()..estimateGate = Completer<void>();
      final w = await _open(
        tester,
        'Hab ich',
        '240 g Reis',
        PickSeams(queries: queries),
      );

      await tester.tap(_ai(w));
      await tester.pump(const Duration(milliseconds: 100));

      final working = find.descendant(
        of: w.sheet,
        matching: find.text('Wir suchen typische Werte …'),
      );
      expect(working, findsOneWidget);
      expect(
        tester.getTopLeft(working).dy,
        lessThan(tester.getTopLeft(_ai(w)).dy),
      );
      queries.estimateGate!.complete();
      await w.harness.idle(tester);
    });

    testWidgets('P19: it fails: "Die Schätzung hat nicht geklappt. Bitte '
        'versuche es erneut." in the sheet, the sheet stays, the line is '
        'unchanged', (tester) async {
      final w = await _open(
        tester,
        'Hab ich',
        '240 g Reis',
        const PickSeams(estimateFails: true),
      );

      await w.tap(_ai(w));

      expect(
        w.sheetText,
        contains('Die Schätzung hat nicht geklappt. Bitte versuche es erneut.'),
      );
      expect((await w.line('l')).settlement, isA<LineOpen>());
      expect((await w.stored()).reservations, isEmpty);
    });

    testWidgets('P19: a word typed in the field plays no part from "Hab ich"', (
      tester,
    ) async {
      final queries = PickQueries();
      final w = await _open(
        tester,
        'Hab ich',
        '240 g Reis',
        PickSeams(queries: queries),
      );
      await w.type('Basmati');

      await w.tap(_ai(w));

      expect(
        queries.estimates.any((name) => name.contains('Basmati')),
        isFalse,
      );
    });

    testWidgets('P19: from "Austauschen" with "Chinakohl" typed: at once, the '
        'line reads "800 g Chinakohl", "statt Spitzkohl", no further page', (
      tester,
    ) async {
      final queries = PickQueries();
      final w = await _open(
        tester,
        'Austauschen',
        '800 g Spitzkohl',
        PickSeams(queries: queries),
      );
      await w.type('Chinakohl');

      await w.tap(_ai(w));

      expect(queries.estimates.single, contains('Chinakohl'));
      expect(find.byKey(pickAiPageKey), findsNothing);
      expect(w.flat(w.row('l')), contains('800 g Chinakohl'));
      expect(w.textsOf(w.row('l')), contains('statt Spitzkohl'));
    });

    testWidgets('P19: from "Austauschen" with nothing typed the page "Mit KI '
        'schätzen" opens; leaving it leaves the sheet and the line as '
        'before', (tester) async {
      final w = await _open(
        tester,
        'Austauschen',
        '800 g Spitzkohl',
        const PickSeams(),
      );

      await w.tap(_ai(w));
      expect(find.byKey(pickAiPageKey), findsOneWidget);

      w.harness.router.pop();
      await w.harness.idle(tester);

      expect(w.sheet, findsOneWidget);
      expect((await w.line('l')).settlement, isA<LineOpen>());
    });
  });
}
