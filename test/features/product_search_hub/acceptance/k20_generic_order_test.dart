// K20: the order of the brand hits below a generic food.
import 'package:flutter_test/flutter_test.dart';

import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

void main() {
  group('K20 the groups below a generic food', () {
    searchTest('K20: "Apfel" with Apfel 58 kcal puts the five groups in '
        'order', (tester) async {
      final off = await serverWith(
        eaten: [serverApfel],
        hits: [
          // In a scrambled order of the search.
          hit('Apfel', brand: 'Bio Hof'),
          hit(
            'Apfel',
            brand: 'Edeka',
            size: '1 l',
            nutrition: fullLabel(39),
          ),
          hit('Apfel', brand: 'Rauch', size: '1 l', nutrition: fullLabel(50)),
          hit('Apfel', brand: 'Marks & Spencers', nutrition: fullLabel(591)),
          hit('Apfel', brand: 'Vergro', nutrition: fullLabel(52)),
        ],
      );
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Apfel');

      expect(rowOf('Apfel'), findsOneWidget, reason: 'the generic Apfel');
      expect(
        rowOrder(tester, [
          'Apfel',
          'Vergro',
          'Marks & Spencers',
          'Rauch',
          'Edeka',
          'Bio Hof',
        ]),
        ['Apfel', 'Vergro', 'Marks & Spencers', 'Rauch', 'Edeka', 'Bio Hof'],
      );
    });

    searchTest('K20: "Brot" with Brot 207 kcal: close, far, and a hit '
        'without brand that is not shown twice', (tester) async {
      final off = await serverWith(
        eaten: [serverBrot],
        hits: [
          hit('Brot', nutrition: fullLabel(420)),
          hit('Roggenbrot', nutrition: fullLabel(210)),
          hit('Brot', brand: 'Lieken', nutrition: fullLabel(219)),
        ],
      );
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Brot');

      expect(rowOf('Brot'), findsOneWidget, reason: 'the generic Brot');
      expect(
        rowOrder(tester, ['Brot', 'Lieken', 'Roggenbrot', 'Ohne Marke']),
        ['Brot', 'Lieken', 'Roggenbrot', 'Ohne Marke'],
      );
    });

    for (final (kcal, shown) in [
      (210.0, false),
      (269.0, false),
      (270.0, true),
      (420.0, true),
    ]) {
      searchTest('K20: "Brot" without brand, $kcal kcal, against Brot '
          '207 kcal is ${shown ? 'shown as "Ohne Marke"' : 'not shown'}', (
        tester,
      ) async {
        final off = await serverWith(
          eaten: [serverBrot],
          hits: [
            hit('Brot', brand: 'Lieken', nutrition: fullLabel(219)),
            hit('Brot', nutrition: fullLabel(kcal)),
          ],
        );
        await openSearch(tester, ways['Essen']!, off: off);
        await typeSearch(tester, 'Brot');

        expect(rowOf('Brot'), findsOneWidget, reason: 'the generic Brot');
        expect(rowOf('Lieken'), findsOneWidget, reason: 'the brand hit');
        expect(rowOf('Ohne Marke'), shown ? findsOneWidget : findsNothing);
      });
    }

    searchTest('K20: "Brot": "Toastbrot" without brand, 261 kcal, stands in '
        'group 1 with its name', (tester) async {
      final off = await serverWith(
        eaten: [serverBrot],
        hits: [
          hit('Brot', brand: 'Lieken', nutrition: fullLabel(145)),
          hit('Toastbrot', nutrition: fullLabel(261)),
          hit('Brot', nutrition: fullLabel(420)),
        ],
      );
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Brot');

      expect(rowOf('Brot'), findsOneWidget);
      expect(
        rowOrder(tester, ['Brot', 'Lieken', 'Toastbrot', 'Ohne Marke']),
        ['Brot', 'Lieken', 'Toastbrot', 'Ohne Marke'],
      );
    });

    searchTest('K20: "Knoblauch" with the generic Knoblauch 97 kcal: the '
        'name first inside group 1, Lidl in group 2', (tester) async {
      final off = await serverWith(
        eaten: [serverKnoblauch],
        hits: [
          hit('Garnelen Knoblauch', nutrition: fullLabel(95)),
          hit('Knoblauch', brand: 'Lidl', nutrition: fullLabel(142)),
          hit('Knoblauch', brand: 'Condy', nutrition: fullLabel(108)),
        ],
      );
      await openSearch(tester, ways['Essen']!, off: off);
      await typeSearch(tester, 'Knoblauch');

      expect(rowOf('Knoblauch'), findsOneWidget, reason: 'the generic one');
      expect(
        rowOrder(tester, [
          'Knoblauch',
          'Condy',
          'Garnelen Knoblauch',
          'Lidl',
        ]),
        ['Knoblauch', 'Condy', 'Garnelen Knoblauch', 'Lidl'],
      );
    });
  });
}
