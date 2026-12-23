import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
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
    await tapDeed(tester);
    expect(_milk(app).isArchived, isTrue);
    expect(tileOf('Milk'), findsNothing);

    await pickTrayWord(tester, TrayWord.favorites);
    await tapAndSettle(tester, trayTile('Milk'));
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

  testWidgets(
    'the window "Regelmäßig kaufen" saves and stops a standing order (K139)',
    (tester) async {
      final app = await _pump(tester);
      await _openSheet(tester);
      await tapAndSettle(
        tester,
        find.byKey(ShoppingListPageKeys.sheetSchedule),
      );
      await tapAndSettle(tester, find.text('Alle 2 Wochen'));
      await tapAndSettle(tester, find.text('Speichern'));
      final item = _milk(app);
      expect(item.repeatEveryDays, 14);
      expect(item.repeatQuantity, 1);
      expect(
        paragraphTexts(
          tester,
          find.byType(BottomSheet),
        ).join(' ').toLowerCase(),
        contains('alle 2 wochen'),
      );
      await tapAndSettle(
        tester,
        find.byKey(ShoppingListPageKeys.sheetSchedule),
      );
      await tapAndSettle(tester, find.text('Nicht mehr regelmäßig kaufen'));
      expect(_milk(app).repeatEveryDays, 0);
    },
  );

  testWidgets('closing the window with × leaves the entry unchanged (K139)', (
    tester,
  ) async {
    final app = await _pump(tester);
    await _openSheet(tester);
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.sheetSchedule));
    await tapAndSettle(tester, find.text('Alle 4 Wochen'));
    await tapAndSettle(tester, closeIconIn(find.byType(BottomSheet).last));
    expect(find.text('Wie oft?'), findsNothing);
    expect(app.repository.savedItems, isEmpty);
  });
}
