import 'dart:async';

// U15: the page "Utensilien".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'acceptance_harness.dart';
import 'tile_harness.dart';

void main() {
  testWidgets('U15: title "Utensilien", "Zurück" left, "Hinzufügen" with a '
      'plus right, tiles in three columns, no old names', (tester) async {
    final setup = await createSetup(tester);
    await seedTile(tester, setup, id: 'a', name: 'Großer Topf', grams: 1586);
    await seedTile(tester, setup, id: 'b', name: 'Große Pfanne', grams: 1077);
    await seedTile(tester, setup, id: 'c', name: 'Kleiner Topf', grams: 742);
    await seedTile(tester, setup, id: 'd', name: 'Sieb', grams: 300);
    final app = await openPage(tester, setup);
    // Come to the page from another one, so that "Zurück" shows.
    app.router.go('/away');
    await settle(tester, seconds: 1);
    unawaited(app.router.push<void>('/'));
    await settle(tester);

    final title = find.text('Utensilien');
    expect(title, findsOneWidget, reason: 'the title reads "Utensilien"');
    final back = find.byTooltip('Zurück');
    expect(back, findsOneWidget, reason: '"Zurück" on the left');
    final add = find.text('Hinzufügen');
    expect(add, findsOneWidget, reason: '"Hinzufügen" on the right');
    expect(
      find.descendant(
        of: find.ancestor(of: add, matching: find.byType(AppBar)),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Icon &&
              (widget.icon == Icons.add || widget.icon == Icons.add_rounded),
        ),
      ),
      findsOneWidget,
      reason: '"Hinzufügen" comes with a plus',
    );
    expect(
      tester.getCenter(back).dx,
      lessThan(tester.getCenter(title).dx),
      reason: '"Zurück" stands left of the title',
    );
    expect(
      tester.getCenter(title).dx,
      lessThan(tester.getCenter(add).dx),
      reason: '"Hinzufügen" stands right of the title',
    );

    // Three columns: the first three tiles stand in one row, the fourth in
    // the row below under the first.
    final rects = tileRects(tester);
    expect(rects, hasLength(4));
    expect(columnsOf(tester), 3, reason: 'the tiles stand in three columns');
    expect(
      {rects[0].top.round(), rects[1].top.round(), rects[2].top.round()},
      hasLength(1),
      reason: 'the first three tiles share a row',
    );
    expect(rects[3].top, greaterThan(rects[0].top));
    expect(rects[3].left, rects[0].left, reason: 'the fourth under the first');

    expect(find.text('Küchenutensilien'), findsNothing);
    expect(find.text('Töpfe'), findsNothing);
  });
}
