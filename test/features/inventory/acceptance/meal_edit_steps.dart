import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/inventory_combine_pick_page.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_edit_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_combine_food_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_meal_ingredients_box.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_meal_portions_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/'
    'prepared_meal_pending_fill_sheet.dart';

import 'acceptance_harness.dart';
import 'meal_edit_harness.dart';

/// Opens the meal's detail page.
Future<void> openMeal(WidgetTester tester) async {
  await tester.tap(find.byKey(mealEditOpenKey));
  await settle(tester);
}

/// Opens the meal's detail page and then its editor.
Future<void> openEditor(WidgetTester tester) async {
  await openMeal(tester);
  final edit = find.byKey(const Key('eat_meal_action_edit'));
  await tester.ensureVisible(edit);
  await tester.tap(edit);
  await settle(tester);
  expect(find.byType(PreparedMealEditPage), findsOneWidget);
}

/// The ingredient rows of the editor, in order.
Finder get editorRows => find.byType(EatCombineFoodRow);

/// The row [index] of the editor.
Finder editorRow(int index) => editorRows.at(index);

/// Taps the row [index] (the ingredient [name]) so that its amount field
/// opens under it (K158).
Future<void> openAmountField(
  WidgetTester tester,
  int index, {
  String name = 'Mehl',
}) async {
  await tester.tap(
    find.descendant(of: editorRow(index), matching: find.text(name)),
  );
  await settle(tester);
}

/// The one number field under the row [index]: the field of its amount. The
/// keys of the field are the builder's business, so the tests find the only
/// `TextField` inside the row.
Finder amountFieldOfRow(int index) =>
    find.descendant(of: editorRow(index), matching: find.byType(TextField));

/// The text in the amount field under the row [index].
String amountFieldText(WidgetTester tester, int index) =>
    tester.widget<TextField>(amountFieldOfRow(index)).controller!.text;

/// Types [text] into the open amount field of the row [index] in one go.
Future<void> typeAmount(WidgetTester tester, int index, String text) async {
  final field = amountFieldOfRow(index);
  expect(field, findsOneWidget, reason: 'row $index has its amount field');
  await tester.enterText(field, text);
  await settle(tester);
}

/// What the field holds after each digit of [text]: "151" gives "1", "15",
/// "151".
List<String> digitByDigit(String text) => [
  for (var i = 1; i <= text.length; i++) text.substring(0, i),
];

/// Types each of [states] into the open amount field of the row [index], one
/// after the other without closing it, as the keyboard does: "1", "15",
/// "151". An empty string is the field after the last digit was deleted.
Future<void> typeStates(
  WidgetTester tester,
  int index,
  List<String> states,
) async {
  final field = amountFieldOfRow(index);
  expect(field, findsOneWidget, reason: 'row $index has its amount field');
  await tester.showKeyboard(field);
  for (final state in states) {
    tester.testTextInput.enterText(state);
    await tester.pump();
  }
  await settle(tester);
}

/// The text of the message under the row [index], or null when it shows
/// none: "Bitte gültige Zahlen eingeben." or "Nur noch 150 g da." (K155).
String? messageUnderRow(WidgetTester tester, int index) {
  final texts = find.descendant(
    of: editorRow(index),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          ((widget.data ?? '') == 'Bitte gültige Zahlen eingeben.' ||
              (widget.data ?? '').startsWith('Nur noch ')),
    ),
  );
  if (texts.evaluate().isEmpty) return null;
  return tester.widget<Text>(texts.first).data;
}

/// Closes the open row [index] with a tap on it (K158).
Future<void> closeRow(WidgetTester tester, int index, {String name = 'Mehl'}) =>
    openAmountField(tester, index, name: name);

/// Taps the x of the editor row [index] (any occurrence key of [itemId]).
Future<void> removeEditorRow(
  WidgetTester tester,
  int index, {
  String itemId = 'mehl',
}) async {
  final x = find.descendant(
    of: editorRow(index),
    matching: removeKeyOf(itemId),
  );
  expect(x, findsOneWidget, reason: 'row $index has its x');
  await tester.tap(x);
  await settle(tester);
}

