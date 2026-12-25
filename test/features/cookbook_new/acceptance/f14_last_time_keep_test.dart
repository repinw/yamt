// F14: "Als Fassung merken" keeps "Wie letztes Mal" as an own Fassung with
// the values of that cooking; the amounts under 10 % off keep the Fassung's.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'f_last_time_harness.dart';
import 'recipe_page_harness.dart';

void main() {
  // The test font is one em wide per glyph; these lines need the real one.
  setUpAll(loadRealFonts);

  final portions = find.byKey(key('recipe-portions'));
  final more = find.byKey(key('recipe-portions-more'));
  final less = find.byTooltip('Eine Portion weniger');
  final keep = find.byKey(key('recipe-keep-version'));
  final sheet = find.byKey(key('recipe-save-sheet'));

  Future<ShownApp> openKeep(
    WidgetTester tester, {
    double width = 400,
    double textScale = 1,
  }) async {
    final app = await openLastTimeHousehold(
      tester,
      lastCooks: [sixCook()],
      versions: [haehnchen()],
    );
    await showPage(
      tester,
      app,
      choose: lastCookId,
      width: width,
      textScale: textScale,
    );
    return app;
  }

  testWidgets('F14: "Als Fassung merken" stands below the version button, at '
      'the left, on one line with the portions', (tester) async {
    await openKeep(tester, width: 360);

    expect(keep, findsOneWidget);
    expect(txt('Als Fassung merken', within: keep), findsOneWidget);
    final version = tester.getRect(button);
    final kept = tester.getRect(keep);
    final minus = tester.getRect(less);
    final plus = tester.getRect(more);
    expect(kept.top, greaterThanOrEqualTo(version.bottom - 1));
    expect(plus.top, greaterThanOrEqualTo(version.bottom - 1));
    expect(kept.left, closeTo(version.left, 1));
    expect(kept.right, lessThanOrEqualTo(minus.left + 1));
    expect(plus.right, closeTo(360 - version.left, 1), reason: 'at the right');
    expect(kept.center.dy, closeTo(plus.center.dy, 1), reason: 'centered');
  });

  testWidgets('F14: at 360 wide the texts of the version button, of "Als '
      'Fassung merken", and of the portions are one line each', (tester) async {
    await openKeep(tester, width: 360);

    expectOneLine(tester, button, 'Wie letztes Mal · 22. Dez.');
    expectOneLine(tester, keep, 'Als Fassung merken');
    expectOneLine(tester, portions, '6 Portionen');
  });

  for (final (width, scale) in [(360.0, 1.3), (320.0, 2.0)]) {
    testWidgets('F14: at ${width.round()} wide and text scale $scale nothing '
        'is cut and nothing overlaps', (tester) async {
      await openKeep(tester, width: width, textScale: scale);

      final parts = [
        tester.getRect(button),
        tester.getRect(keep),
        tester.getRect(less),
        tester.getRect(portions),
        tester.getRect(more),
      ];
      for (var i = 0; i < parts.length; i++) {
        expect(parts[i].left, greaterThanOrEqualTo(0));
        expect(parts[i].right, lessThanOrEqualTo(width));
        for (var j = i + 1; j < parts.length; j++) {
          expect(
            parts[i].deflate(0.5).overlaps(parts[j].deflate(0.5)),
            isFalse,
            reason: 'parts $i and $j overlap',
          );
        }
      }
      // No word breaks in the two texts that stand at the left.
      for (final (within, words) in [
        (button, ['Wie', 'letztes', 'Mal']),
        (keep, ['Als', 'Fassung', 'merken']),
      ]) {
        for (final word in words) {
          expectOneLine(tester, within, word);
        }
        expectNothingCut(within);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('F14: where a word of "Als Fassung merken" has no room beside '
      'the portions, they stand below it, at the right', (tester) async {
    await openKeep(tester, width: 320, textScale: 2);

    final kept = tester.getRect(keep);
    final plus = tester.getRect(more);
    expect(tester.getRect(less).top, greaterThanOrEqualTo(kept.bottom - 1));
    expect(plus.right, closeTo(320 - tester.getRect(button).left, 1));
  });

  testWidgets('F14: it does not stand at the Original', (tester) async {
    final app = await openKeep(tester);

    controllerOf(app).showVersion(null);
    await settlePage(tester);

    expect(keep, findsNothing);
  });

  testWidgets('F14: it does not stand at an own Fassung', (tester) async {
    final app = await openKeep(tester);

    controllerOf(app).showVersion('v-haehnchen');
    await settlePage(tester);

    expect(keep, findsNothing);
  });

  testWidgets('F14: it does not stand while a cooking runs', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: [sixCook()],
      choose: lastCookId,
      runs: [runOf(originalLines, versionId: lastCookId)],
    );

    expect(keep, findsNothing);
  });

  testWidgets('F14: the sheet opens with the difference line, "Fassung 2", '
      'and only "Als neue Fassung"', (tester) async {
    await openKeep(tester);

    await tester.tap(keep);
    await settlePage(tester);

    expect(sheet, findsOneWidget);
    expect(
      txt(
        'Für 6 · Rinderhack 850 statt 750 g · ohne Kümmel',
        within: find.byKey(key('recipe-save-difference')),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(key('recipe-save-name')))
          .controller!
          .text,
      'Fassung 2',
    );
    expect(txt('Als neue Fassung', within: sheet), findsOneWidget);
    expect(find.textContaining('ändern'), findsNothing);
  });

  testWidgets('F14: "Als neue Fassung": 6 portions, 850 g Rinderhack, 300 g '
      "Möhren (310 is under 10 %), no Kümmel; shown with the cooking's "
      'values; no AI; "Wie letztes Mal" stays', (tester) async {
    final app = await openKeep(tester);
    await tester.tap(keep);
    await settlePage(tester);

    await tester.tap(txt('Als neue Fassung', within: sheet));
    await settlePage(tester);
    await tester.runAsync(app.settle);

    final saved = (await tester.runAsync(app.versions.readAll))!
        .where((version) => version.name == 'Fassung 2')
        .single;
    expect(saved.portions, 6);
    expect(saved.ingredients, contains('850 g Rinderhack'));
    expect(saved.ingredients, contains('300 g Möhren'));
    expect(saved.ingredients.any((line) => line.contains('Kümmel')), isFalse);
    expect(saved.ingredients.any((line) => line.contains('310')), isFalse);
    expect(txtHas('Fassung 2', within: button), findsOneWidget);
    expect(textOf(values), '560 kcal F 14 g KH 62 g E 46 g');
    expect(
      txt('pro Portion · zuletzt gekocht am 22. Dez.', within: note),
      findsOneWidget,
    );
    expect(app.estimates.calls, 0, reason: 'the cooking brings the values');
    expect(app.assignments.calls, 0, reason: 'the cooking added no line');

    await openMenu(tester);
    expect(
      txtHas('Wie letztes Mal · 22. Dez.', within: lastEntry),
      findsOneWidget,
    );
  });

  testWidgets('F14: a cooking that swapped a line asks for the step '
      'assignment once, never for the estimate (Z7)', (tester) async {
    final app = await openLastTimeHousehold(
      tester,
      lastCooks: [sixCook(swap: 'Chinakohl')],
    );
    await showPage(tester, app, choose: lastCookId);
    await tester.tap(keep);
    await settlePage(tester);

    await tester.tap(txt('Als neue Fassung', within: sheet));
    await settlePage(tester);
    await tester.runAsync(app.settle);

    expect(app.estimates.calls, 0);
    expect(app.assignments.calls, 1);
  });
}
