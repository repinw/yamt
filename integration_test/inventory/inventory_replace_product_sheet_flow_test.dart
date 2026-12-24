import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/features/product_search_hub/acceptance/generic_scenario.dart';
import '../../test/features/product_search_hub/acceptance/replace_sheet_support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('"Produkt ersetzen" opens the search as a sheet over the dimmed '
      'item page; a tap on a plain food asks the short question, "Abbrechen" '
      'leaves the sheet as it was, "Ersetzen" replaces the item, and the '
      'sheet and the item page close (K68, K72, K74)', (tester) async {
    final app = await openReplace(tester, foods: [serverBanane]);

    expect(find.byKey(replaceSheetKey), findsOneWidget);
    expect(itemPage, findsOneWidget, reason: 'the item page stands behind');
    expect(
      find.byType(ModalBarrier),
      findsWidgets,
      reason: 'the item page is dimmed behind the sheet',
    );

    await tapGenericRow(tester, 'Banane');
    expect(replaceQuestion, findsOneWidget);
    expect(find.byKey(replaceSheetKey), findsOneWidget, reason: 'no page');
    expect(app.itemOf('apfel-1').name, 'Apfel', reason: 'not replaced yet');

    await tapQuestionAbbrechen(tester);
    expect(replaceQuestion, findsNothing);
    expect(find.byKey(replaceSheetKey), findsOneWidget);
    expect(app.itemOf('apfel-1').name, 'Apfel', reason: 'cancel replaces none');

    await tapRowName(tester, 'Banane');
    await tapQuestionErsetzen(tester);

    expect(replaceQuestion, findsNothing);
    expect(find.byKey(replaceSheetKey), findsNothing);
    expect(itemPage, findsNothing, reason: "the item's page closed too");
    expect(app.itemOf('apfel-1').name, 'Banane');
    expect(app.itemOf('apfel-1').genericFood, isNotNull);
    expect(tester.takeException(), isNull);
  });
}
