import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';

void main() {
  for (final row in allRows) {
    final q = tableRows.contains(row) ? 'Q15' : 'Q6';
    testWidgets('$q: row "${row.de}" opens ${row.url} in the browser', (
      tester,
    ) async {
      final fake = FakeUrlLauncher();
      await pumpSettings(tester, fake: fake);
      await openSources(tester);
      await reveal(tester, find.text(row.de));
      await tester.tap(find.text(row.de));
      await tester.pumpAndSettle();
      expect(fake.urls, [row.url]);
      expect(fake.outsideApp, [true]);
    });

    testWidgets('$q: row "${row.en}" opens the same address in English', (
      tester,
    ) async {
      final fake = FakeUrlLauncher();
      await pumpSettings(tester, fake: fake, locale: 'en');
      await openSources(tester, label: 'Sources');
      await reveal(tester, find.text(row.en));
      await tester.tap(find.text(row.en));
      await tester.pumpAndSettle();
      expect(fake.urls, [row.url]);
      expect(fake.outsideApp, [true]);
    });
  }

  testWidgets('Q7: without a connection everything shows at once, no error', (
    tester,
  ) async {
    // The page needs no network; the fake launcher is the only outside world.
    final fake = FakeUrlLauncher();
    await pumpSettings(tester, fake: fake);
    await reveal(tester, find.text('Über die App'));
    final row = find.text('Quellen');
    expect(row, findsOneWidget, reason: 'settings row "Quellen" is missing');
    await reveal(tester, row);
    await tester.tap(row);
    await tester.pump(); // first frame of the page
    await tester.pump(const Duration(milliseconds: 600)); // transition only
    expect(
      find.textContaining('Open Food Facts', findRichText: true),
      findsWidgets,
    );
    // Q12, Q13, Q14 with the credits: all there at once, no loading sign.
    for (final t in [
      plainFoodsSentence.de,
      changeNotice.de,
      for (final r in tableRows) ...[r.de, r.detail],
    ]) {
      final f = find.text(t, findRichText: true);
      await reveal(tester, f);
      expect(f, findsOneWidget, reason: t);
    }
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.textContaining(
        RegExp('Fehler|Error|nicht geladen|konnte nicht'),
        findRichText: true,
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  for (final throwing in [false, true]) {
    for (final row in allRows) {
      testWidgets(
        'Q8: row "${row.de}" that ${throwing ? 'throws' : 'cannot be opened'} '
        'shows the message and stays',
        (tester) async {
          final fake = FakeUrlLauncher()
            ..opens = false
            ..throws = throwing;
          await pumpSettings(tester, fake: fake);
          await openSources(tester);
          await reveal(tester, find.text(row.de));
          await tester.tap(find.text(row.de));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(
            find.text('Der Link konnte nicht geöffnet werden.'),
            findsOneWidget,
          );
          expect(find.text('Open Food Facts'), findsWidgets);
          expect(find.text('Über die App'), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('Q8: the message reads in English too', (tester) async {
    final fake = FakeUrlLauncher()..opens = false;
    await pumpSettings(tester, fake: fake, locale: 'en');
    await openSources(tester, label: 'Sources');
    await reveal(tester, find.text('Database license'));
    await tester.tap(find.text('Database license'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('The link could not be opened.'), findsOneWidget);
  });
}
