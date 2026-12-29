// SB2 of lib/core/widgets/CRITERIA.md (#1055) on a real page: the snack bar
// grows out of the bar of the eat page in one colour, without a seam.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';

import '../../home/acceptance/bar_geometry.dart' show expectOneSurface;
import 'eat_dock_handles.dart';
import 'unified_look_harness.dart';

void main() {
  for (final (label, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('SB2: $label, the card and the bar of the eat page are one '
        'surface', (tester) async {
      await pumpVorratPage(
        tester,
        items: [food('milch', 'Milch')],
        theme: theme,
      );
      await tester.tap(rowOf('milch'));
      await settle(tester);
      ScaffoldMessenger.of(tester.element(find.byKey(eatDockMainButtonKey)))
          .showAppSnackBar('Eintrag aktualisiert', onUndo: () async => true);
      await tester.pumpAndSettle();

      expect(find.byKey(eatDockMainButtonKey).hitTestable(), findsOneWidget);
      await expectOneSurface(tester, find.byType(AppSnackBarFloor).last);
    });
  }
}
