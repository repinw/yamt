import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_lines_harness.dart';
import 'line_menu_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Color? colorOf(WidgetTester tester, Finder text) =>
      tester.widget<Text>(text).style?.color;

  group('K39 (Look): "wiegen" on a tile', () {
    for (final mise in [false, true]) {
      testWidgets(
        'K39: "wiegen" on a tile ${mise ? 'of "Mise en place"' : 'at a step'} '
        'has the colour of the weight text on the tile, not a warning',
        (tester) async {
          await openLines(
            tester,
            harness,
            lines: const ['1 Zwiebel'],
            foods: const ['Zwiebel'],
            settlements: [
              assigned({'onion': 1000}),
            ],
            stock: [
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
          );
          final tile = mise ? prepTile(0) : find.byKey(tileKey('line-0'));

          final state = find.descendant(
            of: tile,
            matching: textExactly('wiegen'),
          );
          final weight = find.descendant(
            of: tile,
            matching: find.textContaining('≈'),
          );
          expect(state, findsOneWidget);
          expect(weight, findsOneWidget);
          expect(colorOf(tester, state), isNotNull);
          expect(colorOf(tester, state), colorOf(tester, weight));
        },
      );
    }
  });

  // An old stored cooking (before 2026-12-25, P43): its Salz, Pfeffer, Wasser
  // and Prise lines were left out and said "zählt nicht mit". They stay
  // readable and read "nicht gewogen". No new cooking starts this way.
  group(
    'K40: a line of an old stored cooking that said "zählt nicht mit" reads '
    '"nicht gewogen"',
    () {
      const lines = ['Salz', 'Pfeffer', 'Wasser', '1 Prise Zimt'];

      Future<void> open(WidgetTester tester, {required bool mise}) => openLines(
        tester,
        harness,
        lines: lines,
        foods: const ['Salz', 'Pfeffer', 'Wasser', 'Zimt'],
        // An old start stored such a line as ignored, without a Vorrat item.
        settlements: [for (final _ in lines) const LineIgnored()],
        stock: const [],
        mise: mise,
      );

      // P43, K40, K78: on "Bereitlegen" such a tile says "nicht gewogen" too,
      // like at a step.
      for (final mise in [false, true]) {
        testWidgets(
          'K40, K78: ${mise ? 'on "Bereitlegen"' : 'at a step'} each tile '
          'says "nicht gewogen", with no weight and no "wiegen"',
          (tester) async {
            await open(tester, mise: mise);

            for (var i = 0; i < lines.length; i++) {
              final text = joined(
                tester,
                mise ? prepTile(i) : find.byKey(tileKey('line-$i')),
              );
              expect(text, contains('nicht gewogen'), reason: lines[i]);
              expect(text, isNot(contains('wiegen')), reason: lines[i]);
              expect(text, isNot(contains('≈')), reason: lines[i]);
              expect(text, isNot(contains('Gewicht fehlt')), reason: lines[i]);
              expect(text, isNot(contains('weggelassen')), reason: lines[i]);
            }
          },
        );
      }
    },
  );
}
