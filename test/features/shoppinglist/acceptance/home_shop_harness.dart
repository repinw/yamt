// Harness of the page "Zuhause" / "Im Laden" (issue #1068, K100 and on).
// `acceptance_harness.dart` exports it, so a test imports only that file.
//
// Every key is a plain string of the contract
// `1068-schluessel.md`, so the tests compile before the page is built.
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';

import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';

/// The widget with the key [name], a plain string key of the contract.
Finder keyed(String name) => find.byKey(Key(name));

/// An entry as it is stored, as a JSON map. A time, the recipes and the stock
/// link stand in it only when given: an entry from before the update has no
/// `added_at`, `done_at` or `recipes`.
Map<String, dynamic> storedEntry(
  String name, {
  String? id,
  String? brand,
  String? note,
  int quantity = 1,
  bool isDone = false,
  bool isFavorite = false,
  bool isArchived = false,
  ShoppingPlannedMeal? plannedFor,
  DateTime? addedAt,
  DateTime? doneAt,
  List<String>? recipes,
  int repeatEveryDays = 0,
  int repeatQuantity = 1,
  DateTime? nextDueDate,
  String? stockItemId,
  String? imageUrl,
}) => {
  'id': id ?? name,
  'name': name,
  'brand': brand,
  'note': note,
  'planned_for': shoppingPlannedMealToJson(plannedFor),
  'inventory_item_id': stockItemId,
  'image_url': imageUrl,
  'sources': <String>[],
  'normalized_name': name.toLowerCase(),
  'normalized_brand': (brand ?? '').toLowerCase(),
  'quantity': quantity,
  'estimated_unit_price': 0.0,
  'is_favorite': isFavorite,
  'is_archived': isArchived,
  'is_done': isDone,
  'repeat_every_days': repeatEveryDays,
  'repeat_quantity': repeatQuantity,
  'next_due_date': nextDueDate?.toIso8601String(),
  'added_at': ?addedAt?.toIso8601String(),
  'done_at': ?doneAt?.toIso8601String(),
  'recipes': ?recipes,
};

/// Opens the shopping list page with the entries [stored] (JSON maps, see
/// [storedEntry]) on a phone [width] dp wide, in German, with the theme and
/// the font of the app. The time stands at [now] (a test moves it with
/// `app.clock.advance`). Call `loadAppFonts` in `setUpAll` of the file.
Future<ShoppingAcceptance> pumpListPage(
  WidgetTester tester, {
  List<Map<String, dynamic>> stored = const [],
  double width = 390,
  double height = 844,
  double textScale = 1,
  DateTime? now,
  int members = 1,
  List<Override> overrides = const [],
}) => pumpShoppingPage(
  tester,
  items: [for (final json in stored) ShoppingListItem.fromJson(json)],
  members: members,
  phone: Size(width, height),
  textScale: textScale,
  clock: AcceptanceClock(now ?? acceptanceNow),
  appTheme: true,
  overrides: overrides,
);

// ---------------------------------------------------------------- the state

/// Switches to "Im Laden".
Future<void> showShop(WidgetTester tester) async {
  expect(
    keyed('shopping_list_state_shop'),
    findsOneWidget,
    reason: 'the switch has the side "Im Laden"',
  );
  await tapAndSettle(tester, keyed('shopping_list_state_shop'));
}

/// Switches back to "Zuhause".
Future<void> showHome(WidgetTester tester) async {
  expect(
    keyed('shopping_list_state_home'),
    findsOneWidget,
    reason: 'the switch has the side "Zuhause"',
  );
  await tapAndSettle(tester, keyed('shopping_list_state_home'));
}

/// The text of "N offen" under the title.
String? titleCount(WidgetTester tester) {
  final finder = keyed('shopping_list_title_count');
  if (finder.evaluate().isEmpty) return null;
  return plainWords(
    _plain(
      tester.renderObject<RenderParagraph>(
        find.descendant(of: finder, matching: find.byType(RichText)).first,
      ),
    ),
  );
}

String _plain(RenderParagraph render) => render.text.toPlainText();

// ----------------------------------------------------------- entries, order

/// The tile on "Zuhause" of the entry [name].
Finder homeTile(String name) => keyed('shopping_list_tile_$name');

/// The row "Im Laden" of the entry [name].
Finder shopRow(String name) => keyed('shopping_list_row_$name');

/// The circle of the row [name].
Finder rowCheck(String name) => keyed('shopping_list_row_check_$name');

/// The tile [name] in the tray.
Finder trayTile(String name) => keyed('shopping_list_tray_tile_$name');

