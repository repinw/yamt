import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';

import 'kochmodus_sheet_pump.dart';

void main() {
  Future<List<KochmodusTakeAnswer?>> open(
    WidgetTester tester, {
    required double textScale,
    bool fromRecipe = true,
    String? keep = '400 g',
  }) async {
    final results = <KochmodusTakeAnswer?>[];
    await pumpSheet<KochmodusTakeAnswer>(
      tester,
      (context) => KochmodusTakeSheet.show(
        context,
        line: '400 g Hähnchenbrust',
        food: 'Hähnchenbrustfilet · 500 g da',
        keep: keep,
        fromRecipe: fromRecipe,
        all: '500 g',
      ),
      results,
      width: 360,
      height: 640,
      textScale: textScale,
    );
    return results;
  }

  for (final scale in [1.0, 1.3, 2.0]) {
    group('at 360x640 and text scale $scale', () {
      testWidgets('does not overflow', (tester) async {
        await open(tester, textScale: scale);

        expect(tester.takeException(), isNull);
      });

      for (final answer in [
        KochmodusTakeAnswer.recipe,
        KochmodusTakeAnswer.all,
        KochmodusTakeAnswer.other,
      ]) {
        testWidgets('reaches the answer ${answer.name}', (tester) async {
          final results = await open(tester, textScale: scale);
          final key = find.byKey(KochmodusTakeSheet.answerKey(answer));

          await tester.ensureVisible(key);
          await tester.pumpAndSettle();
          await tester.tap(key);
          await tester.pumpAndSettle();

          expect(results, [answer]);
          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  group('weight mode (no recipe amount)', () {
    for (final scale in [1.0, 1.3, 2.0]) {
      group('at text scale $scale', () {
        testWidgets('has no recipe answer and shows the three others', (
          tester,
        ) async {
          await open(tester, textScale: scale, keep: null, fromRecipe: false);

          expect(
            find.byKey(
              KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe),
            ),
            findsNothing,
          );
          for (final answer in [
            KochmodusTakeAnswer.all,
            KochmodusTakeAnswer.other,
            KochmodusTakeAnswer.later,
          ]) {
            expect(
              find.byKey(KochmodusTakeSheet.answerKey(answer)),
              findsOneWidget,
            );
          }
          expect(find.textContaining('wie im Rezept'), findsNothing);
          expect(tester.takeException(), isNull);
        });

        for (final answer in [
          KochmodusTakeAnswer.all,
          KochmodusTakeAnswer.other,
          KochmodusTakeAnswer.later,
        ]) {
          testWidgets('reaches the answer ${answer.name}', (tester) async {
            final results = await open(
              tester,
              textScale: scale,
              keep: null,
              fromRecipe: false,
            );
            final key = find.byKey(KochmodusTakeSheet.answerKey(answer));

            await tester.ensureVisible(key);
            await tester.pumpAndSettle();
            await tester.tap(key);
            await tester.pumpAndSettle();

            expect(results, [answer]);
            expect(tester.takeException(), isNull);
          });
        }
      });
    }
  });
}
