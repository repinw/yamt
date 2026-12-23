// K31: the safe button of the question can carry the word the page uses.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';

import '../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance/acceptance_harness.dart';

Future<void> _open(WidgetTester tester, {String? keepLabel}) async {
  await pumpOpener(
    tester,
    onOpen: (context) => Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppLeaveGuard(
          isDirty: true,
          title: 'Gesammeltes verwerfen?',
          consequence: 'Alles Gesammelte geht verloren.',
          keepLabel: keepLabel,
          child: const Scaffold(body: Center(child: Text('Liste'))),
        ),
      ),
    ),
  );
  await tapOpen(tester);
  await tester.binding.handlePopRoute();
  await settleQuestion(tester);
}

void main() {
  testWidgets('keepLabel names the safe button', (tester) async {
    await _open(tester, keepLabel: 'Weiter sammeln');

    expect(questionIsOpen(), isTrue);
    expect(find.text('Gesammeltes verwerfen?'), findsOneWidget);
    expect(find.text('Weiter sammeln'), findsOneWidget);
    expect(find.text(safeContinue), findsNothing, reason: 'not the default');
    expect(find.text('Verwerfen'), findsOneWidget);
  });

  testWidgets('without keepLabel the safe button reads "Weiter bearbeiten"', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text(safeContinue), findsOneWidget);
    expect(find.text('Weiter sammeln'), findsNothing);
  });

  testWidgets('the safe button with keepLabel keeps the page open', (
    tester,
  ) async {
    await _open(tester, keepLabel: 'Weiter sammeln');

    await tester.tap(find.text('Weiter sammeln'));
    await settleQuestion(tester);

    expect(questionIsOpen(), isFalse);
    expect(find.text('Liste'), findsOneWidget);
  });
}
