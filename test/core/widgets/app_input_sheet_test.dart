import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_input_sheet.dart';

import 'acceptance/acceptance_harness.dart';

Future<Outcome<String>> _open(
  WidgetTester tester, {
  String initialValue = '',
}) async {
  final outcome = Outcome<String>();
  setScreen(tester);
  await pumpOpener(
    tester,
    onOpen: (context) => outcome.track(
      showAppInputSheet(
        context,
        title: 'Name',
        actionLabel: 'Speichern',
        initialValue: initialValue,
      ),
    ),
  );
  await tapOpen(tester);
  return outcome;
}

void main() {
  testWidgets('submitting an empty field returns the empty string', (
    tester,
  ) async {
    final outcome = await _open(tester);

    await tester.tap(find.byKey(AppInputSheet.submitKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(outcome.done, isTrue);
    expect(outcome.value, '');
  });

  testWidgets('the done key returns the text as typed, untrimmed', (
    tester,
  ) async {
    final outcome = await _open(tester, initialValue: 'Alt');

    await tester.enterText(find.byKey(AppInputSheet.fieldKey), '  Neu ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(outcome.value, '  Neu ');
  });
}
