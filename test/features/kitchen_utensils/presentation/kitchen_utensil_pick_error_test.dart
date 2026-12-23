// A failed pick of a photo shows its error inside the sheet (a sheet on the
// root navigator hides snack bars).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_sheet.dart';

import '../acceptance/acceptance_harness.dart';

void main() {
  for (final (label, name) in [
    ('the camera', 'Foto machen'),
    ('the gallery', 'Aus der Galerie'),
  ]) {
    testWidgets('a failed pick from $label shows its error in the sheet', (
      tester,
    ) async {
      final setup = await createSetup(tester);
      await openPage(tester, setup);
      await openAddSheet(tester);
      setup.picker.error = Exception('no access');

      await tester.tap(find.text(name));
      await settle(tester, seconds: 1);

      expect(
        find.descendant(
          of: find.byType(KitchenUtensilSheet),
          matching: find.text('Foto konnte nicht ausgewählt werden.'),
        ),
        findsOneWidget,
      );
      expect(find.text('Utensil hinzufügen'), findsOneWidget);
    });
  }
}
