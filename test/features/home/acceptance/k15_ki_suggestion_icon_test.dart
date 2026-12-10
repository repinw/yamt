import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/home/presentation/widgets/inventory_add_actions.dart';

import '../../product_search_hub/acceptance/search_hub_harness.dart';
import 'action_panel_harness.dart';

void main() {
  testWidgets('K15: "KI-Vorschlag" in the Hinzufügen menu shows the KI icon', (
    tester,
  ) async {
    await openActionPanel(tester, HomeTabPanel.vorrat);
    expect(find.text('KI-Vorschlag'), findsOneWidget);
    expectKiIcon(find.byKey(InventoryAddActionKeys.ai));
  });
}
