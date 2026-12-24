import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  group('K38: a cooking opened again opens where it was', () {
    testWidgets('K38: left on Bereitlegen before any step was open: stored '
        'at the pots, which an older app opens on its tab "Töpfe"', (
      tester,
    ) async {
      await openExample(tester, harness, step: CookRunStep.pots);

      await tapPlace(tester, harness, 'Bereitlegen');

      expect((await stored(tester, harness)).step, CookRunStep.pots);
    });

    testWidgets('K38: left on Utensilien before any step was open: stored '
        'at the pots, which an older app opens on its tab "Töpfe"', (
      tester,
    ) async {
      await openExample(tester, harness, step: CookRunStep.pots);

      await tapPlace(tester, harness, 'Utensilien');

      expect((await stored(tester, harness)).step, CookRunStep.pots);
    });

    testWidgets('K38: a cooking stored at the pots with a pot opens on '
        'Bereitlegen', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await openExample(tester, harness, step: CookRunStep.pots);

        expect(onMise, findsOneWidget);
        expect(isMarked(tester, 'Bereitlegen'), isTrue);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('K38: left on step 4, it opens on step 4', (tester) async {
      await openExample(tester, harness, at: 3);

      expect(onStep(4), findsOneWidget);
    });

    testWidgets('K38: left on Portionen, it opens on Portionen', (
      tester,
    ) async {
      await openExample(tester, harness, step: CookRunStep.portion);

      expect(onPortions, findsOneWidget);
    });
  });
}
