// D2: a photo that is added and removed again leaves the sheet as it was; a
// stored photo that is cleared is a change.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';
import 'rueckfrage_harness.dart';

Future<void> _pickPhoto(WidgetTester tester, Setup setup) async {
  setup.picker.next = aPhoto();
  await tester.tap(find.text('Foto hinzufügen'));
  await settle(tester, seconds: 1);
}

Future<void> _removePhoto(WidgetTester tester) async {
  await tester.tap(find.text('Foto entfernen'));
  await settle(tester, seconds: 1);
}

void main() {
  testWidgets('D2: a photo added and removed again on a new utensil closes '
      'without a question', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await tester.tap(find.byTooltip('Utensil hinzufügen'));
    await settle(tester, seconds: 1);
    await _pickPhoto(tester, setup);
    await _removePhoto(tester);

    await leaveBy(tester, Way.close);

    expect(questionIsOpen(), isFalse, reason: 'no question');
    expect(find.text('Utensil hinzufügen'), findsNothing);
  });

  testWidgets('D2: a photo added and removed again on a saved utensil '
      'without a photo closes without a question', (tester) async {
    final setup = await createSetup(tester);
    await seedPot24(tester, setup);
    await openPage(tester, setup);
    await openEditSheet(tester);
    await _pickPhoto(tester, setup);
    await _removePhoto(tester);

    await leaveBy(tester, Way.close);

    expect(questionIsOpen(), isFalse, reason: 'no question');
    expect(find.text('Utensil bearbeiten'), findsNothing);
  });

  testWidgets('D2: a stored photo that is cleared asks "Änderungen '
      'verwerfen?"', (tester) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg(), id: 'pot-24');
    await seedPot24(tester, setup, imagePath: full);
    await openPage(tester, setup);
    await openEditSheet(tester);
    await settle(tester, seconds: 1);
    await _removePhoto(tester);

    await leaveBy(tester, Way.close);

    expectQuestion(
      tester,
      title: 'Änderungen verwerfen?',
      deed: 'Verwerfen',
      sentence: 'Das Utensil bleibt, wie es war.',
      safe: safeContinue,
    );
  });
}
