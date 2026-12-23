// U20: large text up to 2.0 keeps names and weights whole.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';
import 'tile_harness.dart';

void main() {
  testWidgets('U20: at text size 2.0 the tiles keep two columns and whole '
      'names and weights', (tester) async {
    final setup = await createSetup(tester);
    await seedTile(
      tester,
      setup,
      id: 'a',
      name: 'Großer Plastikbehälter',
      grams: 89,
    );
    await seedTile(tester, setup, id: 'b', name: 'Großer Topf', grams: 1586);
    await seedTile(tester, setup, id: 'c', name: 'Sieb', grams: 300);
    await openPage(tester, setup, textScale: 2);

    final long = find.text('Großer Plastikbehälter');
    expect(long, findsOneWidget, reason: 'the whole name');
    expect(isCutOff(tester, long), isFalse, reason: 'no "…"');
    expect(find.textContaining('…'), findsNothing);
    expect(weightText('89'), findsOneWidget);
    expect(linesOf(tester, weightText('89')), 1);
    expect(weightText('1.586'), findsOneWidget);
    expect(linesOf(tester, weightText('1.586')), 1);
    expect(
      {
        tester.getTopLeft(long).dx.round(),
        tester.getTopLeft(find.text('Großer Topf')).dx.round(),
      },
      hasLength(2),
      reason: 'two columns at text size 2.0',
    );
    expect(tester.takeException(), isNull, reason: 'no overflow');
  });

  testWidgets('U20: at text size 2.0 the sheet can be filled in and saved', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup, textScale: 2);
    await openAddSheet(tester);
    await typeName(tester, 'Sieb');
    await typeWeight(tester, '300');

    for (final label in ['Foto machen', 'Aus der Galerie']) {
      expect(find.text(label), findsOneWidget, reason: '"$label" whole');
    }
    final save = find.widgetWithText(FilledButton, 'Hinzufügen').last;
    await tester.ensureVisible(save);
    await tester.pump();
    await tester.tap(save);
    await settle(tester);

    expect(find.text('Utensil hinzufügen'), findsNothing);
    final saved = await tester.runAsync(setup.storedUtensils);
    expect(saved, hasLength(1));
    expect(tester.takeException(), isNull);
  });
}
