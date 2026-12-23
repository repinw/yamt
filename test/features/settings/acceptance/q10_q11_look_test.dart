import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';

const _intro =
    'Viele Produktdaten und Produktfotos kommen von Open Food Facts, einer '
    'freien Datenbank, an der alle mitschreiben können.';
const _notice =
    'Enthält Informationen aus Open Food Facts, verfügbar unter der Open '
    'Database License (ODbL).';
const _licences = [
  'Open Database License (ODbL) 1.0',
  'Database Contents License (DbCL) 1.0',
  'Creative Commons Attribution-ShareAlike 3.0 (CC BY-SA 3.0)',
];

void main() {
  for (final brightness in Brightness.values) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets(
        'Q10: page reads in full, ${brightness.name}, text size $scale',
        (tester) async {
          await pumpSettings(
            tester,
            fake: FakeUrlLauncher(),
            brightness: brightness,
            textScale: scale,
          );
          await openSources(tester);

          final texts = [
            _intro,
            _notice,
            for (final r in allRows) r.de,
            ..._licences,
            plainFoodsSentence.de,
            changeNotice.de,
            for (final r in tableRows) r.detail,
          ];
          for (final t in texts) {
            final f = find.text(t, findRichText: true);
            await reveal(tester, f);
            expect(f, findsOneWidget, reason: t);
            final paragraph = tester.renderObject<RenderParagraph>(f);
            expect(paragraph.didExceedMaxLines, isFalse, reason: 'cut: $t');
            expect(
              paragraph.text.toPlainText(),
              isNot(contains('…')),
              reason: t,
            );
          }
          // The last row can be reached by scrolling.
          final last = find.text('Lizenz der drei Tabellen');
          await reveal(tester, last);
          final screen =
              tester.view.physicalSize / tester.view.devicePixelRatio;
          expect(tester.getRect(last).bottom, lessThanOrEqualTo(screen.height));
          expect(tester.takeException(), isNull, reason: 'overflow');
        },
      );
    }
  }

  testWidgets('Q11: each row is at least 48 x 48 to tap', (tester) async {
    await pumpSettings(tester, fake: FakeUrlLauncher());
    await openSources(tester);
    for (final row in allRows) {
      final title = find.text(row.de);
      await reveal(tester, title);
      final inks = find.ancestor(of: title, matching: find.byType(InkWell));
      expect(inks, findsWidgets, reason: '${row.de} is tappable');
      final rect = tester.getRect(inks.last);
      expect(rect.height, greaterThanOrEqualTo(48), reason: row.de);
      expect(rect.width, greaterThanOrEqualTo(48), reason: row.de);
    }
  });

  testWidgets('Q11: no icon-only control on the page', (tester) async {
    await pumpSettings(tester, fake: FakeUrlLauncher());
    await openSources(tester);
    for (final b in tester.widgetList<IconButton>(find.byType(IconButton))) {
      expect(b.tooltip, isNotNull, reason: 'icon button without a label');
      expect(b.tooltip, isNotEmpty);
    }
  });

  for (final (locale, label, field) in [
    ('de', 'Öffnet im Browser', 0),
    ('en', 'Opens in the browser', 1),
  ]) {
    testWidgets('Q11: each row tells a screen reader "$label" ($locale)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSettings(tester, fake: FakeUrlLauncher(), locale: locale);
      await openSources(tester, label: locale == 'de' ? 'Quellen' : 'Sources');
      for (final row in allRows) {
        final title = field == 0 ? row.de : row.en;
        final finder = find.text(title);
        await reveal(tester, finder);
        expect(
          tester.getSemantics(finder).label,
          contains(label),
          reason: title,
        );
      }
      handle.dispose();
    });
  }
}
