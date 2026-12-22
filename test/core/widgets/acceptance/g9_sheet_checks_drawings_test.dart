// G9 "Icon ändern brings the newest drawings" (E71, E73): opening "Icon ändern"
// checks the state of the drawings (the check is a `GET` of the one icon
// address, never a `POST` with names) and fetches another state; it never
// makes the sheet wait.
//
// The server is a fake whose state "B" holds the carried set in its order,
// draws `milch` again and adds three invented icons (`newIcons`). Every phone
// starts with the drawings of the bundled state "A"; the list entries show
// icons that "A" draws, so no start check and no name question runs on its own
// (each test says so in a setup line).
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'icon_choice_fixtures.dart';
import 'icon_choice_harness.dart';
import 'icon_sheet_helpers.dart';

/// The one request of the check: a `GET` of the icon address, with nothing
/// in it.
void _expectOnlyStateChecks(FakeItemIconServer server) {
  expect(server.posts, isEmpty, reason: 'No name is asked.');
  expect(server.askedNames, isEmpty);
  for (final request in server.gets) {
    expect(request.url, FakeItemIconServer.address);
    expect(request.url.hasQuery, isFalse);
    expect(request.body, isEmpty, reason: 'Nothing of the household goes.');
  }
}

/// What the picture of the entry [name] is drawn from.
Object _pictureOf(WidgetTester tester, String name) {
  final tile = find.byKey(ShoppingListPageKeys.tile(name));
  final picture = find.descendant(of: tile, matching: find.byType(SvgPicture));
  expect(picture, findsOneWidget, reason: '"$name" shows one drawing.');
  return tester.widget<SvgPicture>(picture).bytesLoader;
}

