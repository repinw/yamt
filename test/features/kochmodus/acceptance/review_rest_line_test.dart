// P2, P8, F16: the rest of a line ("60 g kaufen" after "Nur 180 g" were free)
// belongs to its line. Answering the line anew takes the rest off the
// shopping list, and a tap on the rest's row works on the line.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../amount_keypad.dart';
import 'p13_pick_harness.dart';
import 'p43_harness.dart';
import 'vorbereiten_harness.dart';

// "240 g Reis" with 180 g of Basmatireis free, picked; "60 g kaufen" put the
// rest of 60 g on the shopping list.
CookRun _withRest() => kochmodusWithRest(
  vorbereitenRun([pickedLine('l', '240 g Reis', 'basmati', 180, own: 180)]),
  'l',
  '60 g Reis',
);

final String _rest = cookRestLineId('l');

void main() {
  Future<Vorbereiten> open(WidgetTester tester, CookRun run) =>
      Vorbereiten.open(
        tester,
        run: run,
        stock: [food('basmati', 'Basmatireis', 180)],
      );

  void expectNothingOnTheList(CookRun run) {
    expect(run.lineOf(_rest), isNull, reason: 'the rest is gone');
    expect(run.shoppingCount, 0, reason: 'nothing for the shopping list');
    expect(run.reservations, isEmpty);
  }

  testWidgets('P2: "Weglassen" on the row sheet of a line with a rest: '
      'nothing for the shopping list, "Alles bereit"', (tester) async {
    final w = await open(tester, _withRest());

    await w.tapRow('l');
    await w.tapInSheet('Weglassen');

    final run = await w.stored();
    expect(run.lineOf('l')!.settlement, const LineIgnored());
    expect(run.isNotWeighed('l'), isFalse);
    expectNothingOnTheList(run);
    expect(w.screen, contains('Alles bereit'));
  });

  testWidgets('P2, P43: "Nicht wiegen" on the row sheet of a line with a '
      'rest: my Basmatireis stays and takes the whole need, no rest, nothing '
      'on the shopping list, "Alles bereit"', (tester) async {
    final e = await Estimating.open(
      tester,
      run: _withRest(),
      stock: [food('basmati', 'Basmatireis', 180)],
    );

    await e.tapRowAction('l', 'Nicht wiegen');

    final run = await e.stored();
    final line = run.lineOf('l')!;
    expect(line.settlement, isA<LineAssigned>());
    expect(run.isNotWeighed('l'), isTrue);
    // P28 (2026-12-26, "abziehen"): my Basmatireis stays on the line.
    expect(takenItemIds(line), ['basmati']);
    expect((line.settlement as LineAssigned).takes.single.amount, 240);
    expect(run.lineOf(_rest), isNull, reason: 'the rest is gone');
    expect(run.shoppingCount, 0, reason: 'nothing for the shopping list');
    expect(run.reservations.keys, contains('basmati'));
    expect(e.flat(find.byType(MaterialApp)), contains('Alles bereit'));
  });

  testWidgets('P2: "Kaufen" on the row sheet: the 240 g go on the list, not '
      '240 g and 60 g', (tester) async {
    final w = await open(tester, _withRest());

    await w.tapRow('l');
    await w.tapInSheet('Kaufen');

    final run = await w.stored();
    expect(run.lineOf('l')!.settlement, const LineShopping());
    expect(run.lineOf(_rest), isNull);
    expect(run.shoppingCount, 1);
    expect(run.reservations, isEmpty);
  });

  group('P8: a tap on the row of a rest', () {
    testWidgets(
      'P8: it opens the sheet of its line "240 g Reis" (taken 180 g)',
      (tester) async {
        final w = await open(tester, _withRest());

        await w.tapRow(_rest);

        expect(w.sheet, findsOneWidget);
        // The sheet of the line (it shows the 180 g taken, "Im Rezept 240 g"),
        // not one of "60 g Reis".
        expect(w.flat(w.sheet), contains('Im Rezept 240 g'));
        expect(w.flat(w.sheet), isNot(contains('60 g Reis')));
      },
    );

    testWidgets('P8: "Auswahl zurücknehmen" there opens the line and removes '
        'the rest', (tester) async {
      final w = await open(tester, _withRest());
      await w.tapRow(_rest);

      await w.tapInSheet('Auswahl zurücknehmen');

      final run = await w.stored();
      expect(run.lineOf('l')!.settlement, const LineOpen());
      expectNothingOnTheList(run);
    });
  });

  group('P2, P15: the rest follows a changed line', () {
    Future<void> setAmount(Vorbereiten w, int amount) async {
      await w.tapRow('l');
      await w.tapInSheet('Menge ändern');
      await tapAmountDigits(w.tester, '$amount');
      await w.tap(find.byKey(KochmodusAmountSheet.applyKey));
      await w.tester.pumpAndSettle();
    }

    testWidgets('P15: "Menge ändern" to 180 g: no rest stays on the list', (
      tester,
    ) async {
      final w = await open(tester, _withRest());

      await setAmount(w, 180);

      final run = await w.stored();
      expect(run.lineOf(_rest), isNull);
      expect(run.shoppingCount, 0);
    });

    testWidgets('P15: "Menge ändern" to 300 g with 180 g free: the card asks '
        'about the missing 120 g, and after "kaufen" one rest of 120 g is '
        'on the list', (tester) async {
      final w = await open(tester, _withRest());

      await setAmount(w, 300);

      expect(w.flat(w.card), contains('120 g'));
      await w.tap(
        find.descendant(of: w.card, matching: find.textContaining('kaufen')),
      );
      final run = await w.stored();
      final rests = run.lines.where((line) => line.id == _rest);
      expect(rests.length, 1);
      expect(rests.single.text, '120 g Reis');
      expect(run.shoppingCount, 1);
    });

    group('P11', () {
      testWidgets('P11: "Austauschen" to another food with enough stock: '
          'no rest of the old food stays on the list', (tester) async {
        final w = await PickWindow.open(
          tester,
          run: _withRest(),
          stock: [
            food('basmati', 'Basmatireis', 180),
            food('lang', 'Langkornreis', 500),
          ],
        );

        await w.tapRowAction('l', 'Austauschen');
        await w.tap(w.pickRow('lang'));

        final run = await w.stored();
        expect(run.lineOf(_rest), isNull);
        expect(run.shoppingCount, 0);
      });
    });
  });
}
