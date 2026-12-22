// G11 "Where the grid opens" (E75): "Icon ändern" opens with the framed tile
// fully visible when it stands below the first visible part, else at the top;
// after that only the user scrolls it.
//
// Uses the REAL carried set (assets/item_icons/item_icons.json) on a phone of
// 360 x 800 dp. In that set `apfel` and `banane` stand first, `oel` stands far
// down, the last one is the last of the file. (The criterion's examples
// name `banane` below and `oel` in the first row; in the carried set it is
// the other way round, so the tests use the real positions.)
import 'package:flutter_test/flutter_test.dart';

import 'icon_choice_fixtures.dart';
import 'icon_choice_harness.dart';
import 'icon_sheet_helpers.dart';

void main() {
  for (final icon in ['oel', 'milch', carriedIcons().last]) {
    testWidgets('E75: `$icon` stands below the first visible part: the grid '
        'opens with its framed tile fully visible', (tester) async {
      expect(
        carriedIcons().indexOf(icon),
        greaterThan(30),
        reason: 'setup: `$icon` stands far below the first rows',
      );
      await startShopping(tester, [shoppingEntry('Olivenöl', icon: icon)]);
      await openSheetOf(tester, 'Olivenöl');

      expect(isFramed(tester, icon), isTrue, reason: 'The current is framed.');
      expect(
        scrolled(tester),
        greaterThan(0),
        reason: 'The grid opened scrolled, not at the top.',
      );
      expect(
        insideViewport(tester, tester.getRect(wholeTile(icon))),
        isTrue,
        reason:
            'The framed tile is not cut by the grid and not under "Fertig".',
      );
      final done = tester.getRect(
        find.descendant(of: iconSheet, matching: find.text('Fertig')),
      );
      expect(
        tester.getRect(wholeTile(icon)).bottom,
        lessThanOrEqualTo(done.top),
        reason: 'The framed tile is not under "Fertig".',
      );
      await drain(tester);
    });
  }

  for (final icon in ['apfel', 'banane']) {
    testWidgets('E75: `$icon` stands in the first visible part: the grid '
        'opens at the top', (tester) async {
      await startShopping(tester, [shoppingEntry('Olivenöl', icon: icon)]);
      await openSheetOf(tester, 'Olivenöl');

      expect(isFramed(tester, icon), isTrue, reason: 'The current is framed.');
      expect(scrolled(tester), closeTo(0, 0.5), reason: 'It opens at the top.');
      await drain(tester);
    });
  }

  testWidgets('E75: an item that shows only its letter opens at the top, '
      'nothing framed', (tester) async {
    await startShopping(tester, [shoppingEntry('Pandanblatt')]);
    await openSheetOf(tester, 'Pandanblatt');

    expect(scrolled(tester), closeTo(0, 0.5));
    expect(anyFramed(tester), isFalse);
    await drain(tester);
  });

  testWidgets('E75: an item with an icon the app cannot draw yet opens at '
      'the top, nothing framed', (tester) async {
    await startShopping(tester, [shoppingEntry('Halloumi', icon: 'halloumi')]);
    await openSheetOf(tester, 'Halloumi');

    expect(letterIn(iconSheet, 'H'), findsWidgets, reason: 'The letter.');
    expect(scrolled(tester), closeTo(0, 0.5));
    expect(anyFramed(tester), isFalse);
    await drain(tester);
  });

  testWidgets('E75: a tap on a tile does not move the grid', (tester) async {
    await startShopping(tester, [shoppingEntry('Olivenöl', icon: 'oel')]);
    await openSheetOf(tester, 'Olivenöl');
    final opened = scrolled(tester);
    expect(opened, greaterThan(0), reason: 'setup: it opened scrolled');

    final other = visibleTileExcept(tester, 'oel');
    await tester.tap(tileInSheet(other));
    await settle(tester);

    expect(isFramed(tester, other), isTrue);
    expect(scrolled(tester), closeTo(opened, 0.5));
    await drain(tester);
  });

  testWidgets('E75: a failed save does not move the grid', (tester) async {
    final world = await startShopping(tester, [
      shoppingEntry('Olivenöl', icon: 'oel'),
    ]);
    await openSheetOf(tester, 'Olivenöl');
    final opened = scrolled(tester);
    expect(opened, greaterThan(0), reason: 'setup: it opened scrolled');
    final other = visibleTileExcept(tester, 'oel');
    await tester.tap(tileInSheet(other));
    await settle(tester);
    final before = textsInSheet(tester);

    world.firestore.offline = true;
    await tester.tap(find.text('Fertig'));
    await settle(tester);

    expect(textsInSheet(tester).length, greaterThan(before.length));
    expect(isFramed(tester, other), isTrue, reason: 'The sheet stays open.');
    expect(scrolled(tester), closeTo(opened, 0.5));
    world.firestore.offline = false;
    await drain(tester);
  });
}