void main() {
  testWidgets('E71: the sheet opens at once with the drawings of "A" while '
      'the check is still out; no name goes out, no spinner shows', (
    tester,
  ) async {
    final server = serverWithStateB();
    await startShopping(tester, [
      shoppingEntry('Olivenöl', icon: 'oel'),
    ], server: server);
    expect(server.requests, isEmpty, reason: 'setup: the start asks nothing');
    server.hold();

    await openSheetOf(tester, 'Olivenöl');

    expect(iconSheet, findsOneWidget, reason: 'The sheet did not wait.');
    expect(server.gets, hasLength(1), reason: 'The app asks for the state.');
    _expectOnlyStateChecks(server);
    expect(iconIn(iconSheet, 'oel'), findsWidgets, reason: 'Drawings of "A".');
    expect(
      iconIn(iconSheet, 'neu-ende'),
      findsNothing,
      reason: '`neu-ende` is "B".',
    );
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsNothing,
      reason: 'No spinner for the check.',
    );
    server.release();
    await settle(tester);
    await drain(tester);
  });

  testWidgets('E71: the drawings of "B" arrive while the sheet is open: '
      '`neu-ende` stands in the grid to pick, and it can be saved', (
    tester,
  ) async {
    final server = serverWithStateB();
    await startShopping(tester, [
      shoppingEntry('Olivenöl', icon: 'oel'),
    ], server: server);
    server.hold();
    await openSheetOf(tester, 'Olivenöl');

    server.release();
    await settle(tester);

    expect(
      iconIn(iconSheet, 'neu-ende'),
      findsWidgets,
      reason: '`neu-ende` is new.',
    );
    _expectOnlyStateChecks(server);
    await choose(tester, 'neu-ende');
    expect(iconSheet, findsNothing, reason: '"Fertig" closed the sheet.');
    expect(
      iconOnScreen('neu-ende'),
      findsWidgets,
      reason: '"Olivenöl" shows it.',
    );
    expect(iconOnScreen('oel'), findsNothing);
    await drain(tester);
  });

  testWidgets('E71/E75: when the drawings arrive, my pick, its frame, the '
      'header and the scroll position stay where they were', (tester) async {
    final server = serverWithStateB();
    await startShopping(tester, [
      shoppingEntry('Olivenöl', icon: 'oel'),
    ], server: server);
    server.hold();
    await openSheetOf(tester, 'Olivenöl');
    await tester.drag(sheetScrollable, const Offset(0, -150));
    await settle(tester);
    final pick = visibleTileExcept(tester, 'oel');
    await tester.tap(tileInSheet(pick));
    await settle(tester);
    final offset = scrolled(tester);
    final frame = tester.getRect(wholeTile(pick));
    expect(isFramed(tester, pick), isTrue, reason: 'setup: picked');

    server.release();
    await settle(tester);

    expect(iconIn(iconSheet, 'neu-ende'), findsWidgets, reason: 'It arrived.');
    expect(isFramed(tester, pick), isTrue, reason: 'My pick stays framed.');
    expect(isFramed(tester, 'neu-ende'), isFalse);
    expect(headerIcon(pick), findsOneWidget, reason: 'The header: my pick.');
    expect(scrolled(tester), closeTo(offset, 0.5), reason: 'No scrolling.');
    expect(tester.getRect(wholeTile(pick)), frame, reason: 'No jump.');
    await drain(tester);
  });

  testWidgets('E71: open on `oel`, scrolled; new icons arrive in front of '
      'it and at the end: every tile keeps its exact place, the new ones can '
      'be picked at the end, and the next opening has the server order and '
      'opens on the framed tile', (tester) async {
    final server = serverWithStateB();
    await startShopping(tester, [
      shoppingEntry('Olivenöl', icon: 'oel'),
    ], server: server);
    server.hold();
    await openSheetOf(tester, 'Olivenöl');
    expect(scrolled(tester), greaterThan(0), reason: 'setup: opened scrolled');
    await tester.drag(sheetScrollable, const Offset(0, -100));
    await settle(tester);
    final other = visibleTileExcept(tester, 'oel');
    final offset = scrolled(tester);
    final framed = tester.getRect(wholeTile('oel'));
    final otherRect = tester.getRect(wholeTile(other));
    expect(
      insideViewport(tester, framed),
      isTrue,
      reason: 'setup: `oel` stays visible',
    );
    final carried = carriedIcons();
    expect(gridOrder(tester), carried, reason: 'setup: the order of "A"');

    server.release();
    await settle(tester);

    expect(
      gridOrder(tester).take(carried.length),
      carried,
      reason: 'The carried icons keep their places.',
    );
    expect(
      gridOrder(tester).skip(carried.length),
      newIcons,
      reason: 'The new icons stand at the end of the grid.',
    );
    expect(tester.getRect(wholeTile('oel')), framed, reason: '`oel` stays.');
    expect(tester.getRect(wholeTile(other)), otherRect, reason: 'No shift.');
    expect(scrolled(tester), closeTo(offset, 0.5));
    expect(isFramed(tester, 'oel'), isTrue);

    await choose(tester, 'neu-vor-oel', done: false);
    expect(isFramed(tester, 'neu-vor-oel'), isTrue, reason: 'Can be picked.');
    expect(headerIcon('neu-vor-oel'), findsOneWidget);
    await tester.tap(sheetX);
    await settle(tester);
    await reopenSheet(tester);
    await settle(tester);

    expect(server.gets, hasLength(1), reason: 'No new check.');
    expect(
      gridOrder(tester),
      server.drawings.keys.toList(),
      reason: 'The next opening shows the server order.',
    );
    expect(isFramed(tester, 'oel'), isTrue, reason: 'The current is framed.');
    expect(scrolled(tester), greaterThan(0), reason: 'Opens scrolled.');
    expect(
      insideViewport(tester, tester.getRect(wholeTile('oel'))),
      isTrue,
      reason: 'It opens on the framed tile, fully visible.',
    );
    await drain(tester);
  });

  testWidgets('E71: closed and opened again in the same start after a '
      'successful check: no new check, `neu-ende` is there', (tester) async {
    final server = serverWithStateB();
    await startShopping(tester, [
      shoppingEntry('Olivenöl', icon: 'oel'),
    ], server: server);
    await openSheetOf(tester, 'Olivenöl');
    await settle(tester);
    expect(server.gets, hasLength(1), reason: 'setup: one check');
    expect(
      iconIn(iconSheet, 'neu-ende'),
      findsWidgets,
      reason: 'setup: fetched',
    );

    await tester.tap(sheetX);
    await settle(tester);
    await reopenSheet(tester);
    await settle(tester);

    expect(server.gets, hasLength(1), reason: 'One check per start.');
    expect(iconIn(iconSheet, 'neu-ende'), findsWidgets);
    _expectOnlyStateChecks(server);
    await drain(tester);
  });

  for (final fault in [
    IconServerFault.unreachable,
    IconServerFault.errorStatus,
  ]) {
    testWidgets('E71: the check fails ($fault): no message, the grid shows '
        '"A", the next opening checks again', (tester) async {
      final server = serverWithStateB()..getFault = fault;
      await startShopping(tester, [
        shoppingEntry('Olivenöl', icon: 'oel'),
      ], server: server);
      server.hold();
      await openSheetOf(tester, 'Olivenöl');
      final before = textsInSheet(tester);
      server.release();
      await settle(tester);

      expect(server.gets, hasLength(1), reason: 'The check ran.');
      expect(textsInSheet(tester), before, reason: 'No message in the sheet.');
      expect(find.byType(SnackBar), findsNothing, reason: 'No message.');
      expect(iconIn(iconSheet, 'neu-ende'), findsNothing);
      expect(isFramed(tester, 'oel'), isTrue, reason: 'The grid is "A".');

      await tester.tap(sheetX);
      await settle(tester);
      server.getFault = null;
      await reopenSheet(tester);
      await settle(tester);

      expect(server.gets.length, 2, reason: 'The next opening checks again.');
      expect(
        iconIn(iconSheet, 'neu-ende'),
        findsWidgets,
        reason: '`neu-ende` now.',
      );
      _expectOnlyStateChecks(server);
      await drain(tester);
    });
  }

  testWidgets('E71: an answer of this start named the state ("A", on the '
      'phone): opening the sheet does not check', (tester) async {
    final server = FakeItemIconServer(answers: {'Milch': 'milch'});
    await startShopping(tester, [shoppingEntry('Milch')], server: server);
    await untilShown(tester, iconOnScreen('milch'));
    await settle(tester);
    expect(server.posts, isNotEmpty, reason: 'setup: the name was asked');
    final requests = server.requests.length;

    await openSheetOf(tester, 'Milch');
    await settle(tester);

    expect(server.gets, isEmpty, reason: 'No check: the state is known.');
    expect(server.requests, hasLength(requests));
    await drain(tester);
  });

  testWidgets('E71: an answer of this start named "B" and its drawings are '
      'fetched: opening the sheet does not check again', (tester) async {
    final server = serverWithStateB(answers: {'Milch': 'milch'});
    await startShopping(tester, [shoppingEntry('Milch')], server: server);
    await untilShown(tester, iconOnScreen('milch'));
    await settle(tester);
    expect(server.gets, hasLength(1), reason: 'setup: "B" fetched once');
    final requests = server.requests.length;

    await openSheetOf(tester, 'Milch');
    await settle(tester);

    expect(server.gets, hasLength(1), reason: 'No new check.');
    expect(server.requests, hasLength(requests));
    expect(
      iconIn(iconSheet, 'neu-ende'),
      findsWidgets,
      reason: '`neu-ende` is there.',
    );
    await drain(tester);
  });

  testWidgets('E71: the start check of E53 fetched "B": opening the sheet '
      'does not check again', (tester) async {
    final server = serverWithStateB();
    await startShopping(tester, [
      shoppingEntry('Tabak', icon: 'neu-ende'),
    ], server: server);
    await untilShown(tester, iconOnScreen('neu-ende'));
    await settle(tester);
    expect(server.gets, hasLength(1), reason: 'setup: the start check');

    await openSheetOf(tester, 'Tabak');
    await settle(tester);

    expect(server.gets, hasLength(1), reason: 'No new check.');
    expect(server.posts, isEmpty);
    await drain(tester);
  });

  testWidgets('E71/G8: once "B" is fetched, an item that shows `milch` shows '
      'the new drawing also outside the sheet', (tester) async {
    final server = serverWithStateB();
    await startShopping(tester, [
      shoppingEntry('Olivenöl', icon: 'oel'),
      shoppingEntry('Milch', icon: 'milch'),
    ], server: server);
    expect(
      _pictureOf(tester, 'Milch'),
      SvgStringLoader(carriedDrawings()['milch']!),
      reason: 'setup: the carried drawing',
    );

    await openSheetOf(tester, 'Olivenöl');
    await settle(tester);
    await tester.tap(sheetX);
    await settle(tester);

    expect(
      _pictureOf(tester, 'Milch'),
      const SvgStringLoader(redrawnMilch),
      reason: 'The new drawing of `milch`.',
    );
    await drain(tester);
  });

  group('E73: the stored icon of the item is only in "B"', () {
    testWidgets('E73: when `neu-ende` arrives, it is framed and in the header; '
        'the grid does not move', (tester) async {
      final server = serverWithStateB()..hold();
      await startShopping(tester, [
        shoppingEntry('Tabak', icon: 'neu-ende'),
      ], server: server);
      await openSheetOf(tester, 'Tabak');
      expect(headerLetter('T'), findsOneWidget, reason: 'setup: the letter');
      expect(anyFramed(tester), isFalse, reason: 'setup: nothing framed');
      await tester.drag(sheetScrollable, const Offset(0, -150));
      await settle(tester);
      final offset = scrolled(tester);

      server.release();
      await settle(tester);

      expect(
        isFramed(tester, 'neu-ende'),
        isTrue,
        reason: 'The new one: framed.',
      );
      expect(headerIcon('neu-ende'), findsOneWidget, reason: 'In the header.');
      expect(headerLetter('T'), findsNothing);
      expect(scrolled(tester), closeTo(offset, 0.5), reason: 'No scrolling.');
      await drain(tester);
    });

    testWidgets('E73: I picked `tomate` before it arrived: `tomate` stays '
        'framed and in the header', (tester) async {
      final server = serverWithStateB()..hold();
      await startShopping(tester, [
        shoppingEntry('Tabak', icon: 'neu-ende'),
      ], server: server);
      await openSheetOf(tester, 'Tabak');
      await choose(tester, 'tomate', done: false);
      final offset = scrolled(tester);

      server.release();
      await settle(tester);

      expect(isFramed(tester, 'tomate'), isTrue, reason: 'My pick stays.');
      expect(isFramed(tester, 'neu-ende'), isFalse);
      expect(headerIcon('tomate'), findsOneWidget);
      expect(headerIcon('neu-ende'), findsNothing);
      expect(scrolled(tester), closeTo(offset, 0.5), reason: 'No scrolling.');
      await drain(tester);
    });
  });
}
