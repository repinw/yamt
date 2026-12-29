// The handles and the shared checks of the head of the head pages (#1062,
// inventory K115, K125 to K138, diary AM5). One head sits on six kinds of
// pages; the checks here run on every one of them, so the tests do not copy
// them. Expectations come from the criteria, never from the code.
//
// The builder puts exactly these keys into the app. Where a key holds a
// `Text` the test reads it; where it holds a box the test reads the first
// `Text` inside it.
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_table.dart';

import 'eat_dock_handles.dart';

/// The head that scrolls with the page: the picture with its strip, the
/// name, the small line and the three macros (K125, K128). Changed
/// 2026-12-25: it no longer stays in place. The top row is NOT inside it;
/// [eatHeadTopRowKey] stands outside [eatPageScrollKey] and is the only part
/// that stays; everything else of the head lies inside [eatPageScrollKey]
/// and moves with the table (K128). K129 is retired.
const eatHeadKey = Key('eat_head');

/// The top row: close button, pill, "Planen" (K126).
const eatHeadTopRowKey = Key('eat_head_top_row');

/// The piece on the left: the picture and, right below it, the kcal strip
/// (K125, K127). 112 dp wide at text size 1.0.
const eatHeadPictureKey = Key('eat_head_picture');

/// The picture inside the piece: 88 dp high above the strip, 112 dp high
/// (a square) where there is no strip (K125).
const eatHeadImageKey = Key('eat_head_image');

/// The kcal strip under the head picture, for example "170 kcal" (K127): the
/// shared bar [AppKcalPicture.barKey] inside the head piece. It finds nothing
/// when the kcal are unknown or at large text; the kcal then stand in the
/// first macro row, [eatHeadBrennwertKey].
Finder get eatHeadStrip => find.descendant(
  of: find.byKey(eatHeadPictureKey),
  matching: find.byKey(AppKcalPicture.barKey),
);

/// The text in a strip [finder], spaces normalised.
String stripText(WidgetTester tester, Finder finder) =>
    plainOf(stripTextWidget(tester, finder));

/// How many lines the text in a strip [finder] has, and whether it overflows:
/// it is read from the paragraph of the `Text` below the bar, not the bar.
({int lines, bool overflows}) stripLines(WidgetTester tester, Finder finder) {
  final text = find.descendant(of: finder, matching: find.byType(Text)).first;
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: text, matching: find.byType(RichText)).first,
  );
  final length = paragraph.text.toPlainText().length;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: length),
  );
  return (
    lines: {for (final box in boxes) box.top.round()}.length,
    overflows: paragraph.didExceedMaxLines,
  );
}

/// The `Text` in a strip [finder].
Text stripTextWidget(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget, reason: 'the kcal strip');
  final inner = find.descendant(of: finder, matching: find.byType(Text));
  expect(inner, findsWidgets, reason: 'the strip holds a text');
  return tester.widget<Text>(inner.first);
}

/// The first row of the macros in rows (text size 1.6 and more): the `Text`
/// "Brennwert 170 kcal" above "Fett" (K127, K131).
const eatHeadBrennwertKey = Key('eat_head_brennwert');

/// The name, one `Text` with every word of the name (K58, K125).
const eatHeadNameKey = Key('eat_head_name');

/// The small line under the name, one `Text` (K130).
const eatHeadLineKey = Key('eat_head_line');

/// The three macros together (K127).
const eatHeadMacrosKey = Key('eat_head_macros');

/// The soft fade, 24 dp high, at the bottom edge of the scrolling part,
/// directly above the dock (K128).
const eatPageScrollFadeKey = Key('eat_page_scroll_fade');

/// The tile number [index] (from 0, in reading order) inside the picture when
/// the picture shows several foods (K133).
Key eatHeadTileKey(int index) => Key('eat_head_picture_tile_$index');

/// The marker inside a picture or a tile that says what it shows: `'photo'`,
/// `'icon'` or `'letter'`. It follows the data of the food (it has a photo,
/// it has a drawn icon, it has neither), not whether the photo has loaded.
Key eatPictureKindKey(String kind) => Key('eat_picture_kind_$kind');

