// U16: the tile: the photo on top, name and weight under it.
import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';
import 'tile_harness.dart';

void main() {
  testWidgets('U16: photo across the tile, under it the whole name and the '
      'weight', (tester) async {
    final setup = await createSetup(tester);
    await seedTile(tester, setup, id: 'a', name: 'Großer Topf', grams: 1586);
    await seedTile(
      tester,
      setup,
      id: 'b',
      name: 'Großer Plastikbehälter',
      grams: 89,
    );
    await openPage(tester, setup);

    for (final (id, name, weight) in [
      ('a', 'Großer Topf', '1.586'),
      ('b', 'Großer Plastikbehälter', '89'),
    ]) {
      final photo = photoRect(tester, id);
      final nameText = find.text(name);
      expect(nameText, findsOneWidget, reason: 'the whole name "$name"');
      final weightFinder = weightText(weight);
      final nameRect = tester.getRect(nameText);
      expect(
        nameRect.top,
        greaterThanOrEqualTo(photo.bottom - 1),
        reason: '"$name" stands under the photo, not on it',
      );
      expect(
        photo.left,
        lessThanOrEqualTo(nameRect.left + 1),
        reason: 'the photo spans the width of the tile',
      );
      expect(photo.width, greaterThan(400 * 0.35), reason: 'a large photo');
      expect(weightFinder, findsOneWidget, reason: 'the weight of "$name"');
      expect(
        tester.getRect(weightFinder).top,
        greaterThanOrEqualTo(nameRect.bottom - 1),
        reason: 'the weight stands under the name',
      );
      expect(linesOf(tester, weightFinder), 1, reason: 'number and g together');
      expect(isCutOff(tester, nameText), isFalse, reason: 'no "…"');
      expect(
        find.textContaining('…'),
        findsNothing,
        reason: 'no name cut with an ellipsis',
      );
    }
    expect(potIcons(), findsNothing, reason: 'both have a photo');
    expect(menuButton(), findsNothing, reason: 'the tile has no "⋮"');
    expect(cabinetIcon(), findsNothing);
  });

  testWidgets('U16: a utensil without a photo shows the pot icon in place of '
      'the photo', (tester) async {
    final setup = await createSetup(tester);
    await seedTile(
      tester,
      setup,
      id: 'c',
      name: 'Kleiner Topf',
      grams: 742,
      withPhoto: false,
    );
    await openPage(tester, setup);

    final icon = potIcons();
    expect(icon, findsOneWidget, reason: 'the pot icon of the tile');
    final name = find.text('Kleiner Topf');
    expect(name, findsOneWidget);
    expect(
      tester.getRect(name).top,
      greaterThanOrEqualTo(tester.getRect(icon).bottom - 1),
      reason: 'the name stands under the pot icon',
    );
    expect(weightText('742'), findsOneWidget);
    expect(find.text('K'), findsNothing, reason: 'no first letter');
    expect(cabinetIcon(), findsNothing, reason: 'no cabinet as place holder');
    expect(menuButton(), findsNothing);
  });
}
