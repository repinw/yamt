import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/household/presentation/widgets/household_confirm_dialog.dart';

import '../../../../core/widgets/acceptance/acceptance_harness.dart';
import '../../../../helpers/rueckfrage_confirm_dialog_utils.dart';

Future<Outcome<bool>> _open(WidgetTester tester) async {
  final outcome = Outcome<bool>();
  setScreen(tester);
  await pumpOpener(
    tester,
    onOpen: (context) => outcome.track(
      showHouseholdConfirmDialog(
        context,
        title: 'Mitglied entfernen?',
        message: 'Die Person verliert den Zugriff.',
        action: 'Entfernen',
        destructive: true,
      ),
    ),
  );
  await tapOpen(tester);
  return outcome;
}

void main() {
  for (final way in QuestionWayOut.values) {
    testWidgets('returns false on ${way.name}', (tester) async {
      final outcome = await _open(tester);
      expect(questionIsOpen(), isTrue, reason: 'the confirm dialog is open');

      await leaveQuestionBy(tester, way);

      expect(outcome.done, isTrue);
      expect(outcome.value, isFalse);
    });
  }

  testWidgets('returns true on the deed button', (tester) async {
    final outcome = await _open(tester);

    expect(questionIsOpen(), isTrue, reason: 'the confirm dialog is open');
    expect(find.text('Entfernen'), findsOneWidget);
    expect(find.text('Die Person verliert den Zugriff.'), findsOneWidget);
    await tapDeed(tester);

    expect(outcome.value, isTrue);
  });
}
