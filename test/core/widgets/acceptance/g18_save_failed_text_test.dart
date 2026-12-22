// G18 (look): the error line of a failed save in "Icon ändern" points to the
// connection.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import 'icon_choice_fixtures.dart';
import 'icon_choice_harness.dart';

void main() {
  testWidgets('G18: the failed save says to check the connection, in German', (
    tester,
  ) async {
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      shopping: [shoppingEntry('Olivenöl', icon: 'oel')],
    );
    await world.start(tester);
    await tester.longPress(find.byKey(ShoppingListPageKeys.tile('Olivenöl')));
    await settle(tester);
    await tester.tap(changePicture);
    await settle(tester);
    await choose(tester, 'tomate', done: false);
    world.firestore.offline = true;

    await tester.tap(find.text('Fertig'));
    await settle(tester);

    expect(
      find.descendant(
        of: iconSheet,
        matching: find.text(
          'Das Icon konnte nicht gespeichert werden. Prüfe deine Verbindung '
          'und versuche es noch einmal.',
        ),
      ),
      findsOneWidget,
    );
    world.firestore.offline = false;
    await drain(tester);
  });

  test('G18: the English line says to check the connection', () {
    expect(
      lookupAppLocalizations(const Locale('en')).itemIconChangeFailed,
      'Could not save the icon. Check your connection and try again.',
    );
  });
}