/// The macro cells: `'fat'`, `'carbs'`, `'protein'`.
Key eatHeadMacroKey(String macro) => Key('eat_head_macro_$macro');

/// The `Text` with the value of the macro, for example "7,4 g" or "–".
Key eatHeadMacroValueKey(String macro) => Key('eat_head_macro_value_$macro');

/// The `Text` with the word of the macro ("Fett", "Kohlenhydrate", "Eiweiß").
Key eatHeadMacroWordKey(String macro) => Key('eat_head_macro_word_$macro');

/// The framed list "Zutaten" of list A (K134, K135).
const eatIngredientListKey = Key('ingredient_list');

/// The row of the food [id] (the id of the Vorrat item) in list A.
Key eatIngredientRowKey(String id) => Key('ingredient_row_$id');

/// The picture piece of the row, 40 dp wide: the picture and the kcal strip.
Key eatIngredientPictureKey(String id) => Key('ingredient_picture_$id');

/// The `Text` with the name of the row.
Key eatIngredientNameKey(String id) => Key('ingredient_name_$id');

/// The picture inside the piece of the row: 36 dp high, as wide as the
/// piece (K134); the whole piece when the row has no strip.
Key eatIngredientImageKey(String id) => Key('ingredient_image_$id');

/// A column of line 2 of the row: a `Text.rich` "F 1,2", "KH 36" or "E 19"
/// whose first span (the letter) is grey and whose second span (the number)
/// has the colour of fat, carbs or protein. [macro] is `'fat'`, `'carbs'` or
/// `'protein'`.
Key eatIngredientMacroKey(String id, String macro) =>
    Key('ingredient_macro_${macro}_$id');

/// The kcal strip of the row ("252 kcal"), 18 dp high: the shared bar inside
/// the row's piece. It finds nothing when the kcal are unknown.
Finder eatIngredientStrip(String id) => find.descendant(
  of: find.byKey(eatIngredientPictureKey(id)),
  matching: find.byKey(AppKcalPicture.barKey),
);

/// The `Text` with the amount ("240 g") of the row; tappable on Kombinieren.
Key eatIngredientAmountKey(String id) => Key('ingredient_amount_$id');

/// The text field that opens under a tapped amount (Kombinieren only).
Key eatIngredientAmountFieldKey(String id) =>
    Key('ingredient_amount_field_$id');

/// The X of the row.
Key eatIngredientRemoveKey(String id) => Key('ingredient_remove_$id');

/// The link "+ Lebensmittel hinzufügen" of Kombinieren.
const eatIngredientAddKey = Key('ingredient_add');

/// The three macros with the word the table uses.
const macroWords = <String, String>{
  'fat': 'Fett',
  'carbs': 'Kohlenhydrate',
  'protein': 'Eiweiß',
};

/// The `Text` behind [key]: the widget itself or the first `Text` in it.
Text textAt(WidgetTester tester, Key key) {
  final finder = find.byKey(key);
  expect(finder, findsOneWidget, reason: 'the page has $key');
  final widget = tester.widget(finder);
  if (widget is Text) return widget;
  final inner = find.descendant(of: finder, matching: find.byType(Text));
  expect(inner, findsWidgets, reason: '$key holds a text');
  return tester.widget<Text>(inner.first);
}

/// The text of [key], spaces normalised.
String textOf(WidgetTester tester, Key key) => plainOf(textAt(tester, key));

/// What the row "Brennwert" of the head reads: its word and its value are two
/// texts, the word left, the value right (K131); joined here with a space.
String brennwertText(WidgetTester tester) {
  final texts = find.descendant(
    of: find.byKey(eatHeadBrennwertKey),
    matching: find.byType(Text),
  );
  expect(texts, findsNWidgets(2), reason: 'the word and the value');
  final parts = [
    for (final element in texts.evaluate())
      (
        left: tester.getTopLeft(find.byWidget(element.widget)).dx,
        text: plainOf(element.widget as Text),
      ),
  ]..sort((a, b) => a.left.compareTo(b.left));
  return parts.map((part) => part.text).join(' ');
}

