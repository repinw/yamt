// G11 header (E74): the header of "Icon ändern" shows the current icon only
// until I tap a tile; from then on it shows my pick, also after a failed save
// and for an item that showed its letter. Nothing is saved before "Fertig";
// a way out brings the old icon back at the next opening.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'icon_choice_fixtures.dart';
import 'icon_choice_harness.dart';
import 'icon_sheet_helpers.dart';

void main() {
  testWidgets('E74: a tap on `tomate`: the header shows `tomate` at once, '
      'nothing is saved, "Olivenöl" still shows `oel` outside', (tester) async {
    final world = await startShopping(tester, [
      shoppingEntry('Olivenöl', icon: 'oel'),
    ]);
    await openSheetOf(tester, 'Olivenöl');
    expect(headerIcon('oel'), findsOneWidget, reason: 'setup: header `oel`');
    final writes = world.firestore.writeOps;

    await choose(tester, 'tomate', done: false);

    expect(isFramed(tester, 'tomate'), isTrue);
    expect(headerIcon('tomate'), findsOneWidget, reason: 'The header: pick.');
    expect(headerIcon('oel'), findsNothing);
    expect(world.firestore.writeOps, writes, reason: 'Nothing is saved yet.');
    final tile = find.byKey(ShoppingListPageKeys.tile('Olivenöl'));
    expect(iconIn(tile, 'oel'), findsWidgets, reason: 'Outside: still `oel`.');
    await drain(tester);
  });

  testWidgets('E74: a tap on `tomate`, then on `ei`: frame and header show '
      '`ei`', (tester) async {
    await startShopping(tester, [shoppingEntry('Olivenöl', icon: 'oel')]);
    await openSheetOf(tester, 'Olivenöl');

    await choose(tester, 'tomate', done: false);
    await choose(tester, 'ei', done: false);

    expect(isFramed(tester, 'ei'), isTrue);
    expect(isFramed(tester, 'tomate'), isFalse);
    expect(headerIcon('ei'), findsOneWidget);
    expect(headerIcon('tomate'), findsNothing);
    await drain(tester);
  });

  for (final way in ['the X', 'a tap beside the sheet', 'back']) {
    testWidgets('E74: $way after a tap closes the sheet; opened again, the '
        'header shows `oel`', (tester) async {
      await startShopping(tester, [shoppingEntry('Olivenöl', icon: 'oel')]);
      await openSheetOf(tester, 'Olivenöl');
      await choose(tester, 'tomate', done: false);
      expect(headerIcon('tomate'), findsOneWidget, reason: 'setup: the pick');

      switch (way) {
        case 'the X':
          await tester.tap(sheetX);
        case 'back':
          await tester.binding.handlePopRoute();
        default:
          await tester.tapAt(const Offset(5, 5));
      }
      await settle(tester);
      expect(iconSheet, findsNothing, reason: 'The sheet closed.');

      await reopenSheet(tester);
      expect(headerIcon('oel'), findsOneWidget, reason: 'The header: `oel`.');
      expect(headerIcon('tomate'), findsNothing);
      expect(isFramed(tester, 'oel'), isTrue);
      await drain(tester);
    });
  }

  testWidgets('E74: an item that shows only its letter: after a tap the '
      'header shows `tomate` in place of the letter', (tester) async {
    final world = await startShopping(tester, [shoppingEntry('Pandanblatt')]);
    await openSheetOf(tester, 'Pandanblatt');
    expect(headerLetter('P'), findsOneWidget, reason: 'setup: the letter');
    final writes = world.firestore.writeOps;

    await choose(tester, 'tomate', done: false);

    expect(headerIcon('tomate'), findsOneWidget);
    expect(headerLetter('P'), findsNothing, reason: 'No letter any more.');
    expect(world.firestore.writeOps, writes, reason: 'Nothing is saved yet.');
    await drain(tester);
  });

  testWidgets('E74: a failed save keeps my pick in the header and framed, '
      'and "Olivenöl" still shows `oel` outside', (tester) async {
    final world = await startShopping(tester, [
      shoppingEntry('Olivenöl', icon: 'oel'),
    ]);
    await openSheetOf(tester, 'Olivenöl');
    await choose(tester, 'tomate', done: false);
    final before = textsInSheet(tester);

    world.firestore.offline = true;
    await tester.tap(find.text('Fertig'));
    await settle(tester);

    expect(iconSheet, findsOneWidget, reason: 'The sheet stays open.');
    expect(textsInSheet(tester).length, greaterThan(before.length));
    expect(isFramed(tester, 'tomate'), isTrue);
    expect(headerIcon('tomate'), findsOneWidget, reason: 'Header keeps pick.');
    expect(headerIcon('oel'), findsNothing);
    world.firestore.offline = false;
    await tester.tap(sheetX);
    await settle(tester);
    final tile = find.byKey(ShoppingListPageKeys.tile('Olivenöl'));
    expect(iconIn(tile, 'oel'), findsWidgets, reason: 'Outside: still `oel`.');
    await drain(tester);
  });
}
