// K14: the card on top of a typed search holds the own packs and then at most
// three generic foods; each way in asks the server for its own order.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';

import 'generic_scenario.dart';
import 'k62_a1_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

void main() {
  group('K14 the card on top', () {
    searchTest('K14: Essen, "Apfel" shows the card with Apfel alone, '
        'and no heading over it', (tester) async {
      final off = await serverWith(eaten: [serverApfel]);
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Apfel');

      expect(
        rowOf('Apfel'),
        findsOneWidget,
        reason: 'the generic food Apfel stands in the card',
      );
      expect(searchRows, findsOneWidget, reason: 'Apfel is the only row');
      expect(find.text('Meine Packung'), findsNothing);
      expect(find.text('Bestimmte Marke'), findsNothing);
      expectLines(tester, card: 'je 100 g/ml');
    });

    searchTest('K14 (A2): Essen, "Apfel" without a card (only a brand hit): '
        'no line above the card, the line "je 100 g/ml" at "Bestimmte Marke" '
        'only', (tester) async {
      await openSearch(
        tester,
        ways['Essen']!,
        off: await serverWith(
          hits: [foodHit('Apfel', brand: 'Vergro', nutrition: fullLabel(52))],
        ),
      );
      await typeSearch(tester, 'Apfel');

      expect(find.text('Bestimmte Marke'), findsOneWidget);
      expectLines(tester, card: null, brand: 'je 100 g/ml');
    });

    searchTest('K14: Essen, "Brot" with Bauernbrot in the Vorrat shows '
        'Bauernbrot, Brot, Toastbrot', (tester) async {
      final off = await serverWith(eaten: [serverBrot, serverToastbrot]);
      await openSearch(
        tester,
        ways['Essen']!,
        off: off,
        vorrat: [vorratFood('Bauernbrot', left: 320)],
      );
      await typeSearch(tester, 'Brot');

      for (final name in ['Bauernbrot', 'Brot', 'Toastbrot']) {
        expect(rowOf(name), findsOneWidget, reason: 'the row $name');
      }
      expect(searchRows, findsNWidgets(3));
      expect(rowOrder(tester, ['Bauernbrot', 'Brot', 'Toastbrot']), [
        'Bauernbrot',
        'Brot',
        'Toastbrot',
      ]);
      expect(find.text('Meine Packung'), findsNothing);
      expectLines(tester, card: 'je 100 g/ml');
    });

    searchTest('K14: the page shows never more than three generic foods, '
        'in the order of the server', (tester) async {
      final off = await serverWith(
        eaten: [
          serverBrot,
          serverToastbrot,
          serverFiller('Vollkornbrot'),
          serverFiller('Roggenbrot'),
          serverFiller('Knäckebrot'),
        ],
      );
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Brot');

      expect(rowOrder(tester, ['Brot', 'Toastbrot', 'Vollkornbrot']), [
        'Brot',
        'Toastbrot',
        'Vollkornbrot',
      ]);
      expect(rowOf('Roggenbrot'), findsNothing);
      expect(rowOf('Knäckebrot'), findsNothing);
      expect(searchRows, findsNWidgets(3));
    });

    for (final (way, order, first, second) in [
      ('Essen', GenericFoodOrder.eaten, 'Reis, gekocht', 'Reis, roh'),
      ('Kombinieren', GenericFoodOrder.eaten, 'Reis, gekocht', 'Reis, roh'),
      ('Vorrat', GenericFoodOrder.raw, 'Reis, roh', 'Reis, gekocht'),
    ]) {
      searchTest('K14: $way asks the server for the order "${order.name}" '
          'and shows $first above $second', (tester) async {
        final off = await serverWith(
          eaten: [serverReisGekocht, serverReisRoh],
          raw: [serverReisRoh, serverReisGekocht],
        );
        await openSearch(tester, ways[way]!, off: off);
        await typeSearch(tester, 'Reis');

        expect(
          off.askedOrders,
          isNotEmpty,
          reason: 'the search asks for generic foods',
        );
        expect(off.askedOrders.toSet(), {order});
        expect(rowOrder(tester, [first, second]), [first, second]);
        expect(rowOf(first), findsOneWidget);
        expect(rowOf(second), findsOneWidget);
      });
    }

    searchTest('K14: Beleg asks the server for the order "raw" and shows '
        'Reis, roh above Reis, gekocht', (tester) async {
      final off = await serverWith(
        eaten: [serverReisGekocht, serverReisRoh],
        raw: [serverReisRoh, serverReisGekocht],
      );
      await openSearch(tester, beleg('REIS'), off: off);
      await typeSearch(tester, 'Reis');

      expect(off.askedOrders, isNotEmpty);
      expect(off.askedOrders.toSet(), {GenericFoodOrder.raw});
      expect(rowOrder(tester, ['Reis, roh', 'Reis, gekocht']), [
        'Reis, roh',
        'Reis, gekocht',
      ]);
    });
  });
}
