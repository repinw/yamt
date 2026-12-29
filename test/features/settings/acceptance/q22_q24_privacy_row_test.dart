import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';

import 'acceptance_harness.dart';

typedef _Row = ({
  String locale,
  String title,
  String detail,
  String url,
  String failed,
  String opensInBrowser,
  String above,
  String below,
});

const _rows = <_Row>[
  (
    locale: 'de',
    title: 'Datenschutz',
    detail: 'Welche Daten wir speichern und wofür',
    url: 'https://yamt.de/datenschutz-app/',
    failed: 'Der Link konnte nicht geöffnet werden.',
    opensInBrowser: 'Öffnet im Browser',
    above: 'An fehlende Zutaten erinnern',
    below: 'Daten exportieren',
  ),
  (
    locale: 'en',
    title: 'Privacy',
    detail: 'Which data we store and what for',
    url: 'https://yamt.de/datenschutz-app/en/',
    failed: 'The link could not be opened.',
    opensInBrowser: 'Opens in the browser',
    above: 'Remind me of missing ingredients',
    below: 'Export data',
  ),
];

void main() {
  for (final row in _rows) {
    testWidgets('Q22: the row opens our privacy text (${row.locale})', (
      tester,
    ) async {
      final fake = FakeUrlLauncher();
      await pumpSettings(tester, fake: fake, locale: row.locale);
      await reveal(tester, find.text(row.title));
      expect(find.text(row.detail), findsOneWidget);
      // On top of the group "App": below the reminder of the group before
      // (E1) and above the data export.
      final group = find.ancestor(
        of: find.text(row.title),
        matching: find.byType(SettingsSection),
      );
      expect(tester.widget<SettingsSection>(group).title, 'App');
      double top(String text) =>
          tester.getTopLeft(find.text(text, skipOffstage: false)).dy;
      expect(top(row.title), greaterThan(top(row.above)));
      expect(top(row.title), lessThan(top(row.below)));

      await tester.tap(find.text(row.title));
      await tester.pumpAndSettle();

      expect(fake.urls, [row.url]);
      expect(fake.outsideApp, [true]);
      expect(find.byType(SnackBar), findsNothing);
    });

    for (final throwing in [false, true]) {
      testWidgets(
        'Q23: a text that ${throwing ? 'throws' : 'cannot be opened'} shows '
        'the message and stays (${row.locale})',
        (tester) async {
          final fake = FakeUrlLauncher()
            ..opens = false
            ..throws = throwing;
          await pumpSettings(tester, fake: fake, locale: row.locale);
          await reveal(tester, find.text(row.title));
          await tester.tap(find.text(row.title));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));

          expect(find.text(row.failed), findsOneWidget);
          expect(find.text(row.title), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'Q24: the row shows in full and says that it leaves the app '
          '(${row.locale}, ${brightness.name}, text size $scale)',
          (tester) async {
            final handle = tester.ensureSemantics();
            await pumpSettings(
              tester,
              fake: FakeUrlLauncher(),
              locale: row.locale,
              brightness: brightness,
              textScale: scale,
            );
            for (final text in [row.title, row.detail]) {
              final finder = find.text(text);
              await reveal(tester, finder);
              final paragraph = tester.renderObject<RenderParagraph>(finder);
              expect(paragraph.didExceedMaxLines, isFalse, reason: text);
            }
            final ink = find.ancestor(
              of: find.text(row.title),
              matching: find.byType(InkWell),
            );
            final size = tester.getSize(ink.last);
            expect(size.height, greaterThanOrEqualTo(48));
            expect(size.width, greaterThanOrEqualTo(48));
            expect(
              find.descendant(
                of: ink.last,
                matching: find.byIcon(Icons.open_in_new_rounded),
              ),
              findsOneWidget,
            );
            expect(
              find.descendant(
                of: ink.last,
                matching: find.byIcon(Icons.chevron_right_rounded),
              ),
              findsNothing,
            );
            expect(
              tester.getSemantics(find.text(row.title)).label,
              contains(row.opensInBrowser),
            );
            expect(tester.takeException(), isNull, reason: 'overflow');
            handle.dispose();
          },
        );
      }
    }
  }
}