/// The rows of the nutrition table on screen, by label. Empty when the page
/// has no table.
Map<String, NutritionFactsRow> tableRows(WidgetTester tester) {
  final tables = find.byType(EatLabelTable);
  if (tables.evaluate().isEmpty) return const {};
  final table = tester.widget<EatLabelTable>(tables.first);
  return {for (final row in table.rows) row.label: row};
}

/// What the head shows for [macro]: value and word.
({String value, String word}) headMacro(WidgetTester tester, String macro) => (
  value: textOf(tester, eatHeadMacroValueKey(macro)),
  word: textOf(tester, eatHeadMacroWordKey(macro)),
);

/// K127: the three macros of the head are the right column of the table, at
/// this moment. A row that the table does not have shows "–". Fat, carbs and
/// protein stand in this order, left to right or top to bottom.
void expectMacrosFollowTable(WidgetTester tester, {String reason = ''}) {
  final rows = tableRows(tester);
  for (final entry in macroWords.entries) {
    final shown = headMacro(tester, entry.key);
    final row = rows[entry.value];
    expect(
      shown.value,
      row == null ? '–' : norm(row.eaten),
      reason: "${entry.value} in the head is the table's value $reason",
    );
    expect(shown.word, entry.value);
    final color = textAt(tester, eatHeadMacroValueKey(entry.key)).style?.color;
    if (row?.accent != null) {
      expect(
        color,
        row!.accent,
        reason: '${entry.value} has the colour of its table row',
      );
    }
  }
  final fat = tester.getRect(find.byKey(eatHeadMacroKey('fat')));
  final carbs = tester.getRect(find.byKey(eatHeadMacroKey('carbs')));
  final protein = tester.getRect(find.byKey(eatHeadMacroKey('protein')));
  final inOrder =
      (fat.top < carbs.top - 1 && carbs.top < protein.top - 1) ||
      (fat.left < carbs.left && carbs.left < protein.left);
  expect(inOrder, isTrue, reason: 'Fett, Kohlenhydrate, Eiweiß in this order');
}

/// The kcal of the table's Brennwert row (its right column, the second line
/// "170 kcal"), or null when the table has no such row.
String? tableKcal(WidgetTester tester) {
  final rows = tableRows(tester);
  final row = rows.entries
      .where((entry) => entry.key.toLowerCase().contains('brennwert'))
      .map((entry) => entry.value)
      .firstOrNull;
  if (row == null) return null;
  final lines = row.eaten.split('\n').map(norm).toList();
  return lines.firstWhere((l) => l.endsWith('kcal'), orElse: () => '');
}

/// K127: the kcal in the head are those of the table's Brennwert row. At
/// small text the strip under the picture, at large text the row "Brennwert".
void expectKcalFollowTable(WidgetTester tester) {
  final kcal = tableKcal(tester);
  if (kcal == null) {
    expect(eatHeadStrip, findsNothing, reason: 'no strip');
    return;
  }
  final strip = eatHeadStrip;
  if (kcal.isEmpty) {
    // Unknown kcal: no strip and no "– kcal"; at large text the row says "–".
    expect(strip, findsNothing, reason: 'unknown kcal: no strip');
    expect(find.textContaining('– kcal'), findsNothing);
    if (find.byKey(eatHeadBrennwertKey).evaluate().isNotEmpty) {
      expect(brennwertText(tester), 'Brennwert –');
    }
  } else if (strip.evaluate().isNotEmpty) {
    expect(stripText(tester, eatHeadStrip), kcal);
  } else {
    expect(brennwertText(tester), 'Brennwert $kcal');
  }
}

/// How the three macros stand: `'columns'` (side by side, value over word) or
/// `'rows'` (one under the other, word left, value right).
String macroArrangement(WidgetTester tester) {
  final fat = tester.getRect(find.byKey(eatHeadMacroKey('fat')));
  final carbs = tester.getRect(find.byKey(eatHeadMacroKey('carbs')));
  return (fat.top - carbs.top).abs() < 2 ? 'columns' : 'rows';
}

/// The picture piece of the head, as a rect.
Rect headPictureRect(WidgetTester tester) =>
    tester.getRect(find.byKey(eatHeadPictureKey));

