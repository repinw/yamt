import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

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
  testWidgets('shows the question, one row and its sentence', (tester) async {
    final outcome = await _open(tester);

    expect(find.text('Eintrag löschen?'), findsOneWidget);
    expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsOneWidget);
    expect(find.byKey(AppChoiceSheet.choiceKey(1)), findsNothing);
    expect(find.text('Löschen'), findsOneWidget);
    expect(find.text('Der Eintrag ist dann weg.'), findsOneWidget);
    expect(outcome.done, isFalse);
  });

  testWidgets('the row returns true', (tester) async {
    final outcome = await _open(tester);

    await tester.tap(find.byKey(AppChoiceSheet.choiceKey(0)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(outcome.done, isTrue);
    expect(outcome.value, isTrue);
    expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsNothing);
  });

  for (final way in WayOut.values) {
    testWidgets('leaving by ${way.name} returns false', (tester) async {
      final outcome = await _open(tester);

      await leaveBy(
        tester,
        way,
        closeKey: AppSheet.closeKey,
        handleKey: AppSheet.handleKey,
      );

      expect(outcome.done, isTrue);
      expect(outcome.value, isFalse);
      expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsNothing);
    });
  }
}
