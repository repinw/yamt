import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  const speakExamples =
      'Sag zum Beispiel „weiter“, „Timer 5 Minuten“ oder „200 g Reis“.';
  const typeExamples = 'Schreib zum Beispiel „200 g Reis“ oder „3 EL Öl“.';

  // The text of the examples under "Sprechen" today, on the cooking list.
  const listExamples = '„200 g Reis“ · „nein“ nimmt die letzte Zeile zurück';

  group('K44: examples show only after a tap on "Sprechen" or "Schreiben"', () {
    testWidgets('K44: at first a step shows no examples', (tester) async {
      await openExample(tester, harness, at: 3);

      expect(find.text(speakExamples), findsNothing);
      expect(find.text(typeExamples), findsNothing);
      expect(
        find.text('„weiter“ · „zurück“ · „Timer 5 Minuten“ · „200 g Reis“'),
        findsNothing,
        reason: 'the permanent line under the buttons is gone',
      );
    });

    testWidgets('K44: a tap on "Sprechen" says "Wir hören zu" and shows the '
        'examples above it', (tester) async {
      await openExample(tester, harness, at: 3);

      await tapText(tester, harness, 'Sprechen');

      expect(find.text('Wir hören zu'), findsOneWidget);
      expect(find.text(speakExamples), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(speakExamples)).dy,
        lessThan(tester.getTopLeft(find.text('Wir hören zu')).dy),
      );
    });

    testWidgets('K44: a second tap on "Sprechen" hides them and stops '
        'listening', (tester) async {
      await openExample(tester, harness, at: 3);
      await tapText(tester, harness, 'Sprechen');

      await tapText(tester, harness, 'Wir hören zu');

      expect(find.text(speakExamples), findsNothing);
      expect(find.text('Wir hören zu'), findsNothing);
      expect(find.text('Sprechen'), findsOneWidget);
    });

    testWidgets('K44: a tap on "Schreiben" opens the typing with its own '
        'examples', (tester) async {
      await openExample(tester, harness, at: 3);

      await tapText(tester, harness, 'Schreiben');

      expect(find.text(typeExamples), findsOneWidget);
      expect(find.text(speakExamples), findsNothing);
    });

    testWidgets('K44: no example takes something away', (tester) async {
      await openExample(tester, harness, at: 3);
      await tapText(tester, harness, 'Sprechen');

      expect(find.textContaining('- 100 g Mais'), findsNothing);
      expect(find.textContaining('nimmt die letzte'), findsNothing);
    });

    testWidgets('K44: on the cooking list the examples show only after the '
        "tap, with today's text", (tester) async {
      await openExample(tester, harness, withGuide: false);
      await tapPlace(tester, harness, 'Kochen');
      expect(find.text(listExamples), findsNothing);

      await tapText(tester, harness, 'Sprechen');

      expect(find.text(listExamples), findsOneWidget);
    });
  });
}
