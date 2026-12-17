// D2: leaving the utensil sheet with input asks first.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';

import 'acceptance_harness.dart';
import 'rueckfrage_harness.dart';

const _addTitle = 'Utensil hinzufügen';
const _editTitle = 'Utensil bearbeiten';

Future<Setup> _openAdd(WidgetTester tester) async {
  final setup = await createSetup(tester);
  await openPage(tester, setup);
  await tester.tap(find.byTooltip('Utensil hinzufügen'));
  await settle(tester, seconds: 1);
  expect(find.text(_addTitle), findsOneWidget);
  return setup;
}

Future<Setup> _openEdit(WidgetTester tester) async {
  final setup = await createSetup(tester);
  await seedPot24(tester, setup);
  await openPage(tester, setup);
  await openEditSheet(tester);
  expect(find.text(_editTitle), findsOneWidget);
  return setup;
}

Future<void> _typeName(WidgetTester tester) async {
  await tester.enterText(find.widgetWithText(TextField, 'Name'), potName);
  await tester.pump();
}

Future<void> _pickPhoto(WidgetTester tester, Setup setup) async {
  setup.picker.next = aPhoto();
  await tester.tap(find.text('Foto hinzufügen'));
  await settle(tester, seconds: 1);
}

Future<void> _weight(WidgetTester tester, String grams) async {
  await tester.enterText(find.widgetWithText(TextField, 'Gewicht (g)'), grams);
  await tester.pump();
}

void _expectAddQuestion(WidgetTester tester) => expectQuestion(
  tester,
  title: 'Utensil verwerfen?',
  row: 'Verwerfen',
  sentence: 'Wir speichern das Utensil nicht.',
);

void _expectEditQuestion(WidgetTester tester) => expectQuestion(
  tester,
  title: 'Änderungen verwerfen?',
  row: 'Verwerfen',
  sentence: 'Das Utensil bleibt, wie es war.',
);

/// Leaves the sheet by [way] and expects it closed with no question.
Future<void> _closesWithoutQuestion(
  WidgetTester tester,
  Way way,
  String title,
) async {
  if (!await leaveBy(tester, way)) return; // no X on this sheet
  expect(find.text(title), findsNothing, reason: 'the sheet stayed open');
  expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsNothing);
}

/// Leaves by [way] and expects the question [expectQuestionOf] to show.
Future<void> _asks(
  WidgetTester tester,
  Way way,
  void Function(WidgetTester) expectQuestionOf,
) async {
  if (!await leaveBy(tester, way)) return;
  expectQuestionOf(tester);
}

void main() {
  for (final way in Way.values) {
    group('D2 ${way.name}:', () {
      testWidgets('D2: add sheet with nothing typed closes, no question', (
        tester,
      ) async {
        await _openAdd(tester);
        await _closesWithoutQuestion(tester, way, _addTitle);
        expect(find.text('Utensil verwerfen?'), findsNothing);
      });

      testWidgets('D2: add sheet with a name asks "Utensil verwerfen?"', (
        tester,
      ) async {
        await _openAdd(tester);
        await _typeName(tester);
        await _asks(tester, way, _expectAddQuestion);
      });

      testWidgets('D2: add sheet with only a photo asks the same', (
        tester,
      ) async {
        final setup = await _openAdd(tester);
        await _pickPhoto(tester, setup);
        await _asks(tester, way, _expectAddQuestion);
      });

      testWidgets('D2: edit sheet with nothing changed closes, no question', (
        tester,
      ) async {
        await _openEdit(tester);
        await _closesWithoutQuestion(tester, way, _editTitle);
        expect(find.text('Änderungen verwerfen?'), findsNothing);
      });

      testWidgets('D2: edit sheet with weight 900 asks '
          '"Änderungen verwerfen?"', (tester) async {
        await _openEdit(tester);
        await _weight(tester, '900');
        await _asks(tester, way, _expectEditQuestion);
      });

      testWidgets('D2: edit sheet with weight 900 then 850 again closes, '
          'no question', (tester) async {
        await _openEdit(tester);
        await _weight(tester, '900');
        await _weight(tester, '850');
        await _closesWithoutQuestion(tester, way, _editTitle);
        expect(find.text('Änderungen verwerfen?'), findsNothing);
      });
    });
  }

  for (final way in Way.values) {
    testWidgets('D2: ${way.name} on the question keeps the sheet and my '
        'input', (tester) async {
      final setup = await _openAdd(tester);
      await _typeName(tester);
      await _pickPhoto(tester, setup);
      // The way out of the sheet is back; the way out of the question is
      // [way].
      await tester.binding.handlePopRoute();
      await settle(tester, seconds: 1);
      _expectAddQuestion(tester);

      expect(await leaveBy(tester, way), isTrue);

      expect(find.text('Utensil verwerfen?'), findsNothing);
      expect(find.text(_addTitle), findsOneWidget);
      expect(find.text(potName), findsOneWidget);
      expect(find.text('Foto ändern'), findsOneWidget);
    });
  }

  testWidgets('D2: "Verwerfen" on the add question closes both, saves '
      'nothing', (tester) async {
    final setup = await _openAdd(tester);
    await _typeName(tester);
    await tester.binding.handlePopRoute();
    await settle(tester, seconds: 1);
    _expectAddQuestion(tester);

    await tester.tap(find.byKey(AppChoiceSheet.choiceKey(0)));
    await settle(tester, seconds: 1);

    expect(find.text('Utensil verwerfen?'), findsNothing);
    expect(find.text(_addTitle), findsNothing);
    expect(await stored(tester, setup), isEmpty);
  });

  testWidgets('D2: "Verwerfen" on the edit question keeps the utensil as '
      'it was', (tester) async {
    final setup = await _openEdit(tester);
    await _weight(tester, '900');
    await tester.binding.handlePopRoute();
    await settle(tester, seconds: 1);
    _expectEditQuestion(tester);

    await tester.tap(find.byKey(AppChoiceSheet.choiceKey(0)));
    await settle(tester, seconds: 1);

    expect(find.text('Änderungen verwerfen?'), findsNothing);
    expect(find.text(_editTitle), findsNothing);
    expect((await stored(tester, setup)).single['weight_grams'], 850);
  });

  testWidgets('D2: saving closes the sheet without a question', (tester) async {
    final setup = await _openEdit(tester);
    await _weight(tester, '900');

    await tester.tap(find.widgetWithText(FilledButton, 'Bearbeiten'));
    await settle(tester);

    expect(find.text('Änderungen verwerfen?'), findsNothing);
    expect(find.text(_editTitle), findsNothing);
    expect((await stored(tester, setup)).single['weight_grams'], 900);
    // The snack bar of the update must not outlive the test.
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
        .clearSnackBars();
    await settle(tester, seconds: 1);
  });
}
