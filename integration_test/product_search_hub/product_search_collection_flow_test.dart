import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_input_sheet.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_plan_button.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_collection_page.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_bar.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_footer.dart';

import '../../test/features/product_search_hub/acceptance/collect_scenario.dart';
import '../../test/features/product_search_hub/acceptance/search_hub_harness.dart';
import '../../test/features/product_search_hub/acceptance/search_hub_scenario.dart';
import '../../test/features/product_search_hub/support/fake_search_vorrat.dart';

const _appleCode = '4000000000100';
const _riceCode = '4000000000117';

Finder _row(String code) => find.byKey(Key('search_row_hit_$code'));

/// The plus of a hit row: the only icon button in it.
Finder _plusOf(String code) =>
    find.descendant(of: _row(code), matching: find.byType(IconButton));

Finder _collectedRows() => find.byWidgetPredicate((widget) {
  final key = widget.key;
  return key is ValueKey<String> && key.value.startsWith('collected_row_');
}, description: 'a row of the list (key collected_row_*)');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Essen: collect two foods with the plus, change one amount in '
      'the list, "Ins Tagebuch" enters both', (tester) async {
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
        hit(
          'Reis',
          brand: 'Uncle',
          code: _riceCode,
          serving: 160,
          nutrition: label(kcal: 117, fat: 0.3, carbs: 26, protein: 2.5),
        ),
      ],
    );

    await typeSearch(tester, 'Apfel');
    await tester.tap(_plusOf(_appleCode));
    await settle(tester);
    await typeSearch(tester, 'Reis');
    await tester.tap(_plusOf(_riceCode));
    await settle(tester);

    expect(find.byKey(ProductSearchCollectionBar.openListKey), findsOneWidget);
    expect(app.diary.entries, isEmpty, reason: 'nothing saved yet');

    await tester.tap(find.byKey(ProductSearchCollectionBar.openListKey));
    await settle(tester);
    expect(find.byType(ProductSearchCollectionPage), findsOneWidget);
    expect(_collectedRows(), findsNWidgets(2));

    await tester.tap(
      find.descendant(
        of: _collectedRows().first,
        matching: find.byType(TextButton),
      ),
    );
    await settle(tester);
    await tester.enterText(find.byKey(AppInputSheet.fieldKey), '180');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(AppInputSheet.submitKey));
    await settle(tester);

    await tester.tap(find.byKey(ProductSearchCollectionFooter.saveKey));
    await settle(tester);

    expect(app.diary.entries.map((e) => (e.name, e.consumedAmount)), [
      ('Apfel', 180.0),
      ('Reis', 160.0),
    ]);
    expect(find.byType(ProductSearchCollectionPage), findsNothing);
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Essen: collect two foods, "Planen" in the list plans both for '
      'today, the diary and the Vorrat stay, one "Rückgängig" removes both '
      'plans', (tester) async {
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
        hit(
          'Reis',
          brand: 'Uncle',
          code: _riceCode,
          serving: 160,
          nutrition: label(kcal: 117, fat: 0.3, carbs: 26, protein: 2.5),
        ),
      ],
    );
    final stockBefore = [
      for (final item in app.vorrat.items) (item.id, item.currentAmount),
    ];

    await typeSearch(tester, 'Apfel');
    await tester.tap(_plusOf(_appleCode));
    await settle(tester);
    await typeSearch(tester, 'Reis');
    await tester.tap(_plusOf(_riceCode));
    await settle(tester);
    await tester.tap(find.byKey(ProductSearchCollectionBar.openListKey));
    await settle(tester);
    expect(_collectedRows(), findsNWidgets(2));

    await tester.tap(find.byKey(EatPagePlanButton.planKey));
    await settle(tester);

    expect(
      app.planned.plans.map((plan) => (plan.name, plan.consumedAmount)),
      unorderedEquals([('Apfel', 90.0), ('Reis', 160.0)]),
      reason: 'both are planned with their amounts',
    );
    expect(app.diary.entries, isEmpty, reason: 'a plan is no diary entry');
    expect(
      [for (final item in app.vorrat.items) (item.id, item.currentAmount)],
      stockBefore,
      reason: 'a plan takes nothing from the Vorrat',
    );
    expect(find.byType(ProductSearchCollectionPage), findsNothing);
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');

    await tester.tap(
      find.descendant(
        of: find.byType(AppSnackBarView),
        matching: find.byKey(AppSnackBarCard.actionKey),
      ),
    );
    await settle(tester);

    expect(app.planned.plans, isEmpty, reason: 'one undo removes both');
    expect(tester.takeException(), isNull);
  });
}
