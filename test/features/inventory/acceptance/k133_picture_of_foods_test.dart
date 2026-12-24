import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart' show dockSettle;
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';
import 'eat_list_fixtures.dart';

// Source: K133 in lib/features/inventory/CRITERIA.md (#1062): the picture of a
// meal of several foods: tiles per number of foods, each a photo, else a
// drawn icon, else its first letter, 2 dp apart; the same on every page that
// shows the meal. The kind of a tile is read from the marker that follows the
// data of the food.

Rect _tile(WidgetTester tester, int index) =>
    tester.getRect(find.byKey(eatHeadTileKey(index)));

/// The tiles of the picture are [count], in the layout of the criterion.
void _expectTiles(WidgetTester tester, int count) {
  for (var i = 0; i < count.clamp(1, 4); i++) {
    expect(find.byKey(eatHeadTileKey(i)), findsOneWidget, reason: 'tile $i');
  }
  expect(
    find.byKey(eatHeadTileKey(count.clamp(1, 4))),
    findsNothing,
    reason: 'no tile beyond the first four, and no "+1"',
  );
  // The tiles fill the picture: 112 wide and 88 high above the kcal strip.
  final image = tester.getRect(find.byKey(eatHeadImageKey));
  var union = _tile(tester, 0);
  for (var i = 1; i < count.clamp(1, 4); i++) {
    union = union.expandToInclude(_tile(tester, i));
  }
  expect(union.width, closeTo(image.width, 1), reason: 'fill the width');
  expect(union.height, closeTo(image.height, 1), reason: 'fill the height');
  expect(image.height, closeTo(88, 1), reason: '88 high above the strip');
  expect(
    find.byKey(eatHeadKcalKey).evaluate().isNotEmpty,
    isTrue,
    reason: 'a tile is never under the kcal strip',
  );
  expect(
    tester.getRect(find.byKey(eatHeadKcalKey)).top,
    greaterThanOrEqualTo(union.bottom - 1),
  );
  const gap = 2.0;
  switch (count) {
    case 1:
      break;
    case 2:
      final a = _tile(tester, 0);
      final b = _tile(tester, 1);
      expect(a.top, closeTo(b.top, 1), reason: 'two halves side by side');
      expect(b.left - a.right, closeTo(gap, 1));
    case 3:
      final a = _tile(tester, 0);
      final b = _tile(tester, 1);
      final c = _tile(tester, 2);
      expect(a.top, closeTo(b.top, 1));
      expect(b.left - a.right, closeTo(gap, 1));
      expect(c.top - a.bottom, closeTo(gap, 1), reason: 'the third below');
      expect(c.width, closeTo(a.width + gap + b.width, 1), reason: 'wide');
    default:
      final a = _tile(tester, 0);
      final b = _tile(tester, 1);
      final c = _tile(tester, 2);
      final d = _tile(tester, 3);
      expect(a.top, closeTo(b.top, 1));
      expect(c.top, closeTo(d.top, 1));
      expect(b.left - a.right, closeTo(gap, 1));
      expect(d.left - c.left, closeTo(b.left - a.left, 1));
      expect(c.top - a.bottom, closeTo(gap, 1), reason: '2 x 2');
  }
}

void _expectKind(WidgetTester tester, int tile, String kind) {
  expect(
    find.descendant(
      of: find.byKey(eatHeadTileKey(tile)),
      matching: find.byKey(eatPictureKindKey(kind)),
    ),
    findsOneWidget,
    reason: 'tile $tile shows a $kind',
  );
}

void main() {
  setUpAll(loadAppFonts);

  group('K133: the cooked meal page, per number of foods', () {
    for (final count in [1, 2, 3, 4, 5]) {
      testWidgets('K133: $count food(s): the tiles of the criterion', (
        tester,
      ) async {
        phone(tester);
        mockImageCache(tester);
        await openMealPage(tester, chiliOf(count: count));
        expect(find.text('Chili sin Carne'), findsWidgets);
        _expectTiles(tester, count);
      });
    }

    testWidgets('K133: four foods: "K" on a tile (no photo, no icon), the '
        'photo of Mais, the drawn icons of tomato and onion', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openMealPage(tester, chiliOf());
      expect(find.text('Chili sin Carne'), findsWidgets);
      _expectKind(tester, 0, 'letter');
      expect(
        find.descendant(
          of: find.byKey(eatHeadTileKey(0)),
          matching: find.text('K'),
        ),
        findsOneWidget,
      );
      _expectKind(tester, 1, 'photo');
      _expectKind(tester, 2, 'icon');
      _expectKind(tester, 3, 'icon');
    });

    testWidgets('K133: an own photo of the meal wins over the tiles', (
      tester,
    ) async {
      phone(tester);
      mockImageCache(tester);
      await openMealPage(
        tester,
        chiliOf().copyWith(imageUrl: 'https://example.invalid/chili.jpg'),
      );
      expect(find.text('Chili sin Carne'), findsWidgets);
      expect(find.byKey(eatPictureKindKey('photo')), findsOneWidget);
      expect(find.byKey(eatHeadTileKey(0)), findsNothing);
    });

    testWidgets('K133: a meal with an open recipe row shows only its filled '
        'foods', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openMealPage(
        tester,
        chiliOf(count: 2).copyWith(pendingRecipeIngredients: ['Salz']),
      );
      expect(find.text('Chili sin Carne'), findsWidgets);
      _expectTiles(tester, 2);
    });
  });

  group('K133: the same on the other pages', () {
    testWidgets('K133: diary entry of the meal: four tiles', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openEntry(
        tester,
        chiliEntry(at: DateTime(2026, 12, 12, 12)),
        meals: [chiliOf()],
      );
      expect(find.text('Chili sin Carne'), findsWidgets);
      _expectTiles(tester, 4);
      _expectKind(tester, 0, 'letter');
      _expectKind(tester, 1, 'photo');
    });

    testWidgets('K133: plan page of portions of the meal: four tiles', (
      tester,
    ) async {
      phone(tester);
      mockImageCache(tester);
      await openPlan(
        tester,
        chiliEntry(at: DateTime(2026, 12, 13, 12)),
        meals: [chiliOf()],
      );
      expect(find.text('Chili sin Carne'), findsWidgets);
      _expectTiles(tester, 4);
    });

    testWidgets('K133: Kombinieren: the item first, then the added foods; a '
        'food I take out leaves the picture at once', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openKombinieren(tester, listItem(listFoods[0]), [
        listItem(listFoods[1]),
        listItem(listFoods[2]),
      ]);
      _expectTiles(tester, 3);
      _expectKind(tester, 0, 'letter');
      _expectKind(tester, 1, 'photo');
      _expectKind(tester, 2, 'icon');
      await tester.ensureVisible(find.byKey(eatIngredientRemoveKey('mais')));
      await tester.tap(find.byKey(eatIngredientRemoveKey('mais')));
      await dockSettle(tester);
      _expectTiles(tester, 2);
      _expectKind(tester, 1, 'icon');
    });

    testWidgets('K133: no tilted, overlapping pictures on Kombinieren: the '
        'tiles lie flat and do not overlap', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openKombinieren(tester, listItem(listFoods[0]), [
        listItem(listFoods[1]),
      ]);
      expect(_tile(tester, 0).overlaps(_tile(tester, 1)), isFalse);
    });
  });
}
