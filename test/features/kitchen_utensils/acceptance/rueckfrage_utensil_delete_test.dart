// D1: "Utensil löschen" asks first.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';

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
  row: 'Utensil löschen',
  sentence: 'Wir löschen das Utensil.',
);

void main() {
  testWidgets('D1: "Utensil löschen" opens the question, nothing is gone yet', (
    tester,
  ) async {
    final setup = await _open(tester);

    await cardMenu(tester, 'Utensil löschen');

    expectDeleteQuestion(tester);
    expect(await stored(tester, setup), hasLength(1));
    expect(find.text('Utensil gelöscht.'), findsNothing);
  });

  testWidgets('D1: tapping the row deletes; "Rückgängig" brings it back '
      'with its photo', (tester) async {
    final setup = await _open(tester);
    await cardMenu(tester, 'Utensil löschen');

    await tester.tap(find.byKey(AppChoiceSheet.choiceKey(0)));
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

  for (final way in Way.values) {
    testWidgets('D1: ${way.name} on the question keeps "Topf 24 cm" '
        'with its photo', (tester) async {
      final setup = await _open(tester);
      await cardMenu(tester, 'Utensil löschen');
      expectDeleteQuestion(tester);

      expect(await leaveBy(tester, way), isTrue);

      expect(find.text('Topf 24 cm löschen?'), findsNothing);
      expect(find.text('Utensil gelöscht.'), findsNothing);
      expect(find.text(potName), findsOneWidget);
      expect(coverUrls(tester).single, isNotNull);
      final kept = await stored(tester, setup);
      expect(kept.single['image_storage_path'], isNotNull);
    });
  }
}