List<String> _namesByKey(
  WidgetTester tester, {
  required Finder area,
  required String prefix,
  String? notPrefix,
}) {
  final found = find.descendant(
    of: area,
    matching: find.byWidgetPredicate((widget) {
      final key = widget.key;
      if (key is! ValueKey<String>) return false;
      if (!key.value.startsWith(prefix)) return false;
      return notPrefix == null || !key.value.startsWith(notPrefix);
    }),
  );
  final byName = <String, Offset>{};
  for (final element in found.evaluate()) {
    final name = (element.widget.key! as ValueKey<String>).value.substring(
      prefix.length,
    );
    byName.putIfAbsent(
      name,
      () => tester.getTopLeft(find.byElementPredicate((e) => e == element)),
    );
  }
  final names = byName.keys.toList()
    ..sort((a, b) {
      final rowA = (byName[a]!.dy / 4).round();
      final rowB = (byName[b]!.dy / 4).round();
      return rowA != rowB
          ? rowA.compareTo(rowB)
          : byName[a]!.dx.compareTo(byName[b]!.dx);
    });
  return names;
}

/// The names of the open entries on "Zuhause", in reading order (rows from
/// top to bottom, inside a row from left to right).
List<String> homeNames(WidgetTester tester) => _namesByKey(
  tester,
  area: keyed('shopping_list_home_list'),
  prefix: 'shopping_list_tile_',
);

/// The names of the open entries "Im Laden", from top to bottom.
List<String> shopNames(WidgetTester tester) => _namesByKey(
  tester,
  area: keyed('shopping_list_shop_list'),
  prefix: 'shopping_list_row_',
  notPrefix: 'shopping_list_row_check_',
);

/// The names of the tiles of the tray, in reading order.
List<String> trayNames(WidgetTester tester) => _namesByKey(
  tester,
  area: keyed('shopping_list_tray_tiles'),
  prefix: 'shopping_list_tray_tile_',
);

/// Opens the details sheet of the entry [name] with a tap on its tile.
Future<void> openEntrySheet(WidgetTester tester, String name) async {
  expect(homeTile(name), findsOneWidget, reason: 'a tile "$name" on Zuhause');
  await tapAndSettle(tester, homeTile(name));
  expect(
    find.byType(BottomSheet),
    findsOneWidget,
    reason: 'a tap on the tile "$name" opens its details sheet',
  );
}

/// Ticks off the row [name] "Im Laden" and lets the row go.
Future<void> tickOff(WidgetTester tester, String name) async {
  expect(shopRow(name), findsOneWidget, reason: 'a row "$name" Im Laden');
  await tapAndSettle(tester, shopRow(name));
}

// ----------------------------------------------------------------- the tray

/// The three words of the tray.
enum TrayWord {
  recent('shopping_list_tray_recent'),
  favorites('shopping_list_tray_favorites'),
  stock('shopping_list_tray_stock');

  new(this.key);
  final String key;
}

/// Types [text] into the input of the tray.
Future<void> typeInTray(WidgetTester tester, String text) async {
  expect(
    keyed('shopping_list_tray_input'),
    findsOneWidget,
    reason: 'the tray has its input',
  );
  await tester.enterText(keyed('shopping_list_tray_input'), text);
  await settle(tester);
}

/// Presses OK on the keyboard.
Future<void> pressOkInTray(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await settle(tester);
}

/// Types [text] into the tray and presses OK.
Future<void> addInTray(WidgetTester tester, String text) async {
  await typeInTray(tester, text);
  await pressOkInTray(tester);
}

/// Picks one of the three words of the tray.
Future<void> pickTrayWord(WidgetTester tester, TrayWord word) async {
  expect(keyed(word.key), findsOneWidget, reason: 'the word ${word.name}');
  await tapAndSettle(tester, keyed(word.key));
}

/// Pulls the handle of the tray by [dy] dp (down is positive).
Future<void> pullHandle(WidgetTester tester, double dy) async {
  expect(keyed('shopping_list_tray_handle'), findsOneWidget);
  await tester.drag(keyed('shopping_list_tray_handle'), Offset(0, dy));
  await settle(tester);
}

/// Taps the handle of the tray.
Future<void> tapHandle(WidgetTester tester) =>
    tapAndSettle(tester, keyed('shopping_list_tray_handle'));

/// Opens the keyboard by [height] dp, as the phone does, and lets the page
/// move. A value of 0 closes it.
Future<void> setKeyboardInset(WidgetTester tester, double height) async {
  tester.view.viewInsets = FakeViewPadding(bottom: height);
  addTearDown(tester.view.resetViewInsets);
  await settle(tester);
}

// ------------------------------------------------------------ texts of parts

