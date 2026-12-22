// I1-I2 (scanner, #967): a receipt candidate without a picture shows a known
// icon, else its letter, and a saved line asks only with its product's name.
//
// Not covered: "in the product picker" of I1 (no seam named for it), and the
// second "And" of I2 ("the receipt line in the review keeps the status sign
// it shows today": the criterion names no value to assert).
//
// Red for the right reason: candidates show the box sign today, and the saved
// Vorrat item is not asked. This file does not compile until the builder adds
// `AppItemPicture.iconKey` and `itemIconHttpClientProvider`.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import 'acceptance_harness.dart';

InventoryItem _vorrat(String name, {String? icon}) {
  final item = InventoryItem.create(
    id: 'vorrat-$name',
    name: name,
    entryDate: DateTime.utc(2026, 11),
    storeName: 'REWE',
    quantity: 1,
  );
  return icon == null ? item : withStoredIcon(item, icon);
}

void main() {
  testWidgets('I1: "H-Milch 3,5 %" shows `milch`, "Milchreis" shows "M"; '
      'nothing is sent', (tester) async {
    // The server would answer for every name: a send would show.
    final server = FakeItemIconServer(
      answers: {'H-Milch 3,5 %': 'butter', 'Milchreis': 'reis'},
    );
    final h = AcceptanceHarness()
      ..extraOverrides = [iconServerOverride(server)]
      ..serverHits = [
        AcceptanceHarness.hit('H-Milch 3,5 %'),
        AcceptanceHarness.hit('Milchreis', n: 2),
      ]
      ..aiReads(lines: [(id: 'l1', raw: 'H-MILCH 3,5%', name: null)]);
    h.inventory.items = [_vorrat('H-Milch 3,5 %', icon: 'milch')];
    await h.pump(tester);
    await h.scan(tester);

    // The suggestion of the line is the first candidate.
    expect(
      iconIn(find.byKey(suggestionKey('l1')), 'milch'),
      findsOneWidget,
      reason: 'The known icon, in place of the box sign.',
    );

    // The candidates of the line.
    await tester.tap(find.text('H-MILCH 3,5%'));
    await tester.pumpAndSettle();
    Finder tileOf(String name) =>
        find.ancestor(of: find.text(name), matching: find.byType(ListTile));
    expect(iconIn(tileOf('H-Milch 3,5 %'), 'milch'), findsOneWidget);
    expect(letterIn(tileOf('Milchreis'), 'M'), findsOneWidget);
    expect(anyIconIn(tileOf('Milchreis')), findsNothing);

    expect(
      server.askedNames,
      isEmpty,
      reason: 'Neither a candidate nor the printed line is sent.',
    );
  });

  testWidgets('I2: the saved line "HAEHN.BRUST 400G" asks with '
      '"Hähnchenbrust", never with the printed line', (tester) async {
    final server = FakeItemIconServer(answers: {'Hähnchenbrust': 'haehnchen'});
    final h = AcceptanceHarness()
      ..extraOverrides = [iconServerOverride(server)]
      ..serverHits = [AcceptanceHarness.hit('Hähnchenbrust')]
      ..aiReads(
        lines: [(id: 'l1', raw: 'HAEHN.BRUST 400G', name: 'Hähnchenbrust')],
      );
    await h.pump(tester);
    await h.scan(tester);
    await tester.tap(find.byKey(suggestionKey('l1')));
    await tester.pumpAndSettle();
    expect(server.askedNames, isEmpty, reason: 'Nothing is asked in review.');

    await tester.tap(find.byKey(saveButtonKey));
    await tester.pumpAndSettle();
    await pumpUntil(tester, () => server.askedNames.isNotEmpty);

    expect(server.askedNames, [
      'Hähnchenbrust',
    ], reason: 'The new Vorrat item asks with its product name, once.');
    expectOnlyNamesGoOut(server);
    expect(
      h.inventory.items.where((item) => item.name == 'Hähnchenbrust'),
      hasLength(1),
    );
  });
}
