import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/home/presentation/widgets/inventory_add_actions.dart';

import 'action_panel_harness.dart';

void main() {
  for (final (locale, word) in [('de', 'Suche'), ('en', 'Search')]) {
    testWidgets('K22: the search entry of the add menu reads "$word"', (
      tester,
    ) async {
      await openActionPanel(
        tester,
        HomeTabPanel.vorrat,
        locale: Locale(locale),
      );

      expect(
        find.descendant(
          of: find.byKey(InventoryAddActionKeys.manualSearch),
          matching: find.text(word),
        ),
        findsOneWidget,
      );
      expect(find.text('Manuelle Suche'), findsNothing);
      expect(find.text('Manual search'), findsNothing);
    });
  }
}
