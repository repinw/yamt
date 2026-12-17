// D1: "Verwerfen" asks before a cooking is discarded.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'rueckfrage_harness.dart';

void main() {
  for (final place in Place.values) {
    group('D1 from ${place.name}', () {
      testWidgets('D1: "Verwerfen" asks, nothing is discarded yet', (
        tester,
      ) async {
        final harness = await openCooking(tester, place);

        await tapDiscard(tester, harness);

        expectDiscardQuestion(tester);
        expect(await isStored(tester, harness), isTrue);
        expect(find.byKey(KochmodusActionFlow.discardedKey), findsNothing);
      });

      testWidgets('D1: tapping the row discards, closes the page, shows '
          '"Kochen verworfen" with "Rückgängig"', (tester) async {
        final harness = await openCooking(tester, place);
        await tapDiscard(tester, harness);
        expectDiscardQuestion(tester);

        await tester.tap(find.byKey(AppChoiceSheet.choiceKey(0)));
        await harness.idle(tester);
        await tester.pumpAndSettle();

        expect(find.byKey(homeKey), findsOneWidget);
        expect(find.byKey(KochmodusActionFlow.discardedKey), findsOneWidget);
        expect(find.text('Kochen verworfen'), findsOneWidget);
        expect(await isStored(tester, harness), isFalse);

        await tester.tap(find.text('Rückgängig'));
        await harness.idle(tester);
        expect(await isStored(tester, harness), isTrue);
      });

      for (final way in Way.values) {
        testWidgets('D1: ${way.name} on the question keeps the cooking', (
          tester,
        ) async {
          final harness = await openCooking(tester, place);
          await tapDiscard(tester, harness);
          expectDiscardQuestion(tester);

          await leaveBy(tester, harness, way);

          expect(find.text('Kochen verwerfen?'), findsNothing);
          expect(pageOf(place), findsOneWidget);
          expect(find.byKey(homeKey), findsNothing);
          expect(await isStored(tester, harness), isTrue);
          expect(find.byKey(KochmodusActionFlow.discardedKey), findsNothing);
        });
      }
    });
  }
}
