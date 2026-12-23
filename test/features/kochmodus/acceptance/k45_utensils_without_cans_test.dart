import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  group('K45: "Worin kochst du?" without "Danach in Dosen"', () {
    testWidgets('K45: it reads the question and the lead about the empty '
        'weight', (tester) async {
      await openFreshCooking(tester, harness);
      await tapPlace(tester, harness, 'Utensilien');

      expect(onUtensils, findsOneWidget);
      expect(
        find.text(
          'Wir ziehen das leere Gewicht später ab, damit deine Portionen '
          'stimmen.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('K45: the household\'s utensils are offered, with "Ohne '
        'Topf"', (tester) async {
      await openFreshCooking(tester, harness);
      await tapPlace(tester, harness, 'Utensilien');

      for (final name in [
        'Große Pfanne',
        'Großer Topf',
        'Großer Plastikbehälter',
        'Weiße Schüssel',
        'Ohne Topf',
      ]) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
    });

    testWidgets('K45: there is no choice of containers: no "Danach in Dosen", '
        'no "Dose" or "Dosen"', (tester) async {
      await openFreshCooking(tester, harness);
      await tapPlace(tester, harness, 'Utensilien');
      expect(onUtensils, findsOneWidget);

      expect(find.text('Danach in Dosen'), findsNothing);
      expect(find.textContaining('Dose'), findsNothing);
      expect(find.textContaining('Dosen'), findsNothing);
    });
  });
}
