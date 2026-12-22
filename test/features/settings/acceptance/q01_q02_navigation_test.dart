import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('Q1: the row "Quellen" sits directly above "Über die App"', (
    tester,
  ) async {
    await pumpSettings(tester, fake: FakeUrlLauncher());
    await reveal(tester, find.text('Über die App'));
    final tiles = find.byType(SettingsTile);
    final count = tiles.evaluate().length;
    int? sources;
    int? about;
    for (var i = 0; i < count; i++) {
      final tile = tiles.at(i);
      if (find
          .descendant(of: tile, matching: find.text('Quellen'))
          .evaluate()
          .isNotEmpty) {
        sources = i;
      }
      if (find
          .descendant(of: tile, matching: find.text('Über die App'))
          .evaluate()
          .isNotEmpty) {
        about = i;
      }
    }
    expect(sources, isNotNull, reason: 'no settings row "Quellen"');
    expect(about, isNotNull);
    expect(sources, about! - 1);
    expect(
      tester.getTopLeft(find.text('Quellen')).dy,
      lessThan(tester.getTopLeft(find.text('Über die App')).dy),
    );
  });

  for (final (locale, title, line) in [
    ('de', 'Quellen', 'Woher unsere Produktdaten kommen'),
    ('en', 'Sources', 'Where our product data comes from'),
  ]) {
    testWidgets('Q1: the row "$title" has the second line "$line"', (
      tester,
    ) async {
      await pumpSettings(tester, fake: FakeUrlLauncher(), locale: locale);
      await reveal(
        tester,
        find.text(locale == 'de' ? 'Über die App' : 'About'),
      );
      final row = find.widgetWithText(SettingsTile, title);
      expect(row, findsOneWidget, reason: 'no settings row "$title"');
      expect(
        find.descendant(of: row, matching: find.text(line)),
        findsOneWidget,
        reason: 'second line in the same row',
      );
    });
  }

  testWidgets('Q2: tap on "Quellen" opens the page, back returns', (
    tester,
  ) async {
    await pumpSettings(tester, fake: FakeUrlLauncher());
    await openSources(tester);
    // The page is open: Einstellungen lies behind it, its rows are hidden.
    expect(find.text('Über die App'), findsNothing);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Quellen')),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Zurück'));
    await tester.pumpAndSettle();
    expect(find.text('Über die App'), findsOneWidget);

    // Phone back works too.
    await openSources(tester);
    expect(find.text('Über die App'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Über die App'), findsOneWidget);
  });
}