/// The shared check of the head (K115, K125, K126), run on every head page
/// by every file. Positions by relation; a size only where a criterion gives
/// a number: 112 wide for the picture piece, 20 and 14 for the gaps, 26 for a
/// name (all at text size 1.0). The height of the picture is not tested (the
/// kcal strip takes part of it).
///
/// [name] is the whole name, [line] the small line (null: not checked).
void expectHead(
  WidgetTester tester, {
  required String name,
  String? line,
  double? nameSize,
}) {
  expect(find.byKey(eatHeadKey), findsOneWidget, reason: 'the page has a head');
  expect(textOf(tester, eatHeadNameKey), name, reason: 'every word');
  final top = tester.getRect(find.byKey(eatHeadTopRowKey));
  final picture = headPictureRect(tester);
  final nameBox = tester.getRect(find.byKey(eatHeadNameKey));
  final macros = tester.getRect(find.byKey(eatHeadMacrosKey));
  final screenWidth =
      tester.view.physicalSize.width / tester.view.devicePixelRatio;
  final textScale = tester.platformDispatcher.textScaleFactor;

  final hasStrip = eatHeadStrip.evaluate().isNotEmpty;
  final headImage = tester.getRect(find.byKey(eatHeadImageKey));
  if (!hasStrip) {
    // No strip (unknown kcal, large text): the picture takes the strip's room.
    expect(headImage.width, closeTo(112, 1));
    expect(headImage.height, closeTo(116, 1), reason: '112 x 116, no strip');
  }
  if (textScale == 1.0) {
    final image = headImage;
    expect(image.width, closeTo(112, 1));
    if (hasStrip) {
      final strip = tester.getRect(eatHeadStrip);
      expect(image.height, closeTo(88, 1), reason: 'the picture is 88 high');
      expect(strip.height, closeTo(28, 1), reason: 'the strip is 28 high');
      expect(strip.width, closeTo(112, 1));
      expect(strip.top, closeTo(image.bottom, 1), reason: 'right below');
    }
    expect(picture.width, closeTo(112, 1), reason: '112 dp wide');
    expect(picture.left, closeTo(20, 1), reason: '20 dp from the left edge');
    expect(nameBox.left - picture.right, closeTo(14, 1), reason: '14 dp gap');
  }
  expect(
    picture.right,
    lessThan(screenWidth / 2),
    reason: 'the picture stands on the left, not in a corner',
  );
  expect(picture.right, lessThanOrEqualTo(nameBox.left + 1));
  expect(
    picture.top,
    greaterThanOrEqualTo(top.bottom - 1),
    reason: 'the picture lies wholly below the top row',
  );
  expect(nameBox.top, greaterThanOrEqualTo(top.bottom - 1));
  if (nameSize != null && textScale == 1.0) {
    expect(textAt(tester, eatHeadNameKey).style?.fontSize, nameSize);
  }
  if (line != null) {
    expect(textOf(tester, eatHeadLineKey), line);
    expect(
      tester.getTopLeft(find.byKey(eatHeadLineKey)).dy,
      greaterThanOrEqualTo(nameBox.bottom - 1),
      reason: 'the small line stands under the name',
    );
  }
  expect(
    macros.top,
    greaterThanOrEqualTo(picture.bottom - 1),
    reason: 'the macros stand under the picture',
  );
  expect(macros.top, greaterThanOrEqualTo(nameBox.bottom - 1));
  for (final key in [
    'eat_page_when_text',
    'eat_page_when_button',
    'eat_page_plan_button',
  ]) {
    final finder = find.byKey(Key(key));
    if (finder.evaluate().isEmpty) continue;
    final rect = tester.getRect(finder);
    expect(rect.overlaps(picture), isFalse, reason: '$key over the picture');
    expect(rect.overlaps(nameBox), isFalse, reason: '$key over the name');
  }
  final plan = find.byKey(const Key('eat_page_plan_button'));
  if (plan.evaluate().isNotEmpty) {
    expect(
      find.descendant(of: plan, matching: find.byType(Icon)),
      findsNothing,
      reason: '"Planen" is the word alone, without the calendar icon',
    );
  }
  expect(tester.takeException(), isNull);
}

