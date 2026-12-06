import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/home_shell_menu_button.dart';

import 'acceptance/acceptance_harness.dart';

void main() {
  final menu = find.byKey(HomeShellMenuButton.buttonKey);

  // #1021: the menu button stands at the same place on every tab, 12 dp from
  // the left edge and 6 dp from the top, in a header that is 68 dp high.
  for (final tab in AcceptanceTab.values) {
    testWidgets('menu button of ${tab.name} sits at left 12 and top 6', (
      tester,
    ) async {
      await pumpHomeShell(tester, tab: tab);

      expect(menu, findsOneWidget);
      expect(tester.getTopLeft(menu), const Offset(12, 6));
    });
  }

  testWidgets('menu button does not move when the tab changes', (tester) async {
    final positions = <Offset>[];
    for (final tab in AcceptanceTab.values) {
      await pumpHomeShell(tester, tab: tab);
      positions.add(tester.getTopLeft(menu));
    }

    expect(positions.toSet(), hasLength(1));
  });
}
