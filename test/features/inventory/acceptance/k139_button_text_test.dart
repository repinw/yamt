import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';

// Source: K139 in lib/features/inventory/CRITERIA.md (#1062, user decision
// 2026-12-24): the main button shows its text only, never kcal, in every
// state, and its label is centred. The kcal live in the head and the table.

void main() {
  setUpAll(loadAppFonts);

  for (final page in headPages()) {
    testWidgets('K139: ${page.label}: the main button has only its text, '
        'centred', (tester) async {
      phone(tester);
      await page.open(tester);
      final button = find.byKey(eatDockMainButtonKey);
      if (button.evaluate().isEmpty) {
        // Kombinieren ("Mahlzeit ins Tagebuch", "In Vorrat") and "In den
        // Vorrat": their buttons have no dock key; look at what is tappable.
        var seen = 0;
        for (final text in [
          'Mahlzeit ins Tagebuch',
          'In Vorrat',
          'In den Vorrat',
        ]) {
          final labels = find.textContaining(text);
          if (labels.evaluate().isEmpty) continue;
          final tappable = find.ancestor(
            of: labels.last,
            matching: find.byWidgetPredicate((w) => w is InkResponse),
          );
          if (tappable.evaluate().isEmpty) continue;
          seen++;
          expect(
            find.descendant(
              of: tappable.first,
              matching: find.textContaining('kcal'),
            ),
            findsNothing,
            reason: '"$text" has no kcal',
          );
        }
        expect(seen, greaterThan(0), reason: 'a button with its text');
        return;
      }
      expect(mainText(tester), isNot(contains('kcal')));
      final label = find.descendant(of: button, matching: find.byType(Text));
      expect(label, findsOneWidget, reason: 'only the text');
      expect(
        tester.getCenter(label).dx,
        closeTo(tester.getCenter(button).dx, 2),
        reason: 'the label is centred',
      );
    });
  }

  testWidgets('K139: "Speisequark", "Gramm", 250: "Ins Tagebuch", no '
      '"170 kcal" on it', (tester) async {
    phone(tester);
    await openItemPage(tester, speisequark());
    await openPortionList(tester);
    await pickPortion(tester, 'Gramm');
    await dockEnterAmount(tester, '250');
    expect(mainText(tester), 'Ins Tagebuch');
    expect(stripText(tester, eatHeadStrip), '170 kcal');
  });

  testWidgets('K139: "Speisequark", 1000 typed over the 500 g in the '
      'Vorrat: the button is locked, its text only', (tester) async {
    phone(tester);
    await openItemPage(tester, speisequark());
    await dockEnterAmount(tester, '1000');
    expect(mainEnabled(tester), isFalse);
    expect(mainText(tester), isNot(contains('kcal')));
  });

  testWidgets('K139: largest text: the button shows its text only and '
      'nothing overflows', (tester) async {
    phone(tester, scale: 2, width: 360);
    await openItemPage(tester, speisequark());
    await dockEnterAmount(tester, '250');
    expect(mainText(tester), isNot(contains('kcal')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('K139: an empty number only greys the button, no text '
      'change, no kcal', (tester) async {
    phone(tester);
    await openItemPage(tester, speisequark());
    await dockEnterNumber(tester, '');
    expect(mainEnabled(tester), isFalse);
    expect(mainText(tester), isNot(contains('kcal')));
  });
}
