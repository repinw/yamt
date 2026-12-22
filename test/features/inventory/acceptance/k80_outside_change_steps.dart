import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import 'discard_free_harness.dart';

/// Anna changes the Vorrat while my page or dialog is open: the write is
/// reported on the stream of the stored items, as Firestore does.
Future<void> annaSetsItems(
  WidgetTester tester,
  DiscardWorld world,
  List<InventoryItem> items,
) async {
  await tester.runAsync(() => world.vorrat.replaceItems(items));
  await brief(tester);
}

/// Anna changes the meal "Linsensuppe" (or eats it up with [meal] null).
Future<void> annaSetsMeal(
  WidgetTester tester,
  DiscardWorld world,
  PreparedMeal? meal,
) async {
  await tester.runAsync(
    () => meal == null ? world.meals.delete('suppe') : world.meals.save(meal),
  );
  await brief(tester);
}

/// Opens the page of the Vorrat item and leaves it open.
Future<void> openItemPage(WidgetTester tester) async {
  await tapAndBrief(tester, find.byKey(openItemKey));
  expect(itemPage, findsOneWidget, reason: 'the item page is open');
}

/// Opens the page of the meal and leaves it open.
Future<void> openMealPage(WidgetTester tester) async {
  await tapAndBrief(tester, find.byKey(openMealKey));
  expect(mealPage, findsOneWidget, reason: 'the meal page is open');
}

/// The text in the field of the amount dialog.
String amountFieldText(WidgetTester tester) => tester
    .widget<TextField>(
      find.descendant(of: amountDialog, matching: find.byType(TextField)),
    )
    .controller!
    .text;

/// Expects that no success snack bar and no error shows.
void expectNoItemMessages() {
  expect(find.text('Artikel aussortiert.'), findsNothing);
  expect(find.text('Artikel gelöscht.'), findsNothing);
  expect(
    find.text('Aktion fehlgeschlagen. Bitte erneut versuchen.'),
    findsNothing,
  );
}