/// The words of every paragraph inside [of], top to bottom (left to right in
/// one line), with no-break spaces read as spaces and soft hyphens dropped.
List<String> paragraphTexts(WidgetTester tester, Finder of) {
  final paragraphs = find.descendant(of: of, matching: find.byType(RichText));
  final found = <(Offset, String)>[];
  for (final element in paragraphs.evaluate()) {
    final render = element.renderObject;
    if (render is! RenderParagraph) continue;
    final words = plainWords(_plain(render)).replaceAll('\u00AD', '');
    if (words.trim().isEmpty || isIconGlyph(words)) continue;
    found.add((render.localToGlobal(Offset.zero), words));
  }
  found.sort((a, b) {
    final byRow = (a.$1.dy / 2).round().compareTo((b.$1.dy / 2).round());
    return byRow != 0 ? byRow : a.$1.dx.compareTo(b.$1.dx);
  });
  return [for (final (_, words) in found) words];
}

String _norm(String text) =>
    plainWords(text).replaceAll(RegExp('[\u00AD\\-\\n…\\s]'), '').toLowerCase();

/// Whether [text] is only the glyph of an icon (a private use character of
/// the icon font), which is no text the reader sees.
bool isIconGlyph(String text) =>
    text.isNotEmpty &&
    text.runes.every(
      (rune) =>
          (rune >= 0xE000 && rune <= 0xF8FF) ||
          (rune >= 0xF0000 && rune <= 0x10FFFD),
    );

/// Whether [text] is the name [name], a broken or cut part of it, or its
/// first letter (the stand-in): what a tile shows besides amount and notes.
bool isNameText(String text, String name) {
  final part = _norm(text);
  return part.isNotEmpty && _norm(name).startsWith(part);
}

/// The paragraph inside [container] that holds the name [name], also when the
/// name is broken or cut (a prefix of the name, at least two letters).
Finder nameParagraph(Finder container, String name) {
  final whole = _norm(name);
  return find
      .descendant(
        of: container,
        matching: find.byWidgetPredicate((widget) {
          if (widget is! RichText) return false;
          final text = _norm(widget.text.toPlainText());
          return text.length >= 2 && whole.startsWith(text);
        }, description: 'the paragraph of the name "$name"'),
      )
      .first;
}

/// What the paragraph [paragraph] paints, line by line: a break at a soft
/// hyphen shows as "-", and a text cut by the paragraph ends in "…".
List<String> paintedLines(WidgetTester tester, Finder paragraph) {
  final render = tester.renderObject<RenderParagraph>(paragraph);
  final painter = _painterOf(render);
  final text = render.text.toPlainText();
  final lines = <String>[];
  var offset = 0;
  while (offset < text.length) {
    final range = painter.getLineBoundary(TextPosition(offset: offset));
    final end = range.end > offset ? range.end : offset + 1;
    var line = text.substring(offset, end).trimRight();
    if (line.endsWith('\u00AD')) {
      line = '${line.substring(0, line.length - 1)}-';
    }
    lines.add(line.replaceAll('\u00AD', ''));
    offset = end;
  }
  if (painter.didExceedMaxLines && lines.isNotEmpty) {
    if (!lines.last.endsWith('…')) lines[lines.length - 1] = '${lines.last}…';
  }
  painter.dispose();
  return lines;
}

/// A painter that lays the text of [render] out as the paragraph does.
TextPainter _painterOf(RenderParagraph render) => TextPainter(
  text: render.text,
  textAlign: render.textAlign,
  textDirection: render.textDirection,
  textScaler: render.textScaler,
  maxLines: render.maxLines,
  ellipsis: render.overflow == TextOverflow.ellipsis ? '…' : null,
  locale: render.locale,
  strutStyle: render.strutStyle,
  textWidthBasis: render.textWidthBasis,
  textHeightBehavior: render.textHeightBehavior,
)..layout(maxWidth: render.constraints.maxWidth);

/// How many lines the paragraph [paragraph] paints.
int paintedLineCount(WidgetTester tester, Finder paragraph) {
  final painter = _painterOf(tester.renderObject<RenderParagraph>(paragraph));
  final count = painter.computeLineMetrics().length;
  painter.dispose();
  return count;
}

/// The vertical span of the paragraph [paragraph].
({double top, double bottom, double left, double right}) boxOf(
  WidgetTester tester,
  Finder paragraph,
) {
  final rect = tester.getRect(paragraph);
  return (
    top: rect.top,
    bottom: rect.bottom,
    left: rect.left,
    right: rect.right,
  );
}

/// Sets the width of the phone to [width] dp and lets the page lay out again.
Future<void> setPhoneWidth(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, tester.view.physicalSize.height);
  await settle(tester);
}

/// Whether a sheet is open.
bool get sheetIsOpen => find.byType(BottomSheet).evaluate().isNotEmpty;

/// Finder of the open details sheet.
Finder get openSheet => find.byType(BottomSheet);
