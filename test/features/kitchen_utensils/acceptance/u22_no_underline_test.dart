// U22: the grey buttons show no underline.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import 'acceptance_harness.dart';
import 'tile_harness.dart';

TextDecoration? _decorationOf(WidgetTester tester, String label) {
  final text = find.descendant(
    of: find.text(label),
    matching: find.byType(RichText),
  );
  expect(text, findsOneWidget, reason: 'the button "$label"');
  return tester.widget<RichText>(text).text.style?.decoration;
}

/// The page in the app's own theme, which underlines text buttons.
Future<void> _openThemed(WidgetTester tester, Setup setup) async {
  await tester.pumpWidget(buildApp(setup, theme: AppTheme.light()).widget);
  await settle(tester);
}

void main() {
  testWidgets('U22: "Hinzufügen" on the page is not underlined', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await _openThemed(tester, setup);

    expect(
      _decorationOf(tester, 'Hinzufügen'),
      isNot(TextDecoration.underline),
    );
  });

  testWidgets('U22: "Aus der Galerie" and "Anderes Foto" are not underlined', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await _openThemed(tester, setup);
    await openAddSheet(tester);

    expect(
      _decorationOf(tester, 'Aus der Galerie'),
      isNot(TextDecoration.underline),
    );
    await pickFromGallery(tester, setup, redJpeg());
    expect(
      _decorationOf(tester, 'Anderes Foto'),
      isNot(TextDecoration.underline),
    );
  });

  testWidgets('U22: "Utensil löschen" stays an underlined text button', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    await seedTile(tester, setup, id: 'a', name: 'Sieb', grams: 300);
    await _openThemed(tester, setup);
    await openEditSheet(tester, name: 'Sieb');

    expect(find.widgetWithText(TextButton, 'Utensil löschen'), findsOneWidget);
    expect(_decorationOf(tester, 'Utensil löschen'), TextDecoration.underline);
  });
}
