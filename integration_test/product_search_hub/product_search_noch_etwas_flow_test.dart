// K52 (round 5, A3): the first food is an AI estimate, so it has no plus.
// "Noch etwas" on its page puts it into the collection, the search shows the
// bar with count 1, the plus on "Apfel" joins it, and "Ins Tagebuch" in the
// bar saves both. Needs the key 'eat_page_more_button' on the new button.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_bar.dart';

import '../../test/features/inventory/acceptance/eat_dock_handles.dart'
    show eatDockMainButtonKey;
import '../../test/features/product_search_hub/acceptance/acceptance_harness.dart';
import '../../test/features/product_search_hub/acceptance/collect_scenario.dart';
import '../../test/features/product_search_hub/acceptance/search_hub_scenario.dart';
import '../../test/features/product_search_hub/support/fake_search_vorrat.dart';

const _appleCode = '4000000000100';
const _moreKey = Key('eat_page_more_button');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Essen: the AI estimate first, "Noch etwas", the plus on '
      '"Apfel", "Ins Tagebuch" saves both', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      hits: [
        hit(
          'Apfel',
          brand: 'Vergro',
          code: _appleCode,
          serving: 90,
          nutrition: label(kcal: 58, fat: 0.2, carbs: 12, protein: 0.3),
        ),
      ],
      moreOverrides: [
        foodEstimateRepositoryProvider.overrideWithValue(
          const FixedEstimates('Gemischter Salat'),
        ),
      ],
    );

    await askTheAi(tester);
    expect(find.byKey(_moreKey), findsOneWidget, reason: 'the page has it');
    expect(
      find.byKey(eatDockMainButtonKey),
      findsOneWidget,
      reason: 'the main button',
    );
    await tester.tap(find.byKey(_moreKey));
    await settle(tester);

    expect(find.byKey(ProductSearchCollectionBar.openListKey), findsOneWidget);
    expect(app.diary.entries, isEmpty, reason: 'nothing saved yet');

    await typeSearch(tester, 'Apfel');
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('search_row_hit_$_appleCode')),
        matching: find.byType(IconButton),
      ),
    );
    await settle(tester);

    await tester.tap(find.byKey(ProductSearchCollectionBar.saveKey));
    await settle(tester);

    expect(app.diary.entries.map((entry) => entry.name), [
      'Gemischter Salat',
      'Apfel',
    ]);
    expect(find.byKey(ProductSearchCollectionBar.saveKey), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
