import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/item_icons.dart';

import '../../../features/shoppinglist/acceptance/acceptance_harness.dart';
import '../../../features/shoppinglist/acceptance/shopping_icons_harness.dart';
import '../../../helpers/fake_item_icon_server.dart';

// Source: G19 (household list rows) and G20 in lib/core/widgets/CRITERIA.md
// (#967, changed 2026-12-28). Driven through the real shopping list page;
// only the data layer and the icon server are faked. The gate is closed with
// `ItemIcons.allowAsking(allowed: false)` (contract of the builder); the
// real app root is covered in g20_g21_g22_app_root_test.dart.

void main() {
  testWidgets('G19: I type "Hafermilch" in the add line with my switch off: '
      'no icon request, the entry shows "H", no message', (tester) async {
    final server = FakeItemIconServer(answerForOthers: 'milch');
    final world = await pumpShoppingWithIcons(tester, server: server);
    world.container
        .read(itemIconsProvider.notifier)
        .allowAsking(allowed: false);

    await addInTray(tester, 'Hafermilch');
    await pumpForAsking(tester);

    expect(server.askedNames, isEmpty);
    expect(server.posts, isEmpty);
    expectLetter(tileOf('Hafermilch'), 'H');
    expectNoMessage();
  });

  testWidgets('G19: a catalog-like name added with the switch off shows its '
      'letter and is never asked, also after more entries', (tester) async {
    final server = FakeItemIconServer(answerForOthers: 'milch');
    final world = await pumpShoppingWithIcons(tester, server: server);
    world.container
        .read(itemIconsProvider.notifier)
        .allowAsking(allowed: false);

    await addInTray(tester, 'Skyr');
    await addInTray(tester, 'Brot');
    await pumpForAsking(tester);

    expect(server.askedNames, isEmpty);
    expectLetter(tileOf('Skyr'), 'S');
    expectLetter(tileOf('Brot'), 'B');
  });

  testWidgets('G20: with the switch on, an entry is asked; turned off, the '
      'next entry is not; the first keeps what it shows', (tester) async {
    final server = FakeItemIconServer(
      answers: {'Milch': 'milch', 'Brot': 'reis'},
    );
    final world = await pumpShoppingWithIcons(tester, server: server);
    await addInTray(tester, 'Milch');
    await pumpUntil(tester, () => server.askedNames.isNotEmpty);
    await pumpForAsking(tester);
    expect(server.askedNames, ['Milch']);

    world.container
        .read(itemIconsProvider.notifier)
        .allowAsking(allowed: false);
    await addInTray(tester, 'Brot');
    await pumpForAsking(tester);

    expect(server.askedNames, ['Milch'], reason: 'nothing more goes out');
    expectIcon(tileOf('Milch'), 'milch');
    expectLetter(tileOf('Brot'), 'B');
  });
}
