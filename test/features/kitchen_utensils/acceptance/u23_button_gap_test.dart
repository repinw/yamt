// U23: the green button stands clear of the fields.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import 'acceptance_harness.dart';
import 'tile_harness.dart';

/// The gap from the fields to the green button is at least the gap from the
/// photo part, which ends with [photoButton], to the fields.
void _expectClearOfFields(WidgetTester tester, String photoButton) {
  final photo = tester.getRect(
    find.ancestor(
      of: find.text(photoButton),
      matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
    ),
  );
  final name = tester.getRect(find.widgetWithText(TextField, 'Name'));
  final weight = tester.getRect(find.widgetWithText(TextField, 'Leer, in g'));
  final save = tester.getRect(find.byType(FilledButton).last);
  final fieldsBottom = name.bottom > weight.bottom
      ? name.bottom
      : weight.bottom;

  expect(
    save.top - fieldsBottom,
    greaterThanOrEqualTo(name.top - photo.bottom - 0.5),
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

    _expectClearOfFields(tester, 'Aus der Galerie');
  });

  testWidgets('U23: in "Utensil bearbeiten"', (tester) async {
    final setup = await createSetup(tester);
    await seedTile(tester, setup, id: 'a', name: 'Sieb', grams: 300);
    await _openThemed(tester, setup);
    await openEditSheet(tester, name: 'Sieb');

    _expectClearOfFields(tester, 'Anderes Foto');
  });
}
