// While a taken or picked photo is still being prepared, the sheet neither
// saves without it nor drops it unasked.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../acceptance/acceptance_harness.dart';
import '../acceptance/rueckfrage_harness.dart';
import '../acceptance/sheet_harness.dart';

Finder _saveButton() => find.widgetWithText(FilledButton, 'Hinzufügen').last;

bool _saveEnabled(WidgetTester tester) =>
    tester.widget<FilledButton>(_saveButton()).onPressed != null;

/// Opens the add sheet, types a name and a weight, and starts a pick from
/// "Galerie" that stays pending.
Future<Completer<void>> _startPendingPick(
  WidgetTester tester,
  Setup setup,
) async {
  await openPage(tester, setup);
  await openAddSheet(tester);
  await typeName(tester, 'Sieb');
  await typeWeight(tester, '300');
  final hold = Completer<void>();
  setup.picker
    ..hold = hold
    ..next = redJpeg();
  await tester.tap(find.text('Galerie'));
  await tester.pump(const Duration(milliseconds: 300));
  return hold;
}

void main() {
  for (final (label, button) in [
    ('the gallery', 'Galerie'),
    ('the camera', 'Foto machen'),
  ]) {
    testWidgets('while a photo from $label is prepared, saving is off', (
      tester,
    ) async {
      final setup = await createSetup(tester);
      await openPage(tester, setup);
      await openAddSheet(tester);
      await typeName(tester, 'Sieb');
      await typeWeight(tester, '300');
      final hold = Completer<void>();
      setup.picker
        ..hold = hold
        ..next = redJpeg();

      await tester.tap(find.text(button));
      await tester.pump(const Duration(milliseconds: 300));

      expect(_saveEnabled(tester), isFalse, reason: 'save waits for photo');
      hold.complete();
      await settle(tester, seconds: 1);
    });
  }

  testWidgets('while a photo is prepared, a close attempt asks', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final hold = await _startPendingPick(tester, setup);
    // Only the pending photo counts here, as much as the typed text does;
    // so the sheet is the one of an untouched name too.
    await tester.enterText(nameField(), '');
    await tester.enterText(weightField(), '');
    await tester.pump();

    await leaveBy(tester, Way.close);

    expect(questionIsOpen(), isTrue, reason: 'a photo is on its way');
    hold.complete();
    await settle(tester, seconds: 1);
  });

  testWidgets('after the photo is ready, saving returns the photo', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final hold = await _startPendingPick(tester, setup);

    hold.complete();
    await settle(tester, seconds: 1);
    expect(_saveEnabled(tester), isTrue, reason: 'save is on again');
    await tester.tap(_saveButton());
    await settle(tester);
    await settleUntilSmallPicture(tester, setup, redJpeg());

    final saved = await stored(tester, setup);
    expect(saved.single['image_storage_path'], isNotNull, reason: 'photo');
  });

  testWidgets('after a cancelled pick, saving works again', (tester) async {
    final setup = await createSetup(tester);
    final hold = await _startPendingPick(tester, setup);
    setup.picker.next = null;

    hold.complete();
    await settle(tester, seconds: 1);

    expect(_saveEnabled(tester), isTrue, reason: 'save is on again');
    await tester.tap(_saveButton());
    await settle(tester);
    final saved = await stored(tester, setup);
    expect(saved.single['name'], 'Sieb');
    expect(saved.single['image_storage_path'], isNull);
  });

  testWidgets('after a cancelled pick, an untouched sheet closes without a '
      'question', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);
    final hold = Completer<void>();
    setup.picker
      ..hold = hold
      ..next = null;
    await tester.tap(find.text('Galerie'));
    await tester.pump(const Duration(milliseconds: 300));

    hold.complete();
    await settle(tester, seconds: 1);
    await leaveBy(tester, Way.close);

    expect(questionIsOpen(), isFalse, reason: 'nothing was entered');
    expect(find.text('Utensil hinzufügen'), findsNothing);
  });
}
