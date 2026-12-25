// The handles of the new eat page (#1062, K102 to K119, K149 and diary AM1 to
// AM5). The criteria name texts, so the tests read texts wherever they can.
// These keys are the only ones the tests need; the builder uses exactly them.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The dock: the block with the number, the portion list and the buttons.
const eatDockKey = Key('eat_dock');

/// The text field with the number (the amount).
const eatDockNumberKey = Key('eat_dock_number');

/// The closed field right of the number ("Gramm", "Portion (150 g)").
const eatDockPortionFieldKey = Key('eat_dock_portion_field');

/// The opened portion list. Every row is ONE `Text` with "Name Menge",
/// "Gramm", "Zuletzt 250 g", "Alles 320 g" or "+ Neue Portion", and the rows
/// stand in the order of the criteria, from the top.
const eatDockPortionListKey = Key('eat_dock_portion_list');

/// The main button ("Ins Tagebuch", "Hinzufügen", ...): a Material button
/// that carries the key, or holds it.
const eatDockMainButtonKey = Key('eat_dock_main_button');

/// The bin in the dock (K113, AM3).
const eatDockBinKey = Key('eat_dock_bin');

/// The icon "In den Vorrat" in the dock (K114).
const eatDockToVorratKey = Key('eat_dock_to_vorrat');

/// The field "Menge" of "Neue Portion" (K108).
const eatDockNewPortionAmountKey = Key('eat_dock_new_portion_amount');

/// The field "Name" of "Neue Portion" (K108).
const eatDockNewPortionNameKey = Key('eat_dock_new_portion_name');

/// The button "Speichern" of "Neue Portion" (K108).
const eatDockNewPortionSaveKey = Key('eat_dock_new_portion_save');

/// The line in the dock that says saving the new portion failed (K108). It
/// stands next to the fields of "Neue Portion", not on the page above.
const eatDockNewPortionErrorKey = Key('eat_dock_new_portion_error');

/// The old name of the head picture (K115, changed 2026-12-24: it stands left
/// of the name, no longer in the corner). The key is now the one of
/// `eat_head_handles.dart` (`eatHeadPictureKey`); the name stays only so that
/// the widget test `inventory_item_eat_sheet_test.dart` still compiles.
const eatPageCornerPictureKey = Key('eat_head_picture');

/// The line of the missing values and the card of the page (K118): the part
/// above the dock, which scrolls. Changed 2026-12-25 (K128): it starts right
/// under the top row and holds the picture, the name, the macros and the
/// table together; only the top row stands outside it.
const eatPageScrollKey = Key('eat_page_scroll_part');

