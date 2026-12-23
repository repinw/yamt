// U19: the same tile in "Worin kochst du?", tested on the tile alone.
//
// This file needs the public widget `KitchenUtensilTile` (named parameters
// `utensil`, `onTap`, and `selected`, null meaning not selectable), agreed
// with the session of package 2. It does not exist yet, so the file does not
// compile yet; every other acceptance file does not depend on it.
import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_tile.dart';

import 'acceptance_harness.dart';
import 'tile_harness.dart';

KitchenUtensil _utensil(
  String id,
  String name,
  int grams, {
  String? imagePath,
}) => KitchenUtensil(
  id: id,
  name: name,
  weightGrams: grams,
  imageStoragePath: imagePath,
  createdAt: DateTime.utc(2026, 4),
  updatedAt: DateTime.utc(2026, 4),
);

/// The tiles in a row of the width the step of "Worin kochst du?" gives them
/// (a width of the step, not of the page).
Widget _row(List<Widget> tiles) => Scaffold(
  body: SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [for (final tile in tiles) SizedBox(width: 170, child: tile)],
    ),
  ),
);

void main() {
  testWidgets('U19: the tile is the tile of U16 (photo, name, weight, pot '
      'icon without a photo, whole name)', (tester) async {
    final setup = await createSetup(tester);
    final photo = setup.seedPhoto(redJpeg(), id: 'a');
    await openPage(
      tester,
      setup,
      rootBuilder: () => _row([
        KitchenUtensilTile(
          utensil: _utensil(
            'a',
            'Großer Plastikbehälter',
            89,
            imagePath: photo,
          ),
          onTap: () {},
        ),
        KitchenUtensilTile(
          utensil: _utensil('c', 'Kleiner Topf', 742),
          onTap: () {},
        ),
      ]),
    );

    final name = find.text('Großer Plastikbehälter');
    expect(name, findsOneWidget);
    expect(isCutOff(tester, name), isFalse, reason: 'the whole name');
    expect(
      tester.getRect(name).top,
      greaterThanOrEqualTo(photoRect(tester, 'a').bottom - 1),
      reason: 'name under the photo',
    );
    final photoBox = photoRect(tester, 'a');
    expect(photoBox.width, closeTo(photoBox.height, 1), reason: 'a square');
    expect(
      photoBox.width,
      closeTo(tester.getRect(tileOf('Großer Plastikbehälter')).width, 1),
      reason: 'the photo spans the tile',
    );
    expectNoFrame(tester, 'Großer Plastikbehälter');
    expectNoFrame(tester, 'Kleiner Topf');
    expect(weightText('89'), findsOneWidget);
    expect(
      potIcons(),
      findsOneWidget,
      reason: 'the pot icon of "Kleiner Topf"',
    );
    expect(find.text('Kleiner Topf'), findsOneWidget);
    expect(weightText('742'), findsOneWidget);
  });

  testWidgets('U19: chosen tiles show at once that they are chosen, and a '
      'screen reader reads each as chosen', (tester) async {
    final handle = tester.ensureSemantics();
    final setup = await createSetup(tester);
    await openPage(
      tester,
      setup,
      rootBuilder: () => _row([
        KitchenUtensilTile(
          utensil: _utensil('a', 'Großer Topf', 1586),
          onTap: () {},
          selected: true,
        ),
        KitchenUtensilTile(
          utensil: _utensil('b', 'Große Pfanne', 1077),
          onTap: () {},
          selected: true,
        ),
        KitchenUtensilTile(
          utensil: _utensil('c', 'Sieb', 300),
          onTap: () {},
          selected: false,
        ),
        KitchenUtensilTile(utensil: _utensil('d', 'Löffel', 50), onTap: () {}),
      ]),
    );

    final tiles = find.byType(KitchenUtensilTile);
    SemanticsData data(int index) =>
        tester.getSemantics(tiles.at(index)).getSemanticsData();
    expect(data(0).flagsCollection.isSelected, Tristate.isTrue);
    expect(data(1).flagsCollection.isSelected, Tristate.isTrue);
    expect(data(2).flagsCollection.isSelected, Tristate.isFalse);
    expect(
      data(3).flagsCollection.isSelected,
      Tristate.none,
      reason: 'null means not selectable',
    );
    handle.dispose();
  });

  testWidgets('U19: a tap calls onTap and nothing else (no editing sheet)', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    var taps = 0;
    await openPage(
      tester,
      setup,
      rootBuilder: () => _row([
        KitchenUtensilTile(
          utensil: _utensil('a', 'Großer Topf', 1586),
          onTap: () => taps++,
          selected: false,
        ),
      ]),
    );

    await tester.tap(find.text('Großer Topf'));
    await settle(tester, seconds: 1);

    expect(taps, 1);
    expect(find.text('Utensil bearbeiten'), findsNothing);
  });
}
