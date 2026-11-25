import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import '../acceptance/acceptance_harness.dart';

void main() {
  testWidgets('in "Beide" a private favorite comes back on the private list', (
    tester,
  ) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(
      tester,
      members: 2,
      items: [
        entry('Milch'),
        entry('Deo', isPrivate: true, isFavorite: true, isArchived: true),
      ],
    );
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.scope('both')));
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.favoritesTab));
    expect(tileOf('Deo'), findsOneWidget);

    await longPressAndSettle(tester, tileOf('Deo'));
    await tapAndSettle(tester, textWords('Auf die Liste'));

    final deos = [
      for (final item in await app.stored())
        if (item.name == 'Deo') item,
    ];
    expect(deos, hasLength(1), reason: 'no second Deo on the household list');
    expect((deos.single.isPrivate, deos.single.isOpen), (true, true));
  });

  testWidgets('the amount of the sheet goes with the favorite that returns', (
    tester,
  ) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Reis', isFavorite: true, isArchived: true)],
    );
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.favoritesTab));

    await longPressAndSettle(tester, tileOf('Reis'));
    await tapAndSettle(tester, find.byTooltip('Menge erhöhen'));
    await tapAndSettle(tester, textWords('Auf die Liste'));

    final rice = (await app.stored()).single;
    expect((rice.isOpen, rice.quantity, rice.isFavorite), (true, 2, true));
  });
}
