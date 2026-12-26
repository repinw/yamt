import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'p13_pick_harness.dart';
import 'vorbereiten_harness.dart';

// P13: "Welches nimmst du?" is a sheet in the look of the new search. Needs
// the search of #940.

final _stock = <InventoryItem>[
  macroFood('lang', 'Langkornreis', 800),
  macroFood('basmati', 'Basmatireis', 180, kcal: 351, fat: 0.7, protein: 8.6),
];

Future<PickWindow> _open(WidgetTester tester) =>
    PickWindow.open(tester, run: oneLine('240 g Reis (roh)'), stock: _stock);

void main() {
  setUpAll(loadRealFonts);
  group('P13', () {
    testWidgets('P13: "Hab ich" opens a sheet almost as high as the screen '
        'with a grip and "Für 240 g Reis (roh)"', (tester) async {
      final w = await _open(tester);

      await w.tapCard('Hab ich');

      expect(w.sheet, findsOneWidget);
      expect(find.byKey(pickGripKey), findsOneWidget);
      expect(w.sheetText, contains('Für 240 g Reis (roh)'));
      final screen =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(tester.getSize(w.sheet).height, greaterThan(screen * 0.8));
    });

    testWidgets('P13: the field has the hint "Suchen" and "Scannen" stands '
        'beside it', (tester) async {
      final w = await _open(tester);

      await w.tapCard('Hab ich');

      final field = w.fieldWidget;
      expect(field.decoration?.hintText, 'Suchen');
      expect(w.sheetText, contains('Scannen'));
    });

    testWidgets('P13: "Austauschen" on the card opens the same window', (
      tester,
    ) async {
      final w = await _open(tester);

      await w.tapCard('Austauschen');

      expect(w.sheet, findsOneWidget);
      expect(w.sheetText, contains('Für 240 g Reis (roh)'));
    });

    testWidgets('P13: "Austauschen" in the sheet of a row opens the same '
        'window', (tester) async {
      final run = runOf([pickedLine('l', '240 g Reis (roh)', 'lang', 240)]);
      final w = await PickWindow.open(tester, run: run, stock: _stock);

      await w.tapRowAction('l', 'Austauschen');

      expect(w.sheet, findsOneWidget);
      expect(find.byKey(pickFieldKey), findsOneWidget);
    });

    testWidgets('P13: "Mit KI schätzen" and "Selbst eintragen" stand side by '
        'side below the list', (tester) async {
      final w = await _open(tester);
      await w.tapCard('Hab ich');

      final ai = find.descendant(
        of: w.sheet,
        matching: find.text('Mit KI schätzen'),
      );
      final own = find.descendant(
        of: w.sheet,
        matching: find.text('Selbst eintragen'),
      );

      expect(ai, findsOneWidget);
      expect(own, findsOneWidget);
      expect(tester.getCenter(ai).dy, closeTo(tester.getCenter(own).dy, 2));
      expect(tester.getCenter(ai).dx, lessThan(tester.getCenter(own).dx));
      expect(
        tester.getTopLeft(ai).dy,
        greaterThan(tester.getBottomLeft(w.pickRow('basmati')).dy),
      );
    });

    testWidgets('P13: no row has a plus', (tester) async {
      final w = await _open(tester);

      await w.tapCard('Hab ich');

      for (final plus in [Icons.add, Icons.add_rounded]) {
        expect(
          find.descendant(of: w.sheet, matching: find.byIcon(plus)),
          findsNothing,
        );
      }
    });

    testWidgets('P13: no "Etwas anderes suchen", no "Egal, irgendeins", no '
        'back arrow in the field', (tester) async {
      final w = await _open(tester);

      await w.tapCard('Hab ich');

      expect(w.screen, isNot(contains('Etwas anderes suchen')));
      expect(w.screen, isNot(contains('Egal, irgendeins')));
      expect(
        find.descendant(of: w.sheet, matching: find.byIcon(Icons.arrow_back)),
        findsNothing,
      );
    });

    testWidgets('P13: the row has the picture with the kcal bar directly '
        'under it, at the left of the name', (tester) async {
      final w = await _open(tester);
      await w.tapCard('Hab ich');

      final row = w.pickRow('lang');
      final picture = find.descendant(
        of: row,
        matching: find.byType(AppKcalPicture),
      );
      expect(picture, findsOneWidget);
      expect(kcalBar(row), findsOneWidget);
      expect(
        find.descendant(of: kcalBar(row), matching: find.text('350 kcal')),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(kcalBar(row)).dy,
        greaterThan(tester.getTopLeft(picture).dy),
      );
      expect(
        tester.getTopLeft(kcalBar(row)).dx,
        lessThan(tester.getTopLeft(find.text('Langkornreis')).dx),
      );
    });

    testWidgets('P13: the kcal stand in the bar, not with the macros', (
      tester,
    ) async {
      final w = await _open(tester);
      await w.tapCard('Hab ich');

      for (final label in ['F', 'KH', 'E']) {
        final column = macroColumn(w.pickRow('lang'), label);
        expect(column, findsOneWidget, reason: label);
        expect(
          tester.widget<Text>(column).textSpan!.toPlainText(),
          isNot(contains('kcal')),
        );
      }
    });

    testWidgets('P13: "F", "KH", "E" with their values in this order, each '
        'letter at its number', (tester) async {
      final w = await _open(tester);
      await w.tapCard('Hab ich');

      final row = w.pickRow('lang');
      String text(String label) =>
          tester.widget<Text>(macroColumn(row, label)).textSpan!.toPlainText();
      expect(text('F'), matches(RegExp(r'^F\s0,9$')));
      expect(text('KH'), matches(RegExp(r'^KH\s77$')));
      expect(text('E'), matches(RegExp(r'^E\s7,5$')));
      final f = tester.getTopLeft(macroColumn(row, 'F')).dx;
      final kh = tester.getTopLeft(macroColumn(row, 'KH')).dx;
      final e = tester.getTopLeft(macroColumn(row, 'E')).dx;
      expect(f, lessThan(kh));
      expect(kh, lessThan(e));
    });

    testWidgets('P13: the columns stand in fixed places, one under the '
        'other in every row', (tester) async {
      final w = await _open(tester);
      await w.tapCard('Hab ich');

      for (final label in ['F', 'KH', 'E']) {
        expect(
          tester.getTopLeft(macroColumn(w.pickRow('lang'), label)).dx,
          tester.getTopLeft(macroColumn(w.pickRow('basmati'), label)).dx,
          reason: label,
        );
      }
      final text = tester
          .widget<Text>(macroColumn(w.pickRow('basmati'), 'E'))
          .textSpan!
          .toPlainText();
      expect(text, matches(RegExp(r'^E\s8,6$')));
    });

    testWidgets('P13: the field has a magnifier at its left, a microphone '
        'and the scan button with its word "Scannen"; while I type the scan '
        'button has no word', (tester) async {
      final w = await _open(tester);
      await w.tapCard('Hab ich');

      final magnifier = find.descendant(
        of: w.sheet,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Icon &&
              (widget.icon == Icons.search ||
                  widget.icon == Icons.search_rounded),
        ),
      );
      expect(magnifier, findsOneWidget);
      expect(
        tester.getCenter(magnifier).dx,
        lessThan(tester.getCenter(w.field).dx),
      );
      expect(
        find.byKey(const Key('product_search_hub_voice_search_button')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(pickScanKey),
          matching: find.text('Scannen'),
        ),
        findsOneWidget,
      );

      await w.type('Reis');

      expect(find.byKey(pickScanKey), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(pickScanKey),
          matching: find.text('Scannen'),
        ),
        findsNothing,
      );
    });
  });
}