/// The top row reads, from the left, the close button, then the button of
/// the day and meal, then "Planen" (K126), as far as the page has them.
void expectTopRowOrder(WidgetTester tester) {
  final close = find.descendant(
    of: find.byKey(eatHeadTopRowKey),
    matching: find.byIcon(Icons.close_rounded),
  );
  expect(close, findsOneWidget);
  final pill = find.byKey(const Key('eat_page_when_button'));
  final plan = find.byKey(const Key('eat_page_plan_button'));
  if (pill.evaluate().isNotEmpty) {
    expect(
      tester.getCenter(close).dx,
      lessThan(tester.getCenter(pill).dx),
      reason: 'close, then the button',
    );
  }
  if (pill.evaluate().isNotEmpty && plan.evaluate().isNotEmpty) {
    final pillRect = tester.getRect(pill);
    final planRect = tester.getRect(plan);
    // Beside each other, or "Planen" has moved under the pill (K59).
    expect(
      pillRect.center.dx < planRect.center.dx ||
          planRect.top >= pillRect.bottom - 1,
      isTrue,
    );
  }
}

/// Drags the scrolling part of the page up by [dy] and lets it settle.
Future<void> scrollPart(WidgetTester tester, double dy) async {
  await tester.drag(find.byKey(eatPageScrollKey), Offset(0, -dy));
  await dockSettle(tester);
}

/// The colour of the span of [text] that contains [part], or null.
Color? spanColor(Text text, String part) {
  Color? found;
  text.textSpan?.visitChildren((span) {
    if (span is TextSpan && (span.text ?? '').contains(part)) {
      found = span.style?.color ?? found;
    }
    return true;
  });
  return found;
}

// ---- K150, K151: the page follows the keyboard (changed 2026-12-25) --------

/// How high the keyboard of the tests is.
const keyboardHeight = 300.0;

/// Lets the keyboard rise: the view insets go up. Tests set the focus first
/// (the page is open ready, or a field was tapped) and call this next, as a
/// phone does.
Future<void> raiseKeyboard(WidgetTester tester) async {
  tester.view.viewInsets = FakeViewPadding(
    bottom: keyboardHeight * tester.view.devicePixelRatio,
  );
  addTearDown(tester.view.resetViewInsets);
  await dockSettle(tester);
}

/// Lets the keyboard go down: the view insets go to 0.
Future<void> lowerKeyboard(WidgetTester tester) async {
  tester.view.resetViewInsets();
  await dockSettle(tester);
}

/// Taps [field] while the keyboard is down and raises the keyboard.
Future<void> tapAndRaise(WidgetTester tester, Finder field) async {
  await tester.tap(field);
  await dockSettle(tester);
  await raiseKeyboard(tester);
}

/// Closes the keyboard with its done key and lets the insets go down too.
Future<void> closeAndLowerKeyboard(WidgetTester tester) async {
  await closeKeyboard(tester);
  await lowerKeyboard(tester);
}

/// How far the page (the part in [eatPageScrollKey]) is scrolled.
double pageScrolled(WidgetTester tester) {
  final scrollable = find
      .descendant(
        of: find.byKey(eatPageScrollKey),
        matching: find.byType(Scrollable),
      )
      .first;
  return tester.state<ScrollableState>(scrollable).position.pixels;
}

/// How far the page can still be scrolled.
double pageScrollMax(WidgetTester tester) {
  final scrollable = find
      .descendant(
        of: find.byKey(eatPageScrollKey),
        matching: find.byType(Scrollable),
      )
      .first;
  return tester.state<ScrollableState>(scrollable).position.maxScrollExtent;
}

/// The three branches of the rule of K150.
enum KcalBranch { headFits, macrosAboveDock, kcalAtTop }

/// The rectangle of the kcal: the strip under the picture, or the row
/// "Brennwert" at large text; null where the page has neither (K127).
Rect? kcalRect(WidgetTester tester) {
  if (eatHeadStrip.evaluate().isNotEmpty) return tester.getRect(eatHeadStrip);
  final row = find.byKey(eatHeadBrennwertKey);
  return row.evaluate().isEmpty ? null : tester.getRect(row);
}