/// Text with every kind of space turned into one plain space.
String norm(String text) => text
    .replaceAll(RegExp('[\u00A0\u202F\u2009]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// The plain text of a `Text` widget.
String plainOf(Text text) =>
    norm(text.data ?? text.textSpan?.toPlainText() ?? '');

/// All texts under [root], top to bottom, then left to right.
List<String> textsUnder(WidgetTester tester, Finder root) {
  final texts = find.descendant(of: root, matching: find.byType(Text));
  final parts = <(double, double, String)>[];
  for (var i = 0; i < texts.evaluate().length; i++) {
    final at = tester.getTopLeft(texts.at(i));
    parts.add((
      (at.dy / 4).roundToDouble(),
      at.dx,
      plainOf(tester.widget<Text>(texts.at(i))),
    ));
  }
  parts.sort(
    (a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2),
  );
  return [
    for (final part in parts)
      if (part.$3.isNotEmpty) part.$3,
  ];
}

/// Lets the page and the fake data layer run.
Future<void> dockSettle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// The dock stands on the page. Every test of the dock starts here, so a page
/// without a dock fails on this line.
void expectDock(WidgetTester tester) {
  expect(
    find.byKey(eatDockKey),
    findsOneWidget,
    reason: 'the page has its dock: number, portion list, main button',
  );
  expect(
    find.byKey(eatDockNumberKey),
    findsOneWidget,
    reason: 'the dock has the number',
  );
  expect(find.byKey(eatDockPortionFieldKey), findsOneWidget);
}

Finder _numberEditable() {
  final key = find.byKey(eatDockNumberKey);
  final inside = find.descendant(of: key, matching: find.byType(EditableText));
  return inside.evaluate().isNotEmpty ? inside.first : key;
}

/// The number in the dock, as the field holds it.
String numberText(WidgetTester tester) {
  expectDock(tester);
  return tester.widget<EditableText>(_numberEditable()).controller.text;
}

/// Whether the number has the focus.
bool numberHasFocus(WidgetTester tester) =>
    tester.widget<EditableText>(_numberEditable()).focusNode.hasFocus;

/// Whether the whole text of the number is selected (and it is not empty).
bool numberSelected(WidgetTester tester) {
  final editable = tester.widget<EditableText>(_numberEditable());
  final selection = editable.controller.selection;
  final text = editable.controller.text;
  return text.isNotEmpty &&
      selection.start == 0 &&
      selection.end == text.length;
}

/// Whether the keyboard is open.
bool keyboardOpen(WidgetTester tester) => tester.testTextInput.isVisible;

/// The keyboard kind that serves the focused field.
TextInputType? keyboardKind(WidgetTester tester) =>
    tester.widget<EditableText>(_numberEditable()).keyboardType;

/// "Opens ready" (K102): focus, whole number selected, keyboard open.
void expectOpensReady(WidgetTester tester, {String? number}) {
  expectDock(tester);
  expect(numberHasFocus(tester), isTrue, reason: 'the number has the focus');
  expect(
    numberSelected(tester),
    isTrue,
    reason: 'the whole number is selected',
  );
  expect(keyboardOpen(tester), isTrue, reason: 'the keyboard is open');
  if (number != null) expect(numberText(tester), number);
}

/// Presses [keys] one by one, as a keyboard does: a character replaces the
/// selection, "delete" removes the selection or the character before the
/// cursor.
Future<void> pressKeys(WidgetTester tester, List<String> keys) async {
  for (final key in keys) {
    final editable = tester.widget<EditableText>(_numberEditable());
    final value = editable.controller.value;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    final String text;
    final int offset;
    if (key == 'delete') {
      if (!selection.isCollapsed) {
        text =
            selection.textBefore(value.text) + selection.textAfter(value.text);
        offset = selection.start;
      } else if (selection.start > 0) {
        text =
            value.text.substring(0, selection.start - 1) +
            value.text.substring(selection.start);
        offset = selection.start - 1;
      } else {
        text = value.text;
        offset = 0;
      }
    } else {
      text =
          selection.textBefore(value.text) +
          key +
          selection.textAfter(value.text);
      offset = selection.start + key.length;
    }
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: offset),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await dockSettle(tester);
}

/// Types the characters of [number] ("1,5" is 1 , 5).
Future<void> typeNumber(WidgetTester tester, String number) =>
    pressKeys(tester, number.split(''));

/// Closes the keyboard with its done key.
Future<void> closeKeyboard(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await dockSettle(tester);
  expect(keyboardOpen(tester), isFalse, reason: 'the keyboard is closed');
}

/// Taps the number.
Future<void> tapNumber(WidgetTester tester) async {
  await tester.tap(find.byKey(eatDockNumberKey));
  await dockSettle(tester);
}

/// The closed portion field, as the page reads it.
String portionFieldText(WidgetTester tester) {
  expectDock(tester);
  return norm(textsUnder(tester, find.byKey(eatDockPortionFieldKey)).join(' '));
}

/// Opens the portion list.
Future<void> openPortionList(WidgetTester tester) async {
  expectDock(tester);
  await tester.tap(find.byKey(eatDockPortionFieldKey));
  await dockSettle(tester);
  expect(
    find.byKey(eatDockPortionListKey),
    findsOneWidget,
    reason: 'a tap on the field opens the portion list',
  );
}

/// The rows of the opened portion list, from the top.
List<String> portionRows(WidgetTester tester) =>
    textsUnder(tester, find.byKey(eatDockPortionListKey));

/// Picks the row [row] of the opened portion list.
Future<void> pickPortion(WidgetTester tester, String row) async {
  final target = find.descendant(
    of: find.byKey(eatDockPortionListKey),
    matching: find.byWidgetPredicate(
      (widget) => widget is Text && plainOf(widget) == row,
    ),
  );
  expect(target, findsOneWidget, reason: 'the list has the row "$row"');
  await tester.tap(target);
  await dockSettle(tester);
}

/// Opens the list and returns its rows.
Future<List<String>> listOf(WidgetTester tester) async {
  await openPortionList(tester);
  return portionRows(tester);
}

/// The small X at the right end of the row of my own portion [name] in the
/// open portion list (K147). Rows of foreign portions have none.
Key eatDockPortionDeleteKey(String name) =>
    Key('eat_dock_portion_delete_$name');

/// The fade at the lower edge of a portion list that goes on (K141); present
/// only when the list is longer than the room above the dock.
const eatDockPortionListFadeKey = Key('eat_dock_portion_list_fade');

/// The main button.
Finder get mainButton => find.byKey(eatDockMainButtonKey);

/// What the main button says (K139: its text only, no kcal).
String mainText(WidgetTester tester) {
  expect(mainButton, findsOneWidget, reason: 'the dock has its main button');
  return norm(textsUnder(tester, mainButton).join(' '));
}

/// Whether the main button can be tapped.
bool mainEnabled(WidgetTester tester) {
  expect(mainButton, findsOneWidget, reason: 'the dock has its main button');
  final self = tester.widget(mainButton);
  if (self is ButtonStyleButton) return self.onPressed != null;
  final outer = find.ancestor(
    of: mainButton,
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );
  final inner = find.descendant(
    of: mainButton,
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );
  final button = outer.evaluate().isNotEmpty ? outer.first : inner.first;
  return tester.widget<ButtonStyleButton>(button).onPressed != null;
}

/// Taps the main button.
Future<void> tapMain(WidgetTester tester) async {
  expect(mainButton, findsOneWidget, reason: 'the dock has its main button');
  await tester.tap(mainButton);
  await dockSettle(tester);
}

/// The ruler, count wheel and the other things K149 removes, as keys and
/// texts that exist today.
const removedKeys = <Key>[
  Key('eat_page_amount_slider'),
  Key('eat_page_count_wheel'),
  Key('eat_page_count_field'),
  Key('eat_page_portion_decrease'),
  Key('eat_page_portion_increase'),
  Key('eat_page_package_decrease'),
  Key('eat_page_package_increase'),
  Key('eat_meal_portions_decrease'),
  Key('eat_meal_portions_increase'),
  Key('eat_page_remember_portion'),
];

/// The texts K149 removes.
const removedTexts = <String>[
  '+ diese Menge als Portion merken',
  '+ als Stückgröße merken',
  'Packungen',
];

/// Sets the number in the dock to [text] as a whole, in the unit that the
/// field shows now (a count of portions, or grams for "Gramm").
Future<void> dockEnterNumber(WidgetTester tester, String text) async {
  expectDock(tester);
  await tester.enterText(find.byKey(eatDockNumberKey), text);
  await dockSettle(tester);
}

/// Sets the amount of a food in its own unit, as the old amount field did:
/// when the field shows a portion or a package, the unit row at the top of
/// the list ("Gramm", "Milliliter", "Stück") is picked first. With [unit] the
/// row of that name is picked instead.
Future<void> dockEnterAmount(
  WidgetTester tester,
  String text, {
  String? unit,
}) async {
  expectDock(tester);
  const unitRows = ['Gramm', 'Milliliter', 'Stück'];
  final shown = portionFieldText(tester);
  if (unit != null ? shown != unit : !unitRows.contains(shown)) {
    await openPortionList(tester);
    await pickPortion(tester, unit ?? portionRows(tester).first);
  }
  await dockEnterNumber(tester, text);
}

/// The text in the number of the dock, whatever the focus.
String dockNumber(WidgetTester tester) => numberText(tester);

/// Taps the main button of the dock and lets the page finish.
Future<void> tapDockMain(WidgetTester tester) async {
  expect(mainButton, findsOneWidget, reason: 'the dock has its main button');
  await tester.ensureVisible(mainButton);
  await tester.tap(mainButton);
  await dockSettle(tester);
}
