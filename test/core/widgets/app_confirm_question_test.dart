import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';

import '../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance/acceptance_harness.dart';

Future<Outcome<bool>> _open(WidgetTester tester) async {
  final outcome = Outcome<bool>();
  await pumpOpener(
    tester,
    onOpen: (context) => outcome.track(
      askConfirmation(
        context,
        title: 'Eintrag löschen?',
        deed: 'Löschen',
        consequence: 'Der Eintrag ist dann weg.',
      ).then((answer) => answer),
    ),
  );
  await tapOpen(tester);
  return outcome;
}

void main() {
  testWidgets('shows the question, the deed, its sentence and "Behalten"', (
    tester,
  ) async {
    final outcome = await _open(tester);

    expectQuestion(
      tester,
      title: 'Eintrag löschen?',
      deed: 'Löschen',
      sentence: 'Der Eintrag ist dann weg.',
      safe: safeKeep,
    );
    expect(outcome.done, isFalse);
  });

  testWidgets('the deed button returns true', (tester) async {
    final outcome = await _open(tester);

    await tapDeed(tester);

    expect(outcome.done, isTrue);
    expect(outcome.value, isTrue);
    expect(questionIsOpen(), isFalse);
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('leaving by ${way.name} returns false', (tester) async {
      final outcome = await _open(tester);

      await leaveQuestionBy(tester, way);

      expect(outcome.done, isTrue);
      expect(outcome.value, isFalse);
      expect(questionIsOpen(), isFalse);
    });
  }
}
