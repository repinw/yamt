// Shared helpers of the tests of "Icon ändern" that look at the header, the
// scroll position of the grid and the check of the drawings (core widgets G9,
// G11, E71, E73, E74, E75; #967). They use the world of icon_choice_harness.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'icon_choice_harness.dart';

/// The icons of the set the app carries, in the order of the file.
List<String> carriedIcons() => carriedDrawings().keys.toList();

/// The drawings of the set the app carries: icon name to SVG text.
Map<String, String> carriedDrawings() {
  final json = jsonDecode(
    File('assets/item_icons/item_icons.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  return {
    for (final entry in (json['icons'] as Map<String, dynamic>).entries)
      entry.key: (entry.value as Map<String, dynamic>)['svg'] as String,
  };
}

/// A drawing of `milch` that differs from the carried one.
const redrawnMilch =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"> '
    '<rect x="4" y="4" width="16" height="16" fill="#123456"/></svg>';

/// Icons that no carried set holds, which state "B" adds: `neu-vorn` in front
/// of the visible part (place 38), `neu-vor-oel` directly before `oel`, and
/// `neu-ende` at the end.
const newIcons = ['neu-vorn', 'neu-vor-oel', 'neu-ende'];

/// A server whose state "B" holds the carried set, with `milch` drawn again
/// and the [newIcons] inserted: the first at place 38, the second directly
/// before `oel`, the last at the end.
FakeItemIconServer serverWithStateB({Map<String, String?>? answers}) {
  final server = FakeItemIconServer(pictures: 'state-b', answers: answers);
  final order = carriedDrawings().entries.toList();
  MapEntry<String, String> drawn(String name) =>
      MapEntry(name, FakeItemIconServer.drawingOf(name));
  order.insert(38, drawn(newIcons[0]));
  order.insert(
    order.indexWhere((entry) => entry.key == 'oel'),
    drawn(newIcons[1]),
  );
  order.add(drawn(newIcons[2]));
  for (final entry in order) {
    server.drawings[entry.key] = entry.key == 'milch'
        ? redrawnMilch
        : entry.value;
  }
  return server;
}

/// The icons of the grid in the order they stand there (row by row).
List<String> gridOrder(WidgetTester tester) {
  final tiles =
      <(String, Offset)>[
        for (final element in anyIconIn(
          find.descendant(of: iconSheet, matching: find.byType(GridView)),
        ).evaluate())
          (
            (element.widget.key! as ValueKey<String>).value.substring(
              'item-icon-'.length,
            ),
            tester.getTopLeft(find.byWidget(element.widget)),
          ),
      ]..sort((a, b) {
        final byRow = a.$2.dy.compareTo(b.$2.dy);
        return byRow != 0 ? byRow : a.$2.dx.compareTo(b.$2.dx);
      });
  return [for (final (name, _) in tiles) name];
}

/// Starts a phone on the shopping list with [entries], on a screen of
/// [phone] dp (360 x 800 by default), so that the grid is longer than the
/// sheet.
Future<IconWorld> startShopping(
  WidgetTester tester,
  List<ShoppingListItem> entries, {
  FakeItemIconServer? server,
  Size phone = const Size(360, 800),
}) async {
  final world = await IconWorld.open(tester, server: server);
  await world.seed(tester, shopping: entries);
  await world.start(tester);
  tester.view
    ..physicalSize = Size(phone.width * 2, phone.height * 2)
    ..devicePixelRatio = 2;
  await settle(tester);
  return world;
}

/// Opens the details of the entry [name] and then "Icon ändern".
Future<void> openSheetOf(WidgetTester tester, String name) async {
  final tile = find.byKey(ShoppingListPageKeys.tile(name));
  expect(tile, findsOneWidget, reason: 'The entry "$name" is on the list.');
  await tester.longPress(tile);
  await settle(tester);
  expect(find.byType(BottomSheet), findsOneWidget, reason: 'Details (K9).');
  await reopenSheet(tester);
}

/// Taps the picture of the details sheet that is open, and waits for the
/// sheet "Icon ändern".
Future<void> reopenSheet(WidgetTester tester) async {
  expect(changePicture, findsOneWidget, reason: 'The details: "Icon ändern".');
  await tester.tap(changePicture);
  await settle(tester);
  expect(find.text('Welches Icon passt?'), findsOneWidget, reason: 'Opened.');
}

/// Waits (in real time) until [finder] finds something, at most 15 rounds.
Future<void> untilShown(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 15 && finder.evaluate().isEmpty; i++) {
    await settle(tester);
  }
  expect(finder, findsWidgets, reason: 'It shows after a while.');
}

/// The X of the sheet.
Finder get sheetX => find.descendant(
  of: iconSheet,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Icon &&
        (widget.icon == Icons.close || widget.icon == Icons.close_rounded),
  ),
);

/// The area in which the grid scrolls.
Finder get sheetScroll =>
    find.descendant(of: iconSheet, matching: find.byKey(AppSheet.scrollKey));

/// The scrollable of the sheet.
Finder get sheetScrollable =>
    find.descendant(of: iconSheet, matching: find.byType(Scrollable)).first;

/// How far the grid is scrolled, in dp.
double scrolled(WidgetTester tester) =>
    tester.state<ScrollableState>(sheetScrollable).position.pixels;

/// The picture in the header of the sheet (the first one in the sheet).
Finder get headerPicture =>
    find.descendant(of: iconSheet, matching: find.byType(AppItemPicture)).first;

/// The drawn [icon] in the header of the sheet.
Finder headerIcon(String icon) => find.descendant(
  of: headerPicture,
  matching: find.byKey(AppItemPicture.iconKey(icon)),
);

/// The letter [letter] in the header of the sheet.
Finder headerLetter(String letter) => letterIn(headerPicture, letter);

/// The whole tile (with its frame) of [icon] in the grid.
Finder wholeTile(String icon) => find
    .ancestor(of: tileInSheet(icon), matching: find.byType(AppInkWell))
    .first;

/// Whether [rect] stands fully inside the area in which the grid scrolls.
bool insideViewport(WidgetTester tester, Rect rect) {
  final view = tester.getRect(sheetScroll);
  return rect.top >= view.top - 0.5 && rect.bottom <= view.bottom + 0.5;
}

/// The name of a tile that stands fully visible now and is not [except].
String visibleTileExcept(WidgetTester tester, String except) {
  final tiles = find.descendant(
    of: find.descendant(of: iconSheet, matching: find.byType(GridView)),
    matching: find.byType(AppItemPicture),
  );
  for (final element in tiles.evaluate()) {
    final inner = find.descendant(
      of: find.byWidget(element.widget),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith('item-icon-'),
      ),
    );
    if (inner.evaluate().isEmpty) continue;
    final name = (inner.evaluate().first.widget.key! as ValueKey<String>).value
        .substring('item-icon-'.length);
    if (name == except) continue;
    if (insideViewport(tester, tester.getRect(find.byWidget(element.widget)))) {
      return name;
    }
  }
  throw TestFailure('No other tile stands fully visible in the grid.');
}
