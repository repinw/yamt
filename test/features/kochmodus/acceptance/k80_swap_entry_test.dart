// K80, K81: "Austauschen" in the menu of a line, from "Bereitlegen" (K80) and
// from "Optionen" of "Wiegen" (K81): "Welches nimmst du?" opens, a pick gives
// the tile the new name and "statt …" (K52), closing it changes nothing. It is
// offered on every line, also a left-out and a "nicht gewogen" one.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'line_menu_harness.dart';
import 'p13_pick_harness.dart' show PickSeams, pickOwn, pickSearchOverrides;
import 'prep_tiles_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open()
      ..extraOverrides = pickSearchOverrides(const PickSeams());
  });

  Future<void> open(
    WidgetTester tester, {
    bool mise = false,
    Set<String> notWeighed = const {},
    List<LineSettlement>? settlements,
  }) => openLines(
    tester,
    harness,
    lines: const ['800 g Spitzkohl', '1 Zwiebel'],
    foods: const ['Spitzkohl', 'Zwiebel'],
    settlements:
        settlements ??
        [
          assigned({'spitz': 800}),
          assigned({'onion': 1000}),
        ],
    stock: [
      stockItem('spitz', 5000).copyWith(name: 'Spitzkohl'),
      stockItem('kohl', 5000).copyWith(name: 'Chinakohl'),
      stockItem(
        'onion',
        6000,
        unit: InventoryAmountUnit.piece,
        scale: 1000,
        servingQuantity: 80,
        servingQuantityUnit: 'g',
      ).copyWith(name: 'Zwiebel'),
    ],
    mise: mise,
    notWeighed: notWeighed,
  );

  Finder tile(int i) => find.byKey(tileKey('line-$i'));

  Future<void> closePickWindow(WidgetTester tester) async {
    await tester.tapAt(const Offset(5, 5));
    await harness.idle(tester);
  }

  testWidgets('K80: on "Bereitlegen" "Austauschen" opens "Welches nimmst '
      'du?"; a pick gives the tile "Chinakohl" and "statt Spitzkohl"', (
    tester,
  ) async {
    await open(tester, mise: true);
    await openLineMenuOnMise(tester, harness, 'line-0');

    await tapLineEntry(tester, harness, 'Austauschen');

    expect(lineMenu, findsNothing);
    expect(find.byKey(pickWindowKey), findsOneWidget);
    await tester.tap(pickOwn('kohl'));
    await harness.idle(tester);

    expect(find.byKey(pickWindowKey), findsNothing);
    final text = joined(tester, prepTile(0));
    expect(text, contains('Chinakohl'));
    expect(text, contains('statt Spitzkohl'));
    expect((await stored(tester, harness)).swapOf('line-0'), 'Chinakohl');
  });

  testWidgets('K80: on "Bereitlegen" closing "Welches nimmst du?" without a '
      'pick changes nothing', (tester) async {
    await open(tester, mise: true);
    final before = await stored(tester, harness);
    await openLineMenuOnMise(tester, harness, 'line-0');
    await tapLineEntry(tester, harness, 'Austauschen');
    expect(find.byKey(pickWindowKey), findsOneWidget);

    await closePickWindow(tester);

    expect(find.byKey(pickWindowKey), findsNothing);
    expect(await stored(tester, harness), before);
    expect(joined(tester, prepTile(0)), isNot(contains('statt')));
  });

  testWidgets('K81: from "Optionen" "Austauschen" closes "Wiegen" and opens '
      '"Welches nimmst du?"; a pick gives "Chinakohl" and "statt '
      'Spitzkohl"', (tester) async {
    await open(tester);
    await tester.tap(tile(0));
    await harness.idle(tester);

    await tapLineEntry(tester, harness, 'Austauschen');

    expect(find.byType(KochmodusWeighSheet), findsNothing);
    expect(find.byKey(pickWindowKey), findsOneWidget);
    await tester.tap(pickOwn('kohl'));
    await harness.idle(tester);

    final text = joined(tester, tile(0));
    expect(text, contains('Chinakohl'));
    expect(text, contains('statt Spitzkohl'));
    expect((await stored(tester, harness)).swapOf('line-0'), 'Chinakohl');
  });

  testWidgets('K81: a number typed before "Austauschen" is not taken over, '
      'also when the window is closed', (tester) async {
    await open(tester);
    final before = await stored(tester, harness);
    await tester.tap(tile(0));
    await harness.idle(tester);
    await tester.tap(
      find.descendant(of: find.byType(BottomSheet), matching: find.text('5')),
    );
    await tester.pump();

    await tapLineEntry(tester, harness, 'Austauschen');
    await closePickWindow(tester);

    expect(find.byKey(pickWindowKey), findsNothing);
    expect(find.byType(KochmodusWeighSheet), findsNothing);
    expect(await stored(tester, harness), before);
  });

  testWidgets('K81: "×" of the menu leaves "Wiegen" open and "Austauschen" '
      'unused', (tester) async {
    await open(tester);
    final before = await stored(tester, harness);
    await tester.tap(tile(0));
    await harness.idle(tester);

    await openWeighOptions(tester, harness);
    expect(offers('Austauschen'), isTrue);
    await tester.tap(
      find.byKey(const ValueKey<String>('kochmodus-line-close')),
    );
    await harness.idle(tester);

    expect(find.byType(KochmodusWeighSheet), findsOneWidget);
    expect(find.byKey(pickWindowKey), findsNothing);
    expect(await stored(tester, harness), before);
  });

  group('K80: offered on every line', () {
    testWidgets('K80: on a left-out line "Austauschen" opens "Welches '
        'nimmst du?"; closed it changes nothing', (tester) async {
      await openPrep(tester, harness);
      final before = await stored(tester, harness);
      await openLineMenuOnMise(tester, harness, 'line-9');
      expect(offers('Austauschen'), isTrue);

      await tapLineEntry(tester, harness, 'Austauschen');

      expect(find.byKey(pickWindowKey), findsOneWidget);
      await closePickWindow(tester);
      expect(await stored(tester, harness), before);
      expect(joined(tester, prepTile(9)), contains('weggelassen'));
    });

    testWidgets('K80: on a "nicht gewogen" line "Austauschen" opens '
        '"Welches nimmst du?"; closed it changes nothing', (tester) async {
      await openPrep(tester, harness);
      final before = await stored(tester, harness);
      await openLineMenuOnMise(tester, harness, 'line-7');
      expect(offers('Austauschen'), isTrue);

      await tapLineEntry(tester, harness, 'Austauschen');

      expect(find.byKey(pickWindowKey), findsOneWidget);
      await closePickWindow(tester);
      expect(await stored(tester, harness), before);
      expect(joined(tester, prepTile(7)), contains('nicht gewogen'));
    });

    testWidgets('K81: from "Optionen" of a "nicht gewogen" line "Austauschen" '
        'opens "Welches nimmst du?"', (tester) async {
      await open(tester, notWeighed: {'line-0'});
      await tester.tap(tile(0));
      await harness.idle(tester);

      await tapLineEntry(tester, harness, 'Austauschen');

      expect(find.byKey(pickWindowKey), findsOneWidget);
    });
  });
}
