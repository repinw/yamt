// P2, P9, P11, P15: "240 g Reis" with 180 g held and "60 g kaufen" on the
// list. A new pick or a new amount decides the line anew: its old rest leaves
// the list, and what is still missing is asked and listed once.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cooking_edit_row.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../amount_keypad.dart';
import '../pick_window_keys.dart';
import 'p13_pick_harness.dart';
import 'review_harness.dart';
import 'vorbereiten_harness.dart';

CookRun _withRest() => kochmodusWithRest(
  vorbereitenRun([pickedLine('l', '240 g Reis', 'basmati', 180, own: 180)]),
  'l',
  '60 g Reis',
);

final String _rest = cookRestLineId('l');

Future<Vorbereiten> _open(WidgetTester tester, {int quinoa = 240}) =>
    Vorbereiten.open(
      tester,
      run: _withRest(),
      stock: [
        food('basmati', 'Basmatireis', 180),
        food('quinoa', 'Quinoa', quinoa),
      ],
    );

Future<void> _swapTo(Vorbereiten w, String itemId) async {
  await w.tapRow('l');
  await w.tapInSheet('Austauschen');
  await w.tap(find.byKey(pickRowKey(itemId)));
}

Future<void> _setAmount(Vorbereiten w, {int? grams}) async {
  await w.tapRow('l');
  await w.tapInSheet('Menge ändern');
  if (grams == null) {
    await w.tap(find.byKey(KochmodusAmountSheet.recipeKey));
  } else {
    await tapAmountDigits(w.tester, '$grams');
  }
  await w.tap(find.byKey(KochmodusAmountSheet.applyKey));
  await w.tester.pumpAndSettle();
}

void main() {
  testWidgets('P11: "Austauschen" to Quinoa with 240 g free: 240 g taken, no '
      'rest, "Alles bereit"', (tester) async {
    final w = await _open(tester);

    await _swapTo(w, 'quinoa');

    final run = await w.stored();
    expect(run.reservations, {'quinoa': 240});
    expect(run.lineOf(_rest), isNull);
    expect(run.shoppingCount, 0);
    expect(w.screen, contains('Alles bereit'));
  });

  testWidgets('P15: "Austauschen" to Quinoa with 100 g free: "Nur 100 g '
      'nehmen" and "140 g kaufen"; the latter leaves only a rest of 140 g', (
    tester,
  ) async {
    final w = await _open(tester, quinoa: 100);

    await _swapTo(w, 'quinoa');

    // P15: the window closes; the card offers the three choices.
    expect(find.byKey(pickWindowKey), findsNothing);
    expect(w.flat(w.card), contains('Nur 100 g nehmen'));
    expect(w.flat(w.card), contains('140 g kaufen'));
    expect(w.flat(w.card), contains('Zweite Packung'));
    await w.tap(textRead('140 g kaufen'));
    final run = await w.stored();
    final rests = run.lines.where((line) => line.id == _rest);
    expect(rests.length, 1);
    expect(rests.single.text, contains('140 g'));
    expect(run.shoppingCount, 1);
  });

  testWidgets('P11: "Menge ändern" to 180 g: no rest, "Alles bereit"', (
    tester,
  ) async {
    final w = await _open(tester);

    await _setAmount(w, grams: 180);

    final run = await w.stored();
    expect(run.lineOf(_rest), isNull);
    expect(run.shoppingCount, 0);
    expect(w.screen, contains('Alles bereit'));
  });

  testWidgets('P15: "Menge ändern" to 300 g: 120 g missing; after "120 g '
      'kaufen" one rest of 120 g', (tester) async {
    final w = await _open(tester);

    await _setAmount(w, grams: 300);

    expect(w.flat(w.card), contains('120 g'));
    await w.tap(find.byKey(KochmodusCardAnswers.buyRestKey));
    final run = await w.stored();
    final rests = run.lines.where((line) => line.id == _rest);
    expect(rests.length, 1);
    expect(rests.single.text, contains('120 g'));
    expect(run.shoppingCount, 1);
  });

  testWidgets('P9: "Menge ändern" to "Rezept · 240 g": the card asks for the '
      'missing 60 g', (tester) async {
    final w = await _open(tester);

    await _setAmount(w);

    expect(w.flat(w.card), contains('60 g'));
    final run = await w.stored();
    expect(run.shoppingCount, lessThanOrEqualTo(1));
    expect(
      run.lines.where((line) => line.id == _rest).length,
      lessThanOrEqualTo(1),
    );
  });

  testWidgets('P9: the amount changed on "Für dieses Kochen ändern" to 180 g: '
      'no rest stays on the list', (tester) async {
    final w = await ReviewPage.open(
      tester,
      run: _withRest(),
      stock: [food('basmati', 'Basmatireis', 180)],
    );
    await w.openEdit();
    await w.tap(find.byKey(KochmodusCookingEditRow.amountKey('l')));
    await tapAmountDigits(w.tester, '180');
    await w.tester.pump();
    await w.tap(find.byKey(KochmodusAmountSheet.applyKey));
    await w.tap(find.text('Für dieses Kochen übernehmen'));

    final run = await w.stored();
    expect(run.lineOf(_rest), isNull);
    expect(run.shoppingCount, 0);
  });

  for (final (name, action, sheet) in [
    ('the picker', 'Austauschen', find.byKey(pickWindowKey)),
    ('the amount sheet', 'Menge ändern', find.byType(KochmodusAmountSheet)),
  ]) {
    testWidgets('P8: closing $name changes nothing: the rest stays', (
      tester,
    ) async {
      final w = await _open(tester);
      await w.tapRow('l');
      await w.tapInSheet(action);

      await w.closeSheet(sheet);

      final run = await w.stored();
      expect(run.lineOf(_rest), isNotNull);
      expect(run.shoppingCount, 1);
      expect(run.reservations, {'basmati': 180});
    });
  }

  group('P11: a product from the search', () {
    testWidgets('P11: "Austauschen", a product of the search for the line '
        '(1 kg pack for 240 g): the rest goes, "Alles bereit"', (tester) async {
      final w = await Vorbereiten.open(
        tester,
        run: _withRest(),
        stock: [food('basmati', 'Basmatireis', 180)],
        seams: const PickSeams(brandHits: [BrandHit('q1', 'Quinoa weiß')]),
      );

      await w.tapRow('l');
      await w.tapInSheet('Austauschen');
      await w.tester.enterText(find.byKey(pickFieldKey), 'Quinoa');
      await w.harness.idle(w.tester);
      await w.tap(pickBrand('q1'));

      final run = await w.stored();
      expect(run.lineOf(_rest), isNull);
      expect(run.shoppingCount, 0);
      expect(w.screen, contains('Alles bereit'));
    });
  });
}
