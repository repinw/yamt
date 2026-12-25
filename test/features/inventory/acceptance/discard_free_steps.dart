import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'discard_free_harness.dart'
    show openItemKey, openMealKey, throwAwayKey, trashKey, usedUpTrashKey;

/// Lets a tap, a dialog, a page and the writes behind them finish, but not
/// the snack bar that follows.
Future<void> brief(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 250));
  }
}

/// Taps [target] (scrolled into view) and lets the app answer.
Future<void> tapAndBrief(WidgetTester tester, Finder target) async {
  expect(target, findsOneWidget, reason: 'the control to tap is on screen');
  await tester.ensureVisible(target);
  await tester.tap(target);
  await brief(tester);
}

/// The open page of a Vorrat item, as the trash button marks it.
Finder get itemPage => find.byWidgetPredicate(
  (widget) => widget.key == trashKey || widget.key == usedUpTrashKey,
  description: 'the trash button of the item page',
);

/// The open page of a meal, as its "Wegwerfen" action marks it.
Finder get mealPage => find.byKey(throwAwayKey);

/// Opens the page of the Vorrat item and taps the trash "Aussortieren".
Future<void> tapTrash(WidgetTester tester) async {
  await tapAndBrief(tester, find.byKey(openItemKey));
  expect(itemPage, findsOneWidget, reason: 'the item page is open');
  await tapAndBrief(tester, itemPage);
}

/// The amount dialog of the trash, found by its field.
Finder get amountDialog => find.ancestor(
  of: find.byKey(const Key('inventory_item_amount_dialog_field')),
  matching: find.byType(AlertDialog),
);

/// A button of the amount dialog; the page below has buttons with the same
/// keys, so the dialog scopes the search.
Finder inAmountDialog(String key) =>
    find.descendant(of: amountDialog, matching: find.byKey(Key(key)));

/// Types [text] into the amount dialog.
Future<void> typeAmount(WidgetTester tester, String text) async {
  expect(amountDialog, findsOneWidget, reason: 'the amount dialog is open');
  await tester.enterText(
    find.byKey(const Key('inventory_item_amount_dialog_field')),
    text,
  );
  await tester.pump();
}

/// Taps "Alles/Rest" in the amount dialog.
Future<void> tapAmountFill(WidgetTester tester) => tapAndBrief(
  tester,
  inAmountDialog('inventory_item_amount_dialog_fill_button'),
);

/// Taps the button "Aussortieren" of the amount dialog.
Future<void> tapAmountConfirm(WidgetTester tester) => tapAndBrief(
  tester,
  inAmountDialog('inventory_item_amount_dialog_confirm_button'),
);

/// Opens the page of the meal and taps "Wegwerfen" in the card "Mahlzeit".
Future<void> tapThrowAway(WidgetTester tester) async {
  await tapAndBrief(tester, find.byKey(openMealKey));
  expect(mealPage, findsOneWidget, reason: 'the meal page is open');
  await tapAndBrief(tester, mealPage);
}

/// The portions dialog of the meal.
Finder get portionsDialog => find.ancestor(
  of: find.byKey(const Key('prepared_meal_portion_dialog_fill_button')),
  matching: find.byType(AlertDialog),
);

/// The text [label] inside the portions dialog.
Finder inPortionsDialog(String label) =>
    find.descendant(of: portionsDialog, matching: find.text(label));

/// Types [portions] into the portions dialog.
Future<void> typePortions(WidgetTester tester, String portions) async {
  expect(portionsDialog, findsOneWidget, reason: 'the portions dialog is open');
  await tester.enterText(
    find.descendant(of: portionsDialog, matching: find.byType(TextField)),
    portions,
  );
  await tester.pump();
}

/// Taps the button "Wegwerfen" of the portions dialog.
Future<void> tapPortionsConfirm(WidgetTester tester) =>
    tapAndBrief(tester, inPortionsDialog('Wegwerfen'));

/// Taps "Rückgängig" on the snack bar.
Future<void> tapUndo(WidgetTester tester) =>
    tapAndBrief(tester, find.text('Rückgängig'));

/// Taps the deed button of the open question and lets the app answer.
Future<void> tapQuestionDeed(WidgetTester tester) =>
    tapAndBrief(tester, find.byKey(AppConfirmDialog.deedKey));

/// Expects the question of K72 and K73 for the item [name].
void expectItemQuestion(WidgetTester tester, String name) => expectQuestion(
  tester,
  title: '$name aussortieren?',
  deed: 'Aussortieren',
  sentence: 'Wir löschen den Artikel aus dem Vorrat.',
  safe: safeKeep,
);

/// Expects the question of K76 for the meal "Linsensuppe".
void expectMealQuestion(WidgetTester tester) => expectQuestion(
  tester,
  title: 'Linsensuppe wegwerfen?',
  deed: 'Wegwerfen',
  sentence: 'Wir löschen die Mahlzeit aus dem Vorrat.',
  safe: safeKeep,
);

/// A number with its unit, joined by the no-break space of K81.
String withUnit(String number, String unit) => '$number\u00A0$unit';

/// Expects [message] exactly once on screen, and no old success text.
void expectOneMessage(String message) {
  expect(find.text(message), findsOneWidget, reason: 'the message "$message"');
  expect(find.text('Artikel aussortiert.'), findsNothing);
  expect(find.text('Artikel gelöscht.'), findsNothing);
}

/// Expects the text [text] inside the amount dialog (under the field).
void expectInAmountDialog(String text) => expect(
  find.descendant(of: amountDialog, matching: find.text(text)),
  findsOneWidget,
  reason: 'the text "$text" in the amount dialog',
);

/// The texts of the reason sheets, which nothing may show any more.
const reasonTexts = [
  'Artikel aussortieren',
  'Warum möchtest du Skyr aussortieren?',
  'Warum wirfst du das weg?',
  'Weggeworfen',
  'Anderweitig verbraucht',
  'Komplett löschen',
  'Abgelaufen',
  'Verdorben',
  'Zu viel gekocht',
  'Sonstiges',
];

/// Expects that no reason sheet text is on the screen.
void expectNoReasons() {
  for (final text in reasonTexts) {
    expect(find.text(text), findsNothing, reason: 'no "$text"');
  }
}
