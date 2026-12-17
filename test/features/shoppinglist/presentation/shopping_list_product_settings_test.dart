import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import '../acceptance/acceptance_harness.dart';

Future<ShoppingAcceptance> _pump(WidgetTester tester) =>
    pumpShoppingPage(tester, items: [entry('Milk')]);

ShoppingListItem _milk(ShoppingAcceptance app) =>
    app.repository.savedItems.singleWhere((item) => item.id == 'Milk');

Future<void> _openSheet(WidgetTester tester) =>
    longPressAndSettle(tester, tileOf('Milk'));

void main() {
  testWidgets('a favorite is set in the sheet, the entry taken off the list '
      'and put back from the tab Favoriten', (tester) async {
    final app = await _pump(tester);
    await _openSheet(tester);
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.sheetFavorite));
    expect(_milk(app).isFavorite, isTrue);
    expect(find.text('Favorit entfernen'), findsOneWidget);

    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.sheetRemoveButton),
    );
    await tapAndSettle(tester, find.byKey(AppChoiceSheet.choiceKey(0)));
    expect(_milk(app).isArchived, isTrue);
    expect(tileOf('Milk'), findsNothing);

    await openTab(tester, 'Favoriten · 1');
    await tapAndSettle(tester, tileOf('Milk'));
    expect(_milk(app).quantity, 1);
    expect(_milk(app).isArchived, isFalse);
    expect(_milk(app).isFavorite, isTrue);
  });

  testWidgets('the sheet drops the favorite again', (tester) async {
    final app = await _pump(tester);
    await _openSheet(tester);
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.sheetFavorite));
    expect(_milk(app).isFavorite, isTrue);

    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.sheetFavorite));

    expect(_milk(app).isFavorite, isFalse);
    expect(find.text('Als Favorit speichern'), findsOneWidget);
  });

  testWidgets('schedule dialog validates input, saves and stops a recurrence', (
    tester,
  ) async {
    final app = await _pump(tester);
    await _openSheet(tester);
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.sheetSchedule));
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tapAndSettle(tester, find.text('Speichern'));
    expect(
      find.text('Bitte eine Zahl von 1 bis 365 eingeben.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).first, '14');
    await tester.enterText(find.byType(TextFormField).last, '3');
    await tapAndSettle(tester, find.text('Speichern'));
    final item = _milk(app);
    expect(item.repeatEveryDays, 14);
    expect(item.repeatQuantity, 3);
    expect(find.textContaining('3 Stück alle 14 Tage'), findsWidgets);
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.sheetSchedule));
    await tapAndSettle(tester, find.text('Dauerauftrag beenden'));
    expect(_milk(app).repeatEveryDays, 0);
  });

  testWidgets('canceling schedule leaves saved settings unchanged', (
    tester,
  ) async {
    final app = await _pump(tester);
    await _openSheet(tester);
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.sheetSchedule));
    await tester.enterText(find.byType(TextFormField).first, '30');
    await tapAndSettle(tester, find.text('Abbrechen'));
    expect(app.repository.savedItems, isEmpty);
  });
}
