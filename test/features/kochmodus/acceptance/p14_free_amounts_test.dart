import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../kochmodus_fixtures.dart';
import 'p13_pick_harness.dart';
import 'vorbereiten_harness.dart';

// P14, the table "free amount at the right of a Vorrat row", and the rows of
// "Alles im Vorrat" by how the food got into the Vorrat. Needs #940.

const _line = '240 g Reis (roh)';

Future<PickWindow> _open(
  WidgetTester tester,
  List<InventoryItem> stock, {
  List<CookRun> others = const [],
  CookRun? run,
}) async {
  final w = await PickWindow.open(
    tester,
    run: run ?? oneLine(_line),
    stock: stock,
    others: others,
  );
  await w.tapCard(run == null ? 'Hab ich' : 'Austauschen');
  return w;
}

String _right(PickWindow w, String id) => w.flat(w.pickRow(id));

void main() {
  setUpAll(loadRealFonts);
  group('P14 free amounts', () {
    for (final (title, step, by, expected) in [
      ('running', CookRunStep.cook, 'uid-1', '560 g da'),
      ('paused', CookRunStep.paused, 'uid-1', '560 g da'),
      (
        'of another member on another phone',
        CookRunStep.cook,
        'uid-2',
        '560 g da',
      ),
    ]) {
      testWidgets('P14: Langkornreis 800 g, "Risotto" $title holds 240 g: '
          '"$expected"', (tester) async {
        final w = await _open(
          tester,
          [macroFood('lang', 'Langkornreis', 800)],
          others: [
            risotto({'lang': 240}, step: step, startedBy: by),
          ],
        );

        expect(_right(w, 'lang'), contains(expected));
      });
    }

    testWidgets('P14: Basmatireis 180 g, nothing held, the line needs 240 g: '
        '"nur 180 g da"', (tester) async {
      final w = await _open(tester, [macroFood('basmati', 'Basmatireis', 180)]);

      expect(_right(w, 'basmati'), contains('nur 180 g da'));
    });

    testWidgets('P14: another line of this cooking holds 100 g: "700 g da"', (
      tester,
    ) async {
      final run = runOf([
        textLine('l', _line),
        pickedLine('m', '100 g Reis', 'lang', 100),
      ]);
      final w = await _open(tester, [
        macroFood('lang', 'Langkornreis', 800),
      ], run: run);

      // The window of "l" is open: the card asks for the open line first.
      expect(_right(w, 'lang'), contains('700 g da'));
    });

    testWidgets('P14: this line itself holds 240 g (opened by "Austauschen" '
        'on it): "800 g da"', (tester) async {
      final run = runOf([pickedLine('l', _line, 'lang', 240)]);
      final w = await PickWindow.open(
        tester,
        run: run,
        stock: [macroFood('lang', 'Langkornreis', 800)],
      );
      await w.tapRowAction('l', 'Austauschen');

      expect(_right(w, 'lang'), contains('800 g da'));
    });

    testWidgets('P14: Reis 300 g, "Risotto" holds 300 g: "für Risotto '
        'verplant"', (tester) async {
      final w = await _open(
        tester,
        [macroFood('reis', 'Reis', 300)],
        others: [
          risotto({'reis': 300}),
        ],
      );

      expect(_right(w, 'reis'), contains('für Risotto verplant'));
    });

    testWidgets('P14: a meal cooked in the Kochmodus is no pack: "Gulasch" '
        'is not listed', (tester) async {
      final w = await PickWindow.open(
        tester,
        run: oneLine(_line),
        stock: [macroFood('lang', 'Langkornreis', 800)],
        cookedMeals: const ['Gulasch'],
      );
      await w.tapCard('Hab ich');

      expect(w.screen, isNot(contains('Gulasch')));
      expect(w.pickRow('lang'), findsOneWidget);
    });
  });
}
