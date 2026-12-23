// D1: "Utensil löschen" asks first.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';
import 'rueckfrage_harness.dart';

Future<Setup> _open(WidgetTester tester) async {
  final setup = await createSetup(tester);
  final full = setup.seedPhoto(redJpeg(), id: 'pot-24');
  await seedPot24(tester, setup, imagePath: full);
  await openPage(tester, setup);
  expect(find.text(potName), findsOneWidget);
  return setup;
}

void expectDeleteQuestion(WidgetTester tester) => expectQuestion(
  tester,
  title: 'Topf 24 cm löschen?',
  deed: 'Utensil löschen',
  sentence: 'Name, Gewicht und Foto sind dann weg.',
  safe: safeKeep,
);

void main() {
  testWidgets('D1: "Utensil löschen" opens the question, nothing is gone yet', (
    tester,
  ) async {
    final setup = await _open(tester);

    await deleteFromEditSheet(tester);

    expectDeleteQuestion(tester);
    expect(await stored(tester, setup), hasLength(1));
    expect(find.text('Utensil gelöscht.'), findsNothing);
  });

  testWidgets('D1: the deed button deletes; "Rückgängig" brings it back '
      'with its photo', (tester) async {
    final setup = await _open(tester);
    await deleteFromEditSheet(tester);

    await tapDeed(tester);
    await settle(tester, seconds: 1);

    expect(await stored(tester, setup), isEmpty);
    expect(find.text('Utensil gelöscht.'), findsOneWidget);
    expect(find.text('Rückgängig'), findsOneWidget);

    await tester.tap(find.text('Rückgängig'));
    await settle(tester);

    final back = await stored(tester, setup);
    expect(back.single['name'], potName);
    expect(back.single['image_storage_path'], isNotNull);
    expect(find.text(potName), findsOneWidget);
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('D1: ${way.name} on the question keeps "Topf 24 cm" '
        'with its photo, and the edit sheet stays open unchanged', (
      tester,
    ) async {
      final setup = await _open(tester);
      await deleteFromEditSheet(tester);
      expectDeleteQuestion(tester);

      await leaveQuestionBy(tester, way);

      expect(find.text('Topf 24 cm löschen?'), findsNothing);
      expect(find.text('Utensil gelöscht.'), findsNothing);
      expect(
        find.text('Utensil bearbeiten'),
        findsOneWidget,
        reason: 'the edit sheet stays open, also without input',
      );
      expect(
        tester
            .widget<TextField>(find.widgetWithText(TextField, 'Name'))
            .controller
            ?.text,
        potName,
      );
      expect(
        tester
            .widget<TextField>(find.widgetWithText(TextField, 'Gewicht, leer'))
            .controller
            ?.text,
        '850',
      );
      expect(find.text('Utensil löschen'), findsOneWidget);
      expect(coverUrls(tester), isNotEmpty, reason: 'the photo still shows');
      final kept = await stored(tester, setup);
      expect(kept.single['image_storage_path'], isNotNull);
    });
  }

  testWidgets('D1: "Behalten" on a sheet with input keeps the sheet and the '
      'input', (tester) async {
    final setup = await _open(tester);
    await openEditSheet(tester, name: potName);
    await typeWeight(tester, '900');
    await tester.tap(find.text('Utensil löschen'));
    await settle(tester, seconds: 1);
    expectDeleteQuestion(tester);

    await leaveQuestionBy(tester, QuestionWayOut.safeButton);

    expect(find.text('Utensil bearbeiten'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.widgetWithText(TextField, 'Gewicht, leer'))
          .controller
          ?.text,
      '900',
      reason: 'the typed weight is still there',
    );
    expect((await stored(tester, setup)).single['weight_grams'], 850);
  });
}
