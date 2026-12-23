// U26: the sheet stays whole with the keyboard and at large text.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import 'acceptance_harness.dart';
import 'rueckfrage_harness.dart';
import 'sheet_harness.dart';

/// Fails when [finder] is not wholly inside the visible area.
void _expectVisible(WidgetTester tester, Finder finder, Rect area, String of) {
  expect(finder, findsOneWidget, reason: '$of is there');
  final rect = tester.getRect(finder);
  expect(rect.top, greaterThanOrEqualTo(area.top - 0.5), reason: '$of top');
  expect(
    rect.bottom,
    lessThanOrEqualTo(area.bottom + 0.5),
    reason: '$of stands above the keyboard',
  );
  expect(rect.left, greaterThanOrEqualTo(area.left - 0.5), reason: '$of left');
  expect(rect.right, lessThanOrEqualTo(area.right + 0.5), reason: '$of right');
}

void _expectAllVisible(
  WidgetTester tester, {
  required String title,
  required String save,
  String? delete,
}) {
  final area = visibleArea(tester, keyboard: 300);
  _expectVisible(tester, find.text(title), area, 'the title');
  _expectVisible(tester, find.byKey(AppSheet.closeKey), area, 'the X');
  _expectVisible(tester, photoSquare(), area, 'the square');
  _expectVisible(tester, nameField(), area, '"Name"');
  _expectVisible(tester, weightField(), area, '"Gewicht, leer"');
  _expectVisible(tester, buttonOf('Foto machen'), area, '"Foto machen"');
  _expectVisible(tester, buttonOf('Galerie'), area, '"Galerie"');
  _expectVisible(tester, greenButton(save), area, '"$save"');
  if (delete != null) {
    _expectVisible(tester, find.text(delete), area, '"$delete"');
  }
  final gap =
      tester.getRect(photoSquare()).top -
      tester.getRect(find.text(title)).bottom;
  expect(
    gap,
    greaterThanOrEqualTo(4),
    reason:
        'the square is not stuck to '
        'the title',
  );
}

void main() {
  testWidgets('U26: "Utensil hinzufügen" at 1.0 with a 300 dp keyboard shows '
      'everything at once', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    openKeyboard(tester);
    await openAddSheet(tester);
    await tester.tap(nameField());
    await settle(tester, seconds: 1);

    _expectAllVisible(tester, title: 'Utensil hinzufügen', save: 'Hinzufügen');
    expect(tester.takeException(), isNull);
  });

  testWidgets('U26: "Utensil bearbeiten" at 1.0 with a 300 dp keyboard shows '
      'everything, "Utensil löschen" too', (tester) async {
    final setup = await createSetup(tester);
    await seedPot24(tester, setup);
    await openPage(tester, setup);
    openKeyboard(tester);
    await openEditSheet(tester, name: potName);
    await tester.tap(weightField());
    await settle(tester, seconds: 1);

    _expectAllVisible(
      tester,
      title: 'Utensil bearbeiten',
      save: 'Speichern',
      delete: 'Utensil löschen',
    );
    expect(tester.takeException(), isNull);
  });

  for (final keyboard in [false, true]) {
    testWidgets('U26: "Utensil hinzufügen" at 2.0, keyboard '
        '${keyboard ? 'open' : 'closed'}: every field and button can be '
        'reached and reads whole; it can be filled in and saved', (
      tester,
    ) async {
      final setup = await createSetup(tester);
      await openPage(tester, setup, textScale: 2);
      if (keyboard) openKeyboard(tester);
      await openAddSheet(tester);

      for (final label in ['Foto machen', 'Galerie']) {
        final text = find.text(label);
        expect(text, findsOneWidget, reason: '"$label" is there');
        await tester.ensureVisible(text);
        await tester.pump();
        expect(
          tester.getRect(text).bottom,
          lessThanOrEqualTo(
            visibleArea(tester, keyboard: keyboard ? 300 : 0).bottom + 0.5,
          ),
          reason: '"$label" can be reached',
        );
        expect(
          find.descendant(
            of: find.text(label),
            matching: find.byType(RichText),
          ),
          findsOneWidget,
        );
        expect(find.textContaining('…'), findsNothing, reason: 'reads whole');
      }
      await typeName(tester, 'Sieb');
      await typeWeight(tester, '300');
      final save = greenButton('Hinzufügen');
      await tester.ensureVisible(save);
      await tester.pump();
      await tester.tap(save);
      await settle(tester);

      expect(find.text('Utensil hinzufügen'), findsNothing);
      final saved = await tester.runAsync(setup.storedUtensils);
      expect(saved, hasLength(1));
      expect(tester.takeException(), isNull);
    });
  }
}
