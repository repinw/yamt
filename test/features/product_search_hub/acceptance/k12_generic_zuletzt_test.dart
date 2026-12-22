// K12, K23, K33: a generic food that was eaten before stands in "Zuletzt"
// and takes its portion from its own saved data, without a network.
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_product_search_sources.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

/// The search source of a phone without network.
FakeOffProductSearchRepository get _noNetwork =>
    FakeOffProductSearchRepository(fails: true);

void main() {
  group('Zuletzt keeps the portions of a generic food', () {
    searchTest('K12: Apfel eaten before (150 g) stands in "Zuletzt" with '
        'its drawn icon', (tester) async {
      await openCollecting(
        tester,
        essen,
        vorrat: [
          await eatenBefore(serverApfel, name: 'Apfel', grams: 150),
        ],
        off: _noNetwork,
        offline: true,
      );

      expect(find.text('Zuletzt'), findsOneWidget);
      expect(rowOf('Apfel'), findsOneWidget);
      expect(drawnIconIn(rowOf('Apfel'), 'apfel'), findsOneWidget);
      expect(rowText(tester, rowOf('Apfel')), contains('58 kcal'));
    });

    searchTest('K23: Essen: the plus on the old Apfel takes 90 g, not the '
        '150 g eaten before, and needs no network', (tester) async {
      await openCollecting(
        tester,
        essen,
        vorrat: [
          await eatenBefore(serverApfel, name: 'Apfel', grams: 150),
        ],
        off: _noNetwork,
        offline: true,
      );
      await collect(tester, 'Apfel');

      expect(find.text('Apfel, 90 g'), findsOneWidget);
      expect(find.text('52 kcal'), findsOneWidget);
    });

    searchTest('K23: Essen: Reis, gekocht eaten before (300 g) takes '
        '160 g', (tester) async {
      await openCollecting(
        tester,
        essen,
        vorrat: [
          await eatenBefore(
            serverReisGekocht,
            name: 'Reis, gekocht',
            grams: 300,
          ),
        ],
        off: _noNetwork,
        offline: true,
      );
      await collect(tester, 'Reis, gekocht');

      expect(find.text('Reis, gekocht, 160 g'), findsOneWidget);
    });

    searchTest('K33: Vorrat: the plus on the old Apfel takes 1 Stück of '
        '125 g, and needs no network', (tester) async {
      await openCollecting(
        tester,
        ways['Vorrat']!,
        vorrat: [
          await eatenBefore(serverApfel, name: 'Apfel', grams: 150),
        ],
        off: _noNetwork,
        offline: true,
      );
      await collect(tester, 'Apfel');

      expect(find.text('1 Stück, 125 g'), findsOneWidget);
    });

    searchTest('K33: Vorrat: the old Reis, gekocht has no piece, the plus '
        'asks', (tester) async {
      await openCollecting(
        tester,
        ways['Vorrat']!,
        vorrat: [
          await eatenBefore(
            serverReisGekocht,
            name: 'Reis, gekocht',
            grams: 300,
          ),
        ],
        off: _noNetwork,
        offline: true,
      );
      await tester.tap(plusOf('Reis, gekocht'));
      await settle(tester);

      expect(find.text('Wie viel Reis, gekocht?'), findsOneWidget);
    });
  });
}
