// U16: the tile: a square photo across the tile, name and weight under it,
// no frame (mock 10).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';
import 'photo_http.dart';
import 'tile_harness.dart';

void main() {
  testWidgets('U16: a square photo across the tile, under it the whole name '
      'and the weight, no frame', (tester) async {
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
    await photosShown(tester, 2);

    for (final (id, name, weight) in [
      ('a', 'Großer Topf', '1.586'),
      ('b', 'Großer Plastikbehälter', '89'),
    ]) {
      final photo = photoRect(tester, id);
      final tile = tester.getRect(tileOf(name));
      final nameText = find.text(name);
      expect(nameText, findsOneWidget, reason: 'the whole name "$name"');
      final weightFinder = weightText(weight);
      final nameRect = tester.getRect(nameText);
      expect(photo.width, closeTo(photo.height, 1), reason: 'a square photo');
      expect(
        photo.width,
        closeTo(tile.width, 1),
        reason: 'the photo spans the whole tile width',
      );
      expect(
        nameRect.top,
        greaterThanOrEqualTo(photo.bottom - 1),
        reason: '"$name" stands under the photo, not on it',
      );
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
      expectNoFrame(tester, name);
    }
    expect(potIcons(), findsNothing, reason: 'both have a photo');
    expect(menuButton(), findsNothing, reason: 'the tile has no "⋮"');
    expect(cabinetIcon(), findsNothing);
  });

  testWidgets('U16: a utensil without a photo shows the pot icon on a square '
      'of the same size, no frame', (tester) async {
    final setup = await createSetup(tester);
    await seedTile(tester, setup, id: 'a', name: 'Großer Topf', grams: 1586);
    await seedTile(
      tester,
      setup,
      id: 'c',
      name: 'Kleiner Topf',
      grams: 742,
      withPhoto: false,
    );
    await openPage(tester, setup);
    await photosShown(tester, 1);

    final icon = potIcons();
    expect(icon, findsOneWidget, reason: 'the pot icon of the tile');
    final squares = find.byKey(tileSquareKey);
    expect(squares, findsNWidgets(2), reason: 'every tile has its square');
    final first = tester.getSize(squares.at(0));
    final second = tester.getSize(squares.at(1));
    expect(first.width, closeTo(first.height, 1), reason: 'a square');
    expect(second, first, reason: 'the squares are of the same size');
    final name = find.text('Kleiner Topf');
    expect(name, findsOneWidget);
    expect(
      tester.getRect(name).top,
      greaterThanOrEqualTo(tester.getRect(icon).bottom - 1),
      reason: 'the name stands under the pot icon',
    );
    expect(
      find.descendant(of: find.byKey(tileSquareKey), matching: potIcons()),
      findsOneWidget,
      reason: 'the pot icon stands in the square',
    );
    expect(weightText('742'), findsOneWidget);
    expect(find.text('K'), findsNothing, reason: 'no first letter');
    expect(cabinetIcon(), findsNothing, reason: 'no cabinet as place holder');
    expect(menuButton(), findsNothing);
    expectNoFrame(tester, 'Kleiner Topf');
  });

  testWidgets('U16: while the photo loads the square shows the pot icon, not '
      'a general picture icon', (tester) async {
    final setup = await createSetup(tester);
    await seedTile(tester, setup, id: 'a', name: 'Großer Topf', grams: 1586);
    photoGate = Completer<void>();
    await openPage(tester, setup);

    expect(potIcons(), findsOneWidget, reason: 'the pot while it loads');
    expect(generalPictureIcon(), findsNothing);
    expect(find.text('G'), findsNothing, reason: 'no first letter');

    photoGate!.complete();
    await photosShown(tester, 1);
    expect(coverUrls(tester), hasLength(1), reason: 'then the photo');
    expect(potIcons(), findsNothing);
  });
}