/// Taps "Speichern" in the editor.
Future<void> saveEditor(WidgetTester tester) async {
  final save = find.byKey(PreparedMealEditPage.saveKey);
  await tester.ensureVisible(save);
  await tester.tap(save);
  await settle(tester);
}

/// Takes one portion off in the editor.
Future<void> fewerPortions(WidgetTester tester, int times) async {
  final button = find.byKey(EatMealPortionsRow.decreaseKey);
  for (var i = 0; i < times; i++) {
    await tester.ensureVisible(button);
    await tester.tap(button);
    await settle(tester);
  }
}

/// A text of the amount of one ingredient in an editor row.
Finder amountInRow(int index, String text) =>
    find.descendant(of: editorRow(index), matching: find.text(text));

/// Fills the open row [row] on the detail page with the best match of the
/// Vorrat ("Zutat ergänzen", then "Übernehmen" on "Zeile füllen").
Future<void> fillOpenRow(WidgetTester tester, String row) async {
  final fill = find.byKey(EatMealIngredientsBox.fillKey(row));
  // In the middle of the page: at its edge the button lies under the top bar
  // or the dock.
  await Scrollable.ensureVisible(tester.element(fill), alignment: 0.5);
  await tester.pump();
  await tester.tap(fill);
  await settle(tester);
  final take = find.byKey(PreparedMealPendingFillSheet.takeKey);
  expect(take, findsOneWidget, reason: '"Zeile füllen" offers the Vorrat');
  await tester.tap(take);
  await settle(tester);
}

/// The x of an ingredient of the Vorrat item [itemId], whichever of its
/// occurrences.
Finder removeKeyOf(String itemId) => find.byWidgetPredicate(
  (widget) =>
      widget.key.toString().contains('prepared_meal_edit_remove_$itemId'),
  description: 'the x of $itemId',
);

/// Goes back from the meal's pages to the Vorrat. The first back may only
/// close the keyboard (K138), so it goes back until the Vorrat shows.
Future<void> backToVorrat(WidgetTester tester) async {
  for (
    var i = 0;
    i < 3 && find.byKey(mealEditOpenKey).evaluate().isEmpty;
    i++
  ) {
    await tester.binding.handlePopRoute();
    await settle(tester);
  }
}

/// Closes the meal's detail page and opens it again.
Future<void> reopenMeal(WidgetTester tester) async {
  await backToVorrat(tester);
  await openMeal(tester);
}

/// The open row [row] on the detail page.
Finder openRow(String row) => find.byKey(EatMealIngredientsBox.openRowKey(row));

/// The ingredients of the meal as "amount name" in the stored order.
List<String> storedIngredients(MealEditApp app) => [
  for (final component in app.meal.components)
    '${component.usedAmount} g ${component.name}',
];

/// The x of ingredient [index] on the detail page ("Zuordnung entfernen").
Future<void> unassignOnDetailPage(
  WidgetTester tester,
  int index, {
  String itemId = 'mehl',
}) async {
  final x = find.byKey(EatMealIngredientsBox.unassignKey(itemId)).at(index);
  await tester.ensureVisible(x);
  await tester.tap(x);
  await settle(tester);
}

/// Picks the Vorrat items [itemIds] on the pick page that is open.
Future<void> _pickItems(WidgetTester tester, List<String> itemIds) async {
  for (final id in itemIds) {
    final row = find.byKey(ValueKey('combine_pick_row_$id'));
    await tester.ensureVisible(row);
    await tester.tap(row);
    await settle(tester);
  }
  await tester.tap(find.byKey(InventoryCombinePickPage.confirmKey));
  await settle(tester);
}

/// Adds the Vorrat items [itemIds] in the meal editor with "+ Lebensmittel
/// hinzufügen".
Future<void> addFoodsInEditor(WidgetTester tester, List<String> itemIds) async {
  final add = find.byKey(PreparedMealEditPage.addKey);
  await tester.ensureVisible(add);
  await tester.tap(add);
  await settle(tester);
  await _pickItems(tester, itemIds);
}

/// Taps "Rückgängig" on the message that follows a saved edit.
Future<void> tapUndo(WidgetTester tester) async {
  final undo = find.text('Rückgängig');
  expect(undo, findsOneWidget, reason: '"Rückgängig" can be tapped');
  await tester.tap(undo);
  await settle(tester);
}