/// K150, K151: with the keyboard open the page shows the kcal and the macros
/// whole between the top row and the fade above the dock, by the rule of
/// K150: the whole head at the very top when it fits; else the lower edge of
/// the macros just above the dock; else the upper edge of the kcal right
/// under the top row. The branch is measured, not assumed; it is returned so
/// that a test can say which one it meant.
KcalBranch expectKcalAndMacrosInSight(
  WidgetTester tester, {
  String reason = '',
}) {
  expect(tester.takeException(), isNull, reason: 'no exception $reason');
  final topRow = tester.getRect(find.byKey(eatHeadTopRowKey));
  final viewport = tester.getRect(find.byKey(eatPageScrollKey));
  final top = topRow.bottom;
  final fade = tester.getRect(find.byKey(eatPageScrollFadeKey));
  final dock = tester.getRect(find.byKey(eatDockKey));
  expect(fade.top, lessThanOrEqualTo(dock.top + 1), reason: 'fade above dock');
  final limit = fade.top;
  final macros = tester.getRect(find.byKey(eatHeadMacrosKey));
  final kcal = kcalRect(tester);
  final kcalTop = kcal?.top ?? macros.top;
  final contentTop = viewport.top - pageScrolled(tester);
  final room = limit - top;
  if (macros.bottom - contentTop <= room - 1) {
    expect(
      pageScrolled(tester),
      0,
      reason: 'the whole head fits: at the top $reason',
    );
    expect(macros.bottom, lessThanOrEqualTo(limit + 1), reason: reason);
    return KcalBranch.headFits;
  }
  if (macros.bottom - kcalTop <= room) {
    expect(
      kcalTop,
      greaterThanOrEqualTo(top - 1),
      reason: 'kcal under the top row $reason',
    );
    expect(
      macros.bottom,
      lessThanOrEqualTo(limit + 1),
      reason: 'macros above the dock $reason',
    );
    expect(
      macros.bottom,
      greaterThanOrEqualTo(limit - 40),
      reason: 'just above the dock $reason',
    );
    for (final macro in macroWords.keys) {
      final cell = tester.getRect(find.byKey(eatHeadMacroKey(macro)));
      expect(cell.top, greaterThanOrEqualTo(top - 1), reason: '$macro $reason');
      expect(
        cell.bottom,
        lessThanOrEqualTo(limit + 1),
        reason: '$macro $reason',
      );
    }
    return KcalBranch.macrosAboveDock;
  }
  expect(kcalTop, greaterThanOrEqualTo(top - 1), reason: reason);
  expect(
    kcalTop,
    lessThanOrEqualTo(top + 24),
    reason: 'right under the top row $reason',
  );
  return KcalBranch.kcalAtTop;
}

/// Presses [keys] ("delete" removes the last character) one by one into the
/// field [field], through the open keyboard connection, as a keyboard does.
/// Unlike `enterText` it never gives the field the focus again, so a page that
/// moves the focus away or closes the keyboard shows it (K142). It does not
/// settle at the end: the tests of the timing rows call `tester.pump` with the
/// time they mean. [pause] passes between two keys. [after] runs after every
/// key.
Future<void> pressKeysInto(
  WidgetTester tester,
  Finder field,
  List<String> keys, {
  Duration pause = const Duration(milliseconds: 50),
  void Function(String key)? after,
}) async {
  final editable = find.descendant(
    of: field,
    matching: find.byType(EditableText),
  );
  for (final key in keys) {
    final value = tester.widget<EditableText>(editable).controller.text;
    final text = key == 'delete'
        ? value.substring(0, value.isEmpty ? 0 : value.length - 1)
        : value + key;
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
    await tester.pump(pause);
    after?.call(key);
  }
}

/// Whether the field [field] holds the focus.
bool fieldHasFocus(WidgetTester tester, Finder field) => tester
    .widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    )
    .focusNode
    .hasFocus;

/// What the field [field] holds.
String fieldText(WidgetTester tester, Finder field) => tester
    .widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    )
    .controller
    .text;
