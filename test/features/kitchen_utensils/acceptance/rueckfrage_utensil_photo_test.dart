// D2: a photo that is added and removed again leaves the sheet as it was; a
// stored photo that is cleared is a change.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';
import 'rueckfrage_harness.dart';

Future<void> _pickPhoto(WidgetTester tester, Setup setup) async {
  await pickFromGallery(tester, setup, aPhoto());
}

Future<void> _removePhoto(WidgetTester tester) => removePhoto(tester);

void main() {
  testWidgets('D2: a photo added and removed again on a new utensil closes '
      'without a question', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);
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
    await openEditSheet(tester, name: potName);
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
    await openEditSheet(tester, name: potName);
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

  testWidgets('D2: a stored photo that is cleared, then "Verwerfen": the '
      'utensil keeps its photo', (tester) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg(), id: 'pot-24');
    await seedPot24(tester, setup, imagePath: full);
    await openPage(tester, setup);
    await openEditSheet(tester, name: potName);
    await _removePhoto(tester);
    await leaveBy(tester, Way.close);

    await tapDeed(tester);
    await settle(tester, seconds: 1);

    expect(questionIsOpen(), isFalse);
    expect(find.text('Utensil bearbeiten'), findsNothing);
    expect(
      (await stored(tester, setup)).single['image_storage_path'],
      full,
      reason: 'the utensil keeps its photo',
    );
    expect(coverUrls(tester), hasLength(1), reason: 'the tile shows it');
    expect(find.text('Rückgängig'), findsNothing, reason: 'nothing deleted');
    expect(setup.fake.files, contains(full));
  });

  testWidgets('D2: a new photo from "Galerie" on a saved utensil asks '
      '"Änderungen verwerfen?"; "Verwerfen" keeps the old photo', (
    tester,
  ) async {
    final setup = await createSetup(tester);
    final full = setup.seedPhoto(redJpeg(), id: 'pot-24');
    await seedPot24(tester, setup, imagePath: full);
    await openPage(tester, setup);
    await openEditSheet(tester, name: potName);
    await pickFromGallery(tester, setup, blueJpeg());

    await leaveBy(tester, Way.close);

    expectQuestion(
      tester,
      title: 'Änderungen verwerfen?',
      deed: 'Verwerfen',
      sentence: 'Das Utensil bleibt, wie es war.',
      safe: safeContinue,
    );
    await tapDeed(tester);
    await settle(tester, seconds: 1);
    expect(
      (await stored(tester, setup)).single['image_storage_path'],
      full,
      reason: 'the utensil keeps its old photo',
    );
    expect(setup.pathOfBytes(blueJpeg()), isNull, reason: 'nothing uploaded');
  });

  testWidgets('D2: a photo taken with "Foto machen" counts as input like '
      'typing', (tester) async {
    final setup = await createSetup(tester);
    await openPage(tester, setup);
    await openAddSheet(tester);
    await takePhoto(tester, setup, aPhoto());

    await leaveBy(tester, Way.close);

    expectQuestion(
      tester,
      title: 'Utensil verwerfen?',
      deed: 'Verwerfen',
      sentence: 'Wir speichern das Utensil nicht.',
      safe: safeContinue,
    );
  });
}
