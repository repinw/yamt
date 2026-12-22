// G12, private list (E50, E66): a choice on an entry of my private list holds
// for my private entries of that name only and stays private; a household
// choice also shows on my private entries unless I made a private one.
//
// Red for the right reason: the sheet "Icon ändern" does not open, so no
// choice is made. Each test first asserts what works today (the entries are
// listed).
import 'package:flutter_test/flutter_test.dart';

import 'icon_choice_actions.dart';
import 'icon_choice_fixtures.dart';
import 'icon_choice_harness.dart';

void main() {
  testWidgets('G12: my private choice for "Deo" stays on my private entries '
      'and no other member sees it', (tester) async {
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      shopping: [
        shoppingEntry('Deo', id: 'household'),
        shoppingEntry('DEO', id: 'mine', isPrivate: true),
        shoppingEntry(' deo', id: 'mine2', isPrivate: true),
      ],
    );
    await world.start(tester);
    expect(listTile('DEO'), findsOneWidget, reason: 'My private entry shows.');

    await chooseOnList(tester, 'DEO', 'seife');

    expect(iconIn(listTile('DEO'), 'seife'), findsOneWidget);
    expect(iconIn(listTile(' deo'), 'seife'), findsOneWidget);
    expect(
      iconIn(listTile('Deo'), 'seife'),
      findsNothing,
      reason: 'The household entry does not take a private choice.',
    );

    await world.start(tester, uid: 'user-2');

    expect(iconOnScreen('seife'), findsNothing, reason: 'Nobody else sees it.');
    await drain(tester);
  });

  testWidgets('G12: a household choice shows on my private entry, until I '
      'make a private one', (tester) async {
    final world = await IconWorld.open(tester);
    await world.seed(
      tester,
      shopping: [
        shoppingEntry('Olivenöl', id: 'household'),
        shoppingEntry('olivenöl', id: 'mine', isPrivate: true),
      ],
    );
    await world.start(tester);

    await chooseOnList(tester, 'Olivenöl', 'oel');

    expect(iconIn(listTile('olivenöl'), 'oel'), findsOneWidget);

    await chooseOnList(tester, 'olivenöl', 'tomate');

    expect(iconIn(listTile('olivenöl'), 'tomate'), findsOneWidget);
    expect(
      iconIn(listTile('Olivenöl'), 'oel'),
      findsOneWidget,
      reason: 'The household keeps its choice.',
    );
    await drain(tester);
  });
}
