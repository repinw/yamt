import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_generic_values_page.dart';

import '../../test/features/product_search_hub/acceptance/generic_scenario.dart';
import '../../test/features/product_search_hub/acceptance/replace_sheet_support.dart';
import '../../test/features/product_search_hub/acceptance/search_hub_scenario.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('"Produkt ersetzen" opens the search as a sheet over the dimmed '
      'item page; a plain food shows its values, "Ersetzen" replaces the '
      'item and the sheet is gone (K68, K72, K74)', (tester) async {
    final app = await openReplace(tester, foods: [serverBanane]);

    expect(find.byKey(replaceSheetKey), findsOneWidget);
    expect(
      find.byKey(const Key('eat_item_action_replace'), skipOffstage: false),
      findsOneWidget,
      reason: 'the item page stands behind the sheet',
    );
    expect(
      find.byType(ModalBarrier),
      findsWidgets,
      reason: 'the item page is dimmed behind the sheet',
    );

    await typeSearch(tester, 'Banane');
    await tapRowName(tester, 'Banane');
    expect(find.byType(ProductSearchGenericValuesPage), findsOneWidget);
    expect(find.text('79 kcal'), findsOneWidget);

    await tapErsetzen(tester);

    expect(find.byKey(replaceSheetKey), findsNothing);
    expect(find.byType(ProductSearchGenericValuesPage), findsNothing);
    expect(app.itemOf('apfel-1').name, 'Banane');
    expect(app.itemOf('apfel-1').genericFood, isNotNull);
    expect(tester.takeException(), isNull);
  });
}
