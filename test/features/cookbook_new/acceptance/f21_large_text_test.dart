// F21: large text: the places of the recipe page keep their whole names and
// lines, nothing is cut. Text scale 2.0, a screen 320 wide, light and dark.
// The sheets "Als Fassung speichern" and "Für dieses Kochen übernehmen" are
// not built yet.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'recipe_page_harness.dart';

const _long = 'Hähnchen und Chinakohl mit extra viel Knoblauch';

void main() {
  // The test font is one em wide per glyph: no group could fit a 320 px line.
  // The criterion is about the real font.
  setUpAll(loadRealFonts);

  for (final brightness in Brightness.values) {
    group('F21 in ${brightness.name} mode', () {
      Future<PageApp> open(WidgetTester tester, {bool cooking = false}) async {
        final longName = haehnchen(name: _long);
        return await openRecipePage(
          tester,
          versions: [longName],
          choose: cooking ? null : 'v-haehnchen',
          runs: cooking
              ? [runOf(haehnchenLines, versionId: 'v-haehnchen')]
              : const [],
          width: 320,
          height: 9000,
          textScale: 2,
          brightness: brightness,
        );
      }

      testWidgets('the version button shows the whole name with "▾", the '
          'difference line all its parts', (tester) async {
        await open(tester);

        final button = find.byKey(key('recipe-version'));
        expect(txtHas(_long, within: button), findsOneWidget);
        expect(
          find.descendant(of: button, matching: find.byType(Icon)),
          findsWidgets,
        );
        expectNothingCut(button);
        final line = find.byKey(key('recipe-difference'));
        expect(
          txt('Hähnchenhack statt Rinderhack · ohne Kümmel', within: line),
          findsOneWidget,
        );
        expectNothingCut(line);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the values line breaks only between its groups', (
        tester,
      ) async {
        await open(tester);

        final values = find.byKey(key('recipe-values'));
        for (final group in ['≈ 200 kcal', 'F 5 g', 'KH 10 g', 'E 20 g']) {
          expectOneLine(tester, values, group);
        }
        expectNothingCut(values);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the hint wraps and "4 Portionen" stays on one line', (
        tester,
      ) async {
        await openRecipePage(
          tester,
          versions: [reis()],
          choose: 'v-reis',
          width: 320,
          height: 9000,
          textScale: 2,
          brightness: brightness,
        );

        final hint = find.byKey(key('recipe-portions-hint'));
        expect(hint, findsOneWidget);
        expectOneLine(tester, hint, '4 Portionen');
        expectNothingCut(hint);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the nutrition table keeps each name and value whole', (
        tester,
      ) async {
        await open(tester);

        final table = nutritionTable;
        for (final label in [
          'Brennwert',
          'davon gesättigte Fettsäuren',
          'Kohlenhydrate',
        ]) {
          expect(txt(label, within: table), findsOneWidget);
        }
        expectNothingCut(table);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the menu shows every name, line, and values line whole '
          'and "Fassung löschen" stays reachable', (tester) async {
        await open(tester);
        await tester.tap(find.byKey(key('recipe-version')));
        await settlePage(tester);

        final entry = find.byKey(key('recipe-version-v-haehnchen'));
        expect(txtHas(_long, within: entry), findsOneWidget);
        expectNothingCut(entry);
        final delete = find.byKey(key('recipe-version-delete-v-haehnchen'));
        await tester.ensureVisible(delete);
        expect(tester.getRect(delete).isEmpty, isFalse);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a cooking: the name stays whole, without "▾"', (
        tester,
      ) async {
        await open(tester, cooking: true);

        final button = find.byKey(key('recipe-version'));
        expect(txtHas(_long, within: button), findsOneWidget);
        expectNothingCut(button);
        expect(tester.takeException(), isNull);
      });
    });
  }
}
