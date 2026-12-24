// K55 (kochmodus), G15 (core widgets), changed 2026-12-24: a line whose
// Vorrat item has no photo shows that item's icon, else the line's own drawn
// icon, else the letter. Phone test: "1 TL Curry" showed a spice jar while
// left out, and a grey "T" once "Test Curry" was chosen.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show BottomSheet;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'recipe_step_acceptance_harness.dart';

const _photo = 'https://example.test/curry.jpg';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Finder tile(int i) => find.byKey(tileKey('line-$i'));
  Finder row(int i) => find.byKey(ValueKey<String>('line-$i'));

  // Opens the cooking of "1 TL Curry" with [settlement], the server giving
  // the food [ownIcon] (`null`: no icon for it), at [where].
  Future<Finder> open(
    WidgetTester tester, {
    required LineSettlement settlement,
    required String? ownIcon,
    InventoryItem? item,
    String where = 'step',
  }) async {
    allowPhotos(tester);
    final server = FakeItemIconServer(answers: {'Curry': ownIcon});
    harness.extraOverrides = [iconServerOverride(server)];
    await openLines(
      tester,
      harness,
      lines: const ['1 TL Curry'],
      foods: const ['Curry'],
      settlements: [settlement],
      stock: [?item],
      mise: where == 'mise',
    );
    await pumpUntil(tester, () => server.askedNames.isNotEmpty);
    await harness.idle(tester);
    if (where == 'list') await tapText(tester, harness, 'Zutaten');
    return where == 'list' ? row(0) : tile(0);
  }

  InventoryItem curry({String? photo, String? icon}) {
    var item = stockItem('curry', 100).copyWith(name: 'Test Curry');
    if (photo != null) item = item.copyWith(imageUrl: photo);
    return icon == null ? item : withStoredIcon(item, icon);
  }

  for (final where in ['step', 'mise', 'list']) {
    group('K55 at "$where"', () {
      testWidgets('K55: no item chosen: the spice jar', (tester) async {
        final place = await open(
          tester,
          settlement: const LineIgnored(),
          ownIcon: 'gewuerz',
          where: where,
        );

        expect(iconIn(place, 'gewuerz'), findsOneWidget);
      });

      testWidgets('K55: "Test Curry" with a photo: that photo', (tester) async {
        final place = await open(
          tester,
          settlement: assigned({'curry': 3}),
          ownIcon: 'gewuerz',
          item: curry(photo: _photo),
          where: where,
        );

        final photo = find.descendant(
          of: place,
          matching: find.byType(AppCachedNetworkImage),
        );
        expect(photo, findsOneWidget);
        expect(tester.widget<AppCachedNetworkImage>(photo).imageUrl, _photo);
        await drainImageCache(tester);
      });

      testWidgets('K55: "Test Curry", no photo, with an icon: the icon of the '
          'item', (tester) async {
        final place = await open(
          tester,
          settlement: assigned({'curry': 3}),
          ownIcon: 'gewuerz',
          item: curry(icon: 'salz'),
          where: where,
        );

        expect(iconIn(place, 'salz'), findsOneWidget);
        expect(iconIn(place, 'gewuerz'), findsNothing);
      });

      testWidgets('K55: "Test Curry", no photo and no icon: the spice jar, '
          'not "T"', (tester) async {
        final place = await open(
          tester,
          settlement: assigned({'curry': 3}),
          ownIcon: 'gewuerz',
          item: curry(),
          where: where,
        );

        expect(iconIn(place, 'gewuerz'), findsOneWidget);
        expect(
          find.descendant(
            of: place,
            matching: find.byType(AppImagePlaceholder),
          ),
          findsNothing,
        );
      });

      testWidgets('K55: the same and the line has no icon either: the '
          'letter, as today', (tester) async {
        final place = await open(
          tester,
          settlement: assigned({'curry': 3}),
          ownIcon: null,
          item: curry(),
          where: where,
        );

        expect(
          find.descendant(
            of: place,
            matching: find.byType(AppImagePlaceholder),
          ),
          findsOneWidget,
        );
        expect(anyIconIn(place), findsNothing);
      });
    });
  }

  testWidgets('K55: leaving the line out and bringing it back does not change '
      'the picture, the item staying the same', (tester) async {
    final place = await open(
      tester,
      settlement: assigned({'curry': 3}),
      ownIcon: 'gewuerz',
      item: curry(),
    );
    final sheet = find.byType(BottomSheet);
    expect(iconIn(place, 'gewuerz'), findsOneWidget);

    await tester.tap(place);
    await harness.idle(tester);
    await tester.tap(
      find.descendant(of: sheet, matching: find.text('Weglassen')),
    );
    await harness.idle(tester);
    expect(iconIn(tile(0), 'gewuerz'), findsOneWidget, reason: 'left out');

    await tester.tap(tile(0));
    await harness.idle(tester);
    await tester.tap(
      find.descendant(of: sheet, matching: find.text('Doch dazugeben')),
    );
    await harness.idle(tester);

    expect(iconIn(tile(0), 'gewuerz'), findsOneWidget, reason: 'brought back');
    expect(
      find.descendant(of: tile(0), matching: find.byType(AppImagePlaceholder)),
      findsNothing,
    );
  });
}
