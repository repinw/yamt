import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../acceptance/acceptance_harness.dart';
import '../acceptance/tray_harness.dart';

const _message = 'Die Einkaufsliste konnte nicht gespeichert werden.';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a typed entry that cannot be saved says so and is not on the '
      'list', (tester) async {
    final app = await pumpTrayPage(tester, stored: [storedEntry('Milch')]);
    app.repository.saveAllShouldFail = true;

    await addInTray(tester, 'Zaubertrank');

    expect(find.text(_message), findsOneWidget);
    expect(homeNames(tester), ['Milch']);
    expect(await app.storedNamed('Zaubertrank'), isNull);
  });

  testWidgets('a tile put back that cannot be saved says so; it stays under '
      '"Zuletzt verwendet"', (tester) async {
    final app = await pumpTrayPage(
      tester,
      stored: [storedTicked('Brot', at: hoursBefore(2))],
    );
    app.repository.saveAllShouldFail = true;

    await tapAndSettle(tester, trayTile('Brot'));

    expect(find.text(_message), findsOneWidget);
    expect(homeNames(tester), isEmpty);
    expect(trayTile('Brot'), findsOneWidget);
    expect((await app.storedNamed('Brot'))!.isDone, isTrue);
  });

  testWidgets('a tick that cannot be saved says so and the row stays', (
    tester,
  ) async {
    final app = await pumpListPage(
      tester,
      stored: [storedEntry('Milch'), storedEntry('Eier')],
    );
    await showShop(tester);
    app.repository.saveAllShouldFail = true;

    await tickOff(tester, 'Eier');

    expect(find.text(_message), findsOneWidget);
    expect(shopNames(tester), containsAll(['Milch', 'Eier']));
    expect((await app.storedNamed('Eier'))!.isDone, isFalse);
  });

  testWidgets('the quantity in the sheet that cannot be saved says so and '
      'keeps the old one', (tester) async {
    final app = await pumpListPage(tester, stored: [storedEntry('Milch')]);
    await openEntrySheet(tester, 'Milch');
    app.repository.saveAllShouldFail = true;

    await tapAndSettle(tester, find.bySemanticsLabel('Menge erhöhen'));

    expect(find.text(_message), findsOneWidget);
    expect((await app.storedNamed('Milch'))!.quantity, 1);
  });
}
