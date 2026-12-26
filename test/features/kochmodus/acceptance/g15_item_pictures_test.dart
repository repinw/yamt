// G15 for the tiles and the rows of the cooking page (core widgets G15, the
// section note of "Kochschritt mit Zutaten" in CRITERIA.md, #967): a line with
// a chosen Vorrat item shows that item's photo, else that item's icon; a line
// with no item chosen shows the drawn icon of its food, else its letter.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'line_menu_harness.dart';
import 'recipe_step_acceptance_harness.dart';

const _photo = 'https://example.test/nudeln.jpg';

void main() {
  late KochmodusCookingHarness harness;
  late FakeItemIconServer server;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
    // The server would answer `butter` for "Zwiebel": only the chosen item
    // can give `zwiebel`.
    server = FakeItemIconServer(
      answers: const {'Nudeln': 'reis', 'Zwiebel': 'butter', 'Mais': 'mais'},
    );
    harness.extraOverrides = [iconServerOverride(server)];
  });

  Future<void> open(WidgetTester tester, {bool mise = false}) async {
    allowPhotos(tester);
    await openLines(
      tester,
      harness,
      lines: const ['200 g Nudeln', '1 Zwiebel', '1 Dose Mais'],
      foods: const ['Nudeln', 'Zwiebel', 'Mais'],
      settlements: [
        assigned({'noodles': 200}),
        assigned({'red-onions': 1000}),
        const LineIgnored(),
      ],
      stock: [
        stockItem('noodles', 800).copyWith(name: 'Nudeln', imageUrl: _photo),
        withStoredIcon(
          stockItem(
            'red-onions',
            6000,
            unit: InventoryAmountUnit.piece,
            scale: 1000,
            servingQuantity: 80,
            servingQuantityUnit: 'g',
          ).copyWith(name: 'Rote Zwiebeln'),
          'zwiebel',
        ),
      ],
      mise: mise,
    );
    await pumpUntil(tester, () => server.askedNames.isNotEmpty);
    await harness.idle(tester);
  }

  void expectPictures(WidgetTester tester, Finder Function(int) place) {
    // Nudeln: the chosen item's photo.
    final photo = find.descendant(
      of: place(0),
      matching: find.byType(AppCachedNetworkImage),
    );
    expect(photo, findsOneWidget, reason: 'the photo of the chosen Nudeln');
    expect(tester.widget<AppCachedNetworkImage>(photo).imageUrl, _photo);
    // Zwiebel: the chosen item has no photo, so its own icon, not the food's.
    expect(iconIn(place(1), 'zwiebel'), findsOneWidget);
    expect(iconIn(place(1), 'butter'), findsNothing);
    expect(
      find.descendant(
        of: place(1),
        matching: find.byType(AppCachedNetworkImage),
      ),
      findsNothing,
    );
    // Mais: nothing chosen, so the drawn icon of the food, no photo.
    expect(iconIn(place(2), 'mais'), findsOneWidget);
    expect(
      find.descendant(
        of: place(2),
        matching: find.byType(AppCachedNetworkImage),
      ),
      findsNothing,
    );
  }

  Finder tile(int i) => find.byKey(tileKey('line-$i'));
  Finder row(int i) => find.byKey(ValueKey<String>('line-$i'));

  testWidgets(
    'G15: the tiles at a step show the photo, the icon of the item and '
    'the icon of the food',
    (tester) async {
      await open(tester);

      expectPictures(tester, tile);
      await drainImageCache(tester);
    },
  );

  testWidgets(
    'G15: the tiles on "Mise en place" show the photo, the icon of the item '
    'icon and the icon of the food',
    (tester) async {
      await open(tester, mise: true);

      expectPictures(tester, prepTile);
      await drainImageCache(tester);
    },
  );

  testWidgets(
    'G15: the rows of "Zutaten" show the photo, the icon of the item and '
    'the icon of the food',
    (tester) async {
      await open(tester);
      await tapText(tester, harness, 'Zutaten');

      expectPictures(tester, row);
      await drainImageCache(tester);
    },
  );
}
