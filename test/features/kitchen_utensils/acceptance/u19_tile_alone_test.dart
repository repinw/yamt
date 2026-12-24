// U19: the same tile in "Worin kochst du?", tested on the tile alone.
//
// The tile takes `utensil`, `onTap` and `selected`; what a tap does is up to
// the caller.
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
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

    await photosShown(tester, 1);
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
        ),
      ]),
    );

    await tester.tap(find.text('Großer Topf'));
    await settle(tester, seconds: 1);

    expect(taps, 1);
    expect(find.text('Utensil bearbeiten'), findsNothing);
  });

  // The chosen state (K45 of Kochmodus): ring and check mark in the accent
  // colour, read by a screen reader.
  Finder ring(WidgetTester tester, Finder tile) => find.descendant(
    of: tile,
    matching: find.byWidgetPredicate((widget) {
      if (widget is! DecoratedBox) return false;
      final decoration = widget.decoration;
      return decoration is BoxDecoration &&
          decoration.border?.top.color ==
              FoodLabelColors.of(tester.element(tile)).accent;
    }),
  );

  Finder check(Finder tile) => find.descendant(
    of: tile,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Icon &&
          [
            Icons.check_circle_rounded,
            Icons.check_circle,
            Icons.check_rounded,
            Icons.check,
          ].contains(widget.icon),
    ),
  );

  Tristate read(WidgetTester tester, Finder tile) =>
      tester.getSemantics(tile).getSemanticsData().flagsCollection.isSelected;

  testWidgets('U19: two chosen tiles show ring and check mark at once and '
      'read as chosen', (tester) async {
    final handle = tester.ensureSemantics();
    try {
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
        ]),
      );

      for (final name in ['Großer Topf', 'Große Pfanne']) {
        final tile = tileOf(name);
        expect(ring(tester, tile), findsOneWidget, reason: '$name: a ring');
        expect(check(tile), findsOneWidget, reason: '$name: a check mark');
        expect(
          tester.widget<Icon>(check(tile)).color,
          FoodLabelColors.of(tester.element(tile)).accent,
          reason: '$name: the check mark in the accent colour',
        );
        expect(read(tester, tile), Tristate.isTrue, reason: name);
      }
    } finally {
      handle.dispose();
    }
  });

  testWidgets('U19: selected false shows neither ring nor check mark and '
      'reads as not chosen', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      final setup = await createSetup(tester);
      await openPage(
        tester,
        setup,
        rootBuilder: () => _row([
          KitchenUtensilTile(
            utensil: _utensil('a', 'Sieb', 300),
            onTap: () {},
            selected: false,
          ),
        ]),
      );

      final tile = tileOf('Sieb');
      expect(ring(tester, tile), findsNothing);
      expect(check(tile), findsNothing);
      expect(read(tester, tile), Tristate.isFalse);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('U19: selected null (as on the page "Utensilien") shows '
      'neither and reads as neither', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      final setup = await createSetup(tester);
      await openPage(
        tester,
        setup,
        rootBuilder: () => _row([
          KitchenUtensilTile(
            utensil: _utensil('a', 'Löffel', 50),
            onTap: () {},
          ),
        ]),
      );

      final tile = tileOf('Löffel');
      expect(ring(tester, tile), findsNothing);
      expect(check(tile), findsNothing);
      expect(read(tester, tile), Tristate.none);
    } finally {
      handle.dispose();
    }
  });
}
