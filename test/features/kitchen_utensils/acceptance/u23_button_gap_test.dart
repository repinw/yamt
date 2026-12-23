// U23: the green button stands clear of the fields.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';

import 'acceptance_harness.dart';
import 'sheet_harness.dart';
import 'tile_harness.dart';

/// Under the grey buttons "Foto machen" and "Galerie" there is at least the
/// gap between the square photo and the grey buttons before the green
/// button (U23).
void _expectClear(WidgetTester tester, String green) {
  final square = tester.getRect(photoSquare());
  final grey = tester.getRect(buttonOf('Foto machen'));
  final save = tester.getRect(greenButton(green));

  expect(
    save.top - grey.bottom,
    greaterThanOrEqualTo(grey.top - square.bottom - 0.5),
    reason:
        'the green button stands as clear of the grey ones as they of '
        'the photo',
  );
}

/// The page in the app's own theme, with its fields and buttons.
Future<void> _openThemed(WidgetTester tester, Setup setup) async {
  await tester.pumpWidget(buildApp(setup, theme: AppTheme.light()).widget);
  await settle(tester);
}

void main() {
  testWidgets('U23: in "Utensil hinzufügen"', (tester) async {
    final setup = await createSetup(tester);
    await _openThemed(tester, setup);
    await openAddSheet(tester);

    _expectClear(tester, 'Hinzufügen');
  });

  testWidgets('U23: in "Utensil bearbeiten"', (tester) async {
    final setup = await createSetup(tester);
    await seedTile(tester, setup, id: 'a', name: 'Sieb', grams: 300);
    await _openThemed(tester, setup);
    await openEditSheet(tester, name: 'Sieb');

    _expectClear(tester, 'Speichern');
  });
}
