import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/household/presentation/widgets/household_confirm_sheet.dart';

import '../../../../core/widgets/acceptance/acceptance_harness.dart';

Future<Outcome<bool>> _open(WidgetTester tester) async {
  final outcome = Outcome<bool>();
  setScreen(tester);
  await pumpOpener(
    tester,
    onOpen: (context) => outcome.track(
      showHouseholdConfirmSheet(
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
  for (final way in [WayOut.closeButton, WayOut.scrim, WayOut.back]) {
    testWidgets('returns false on $way', (tester) async {
      final outcome = await _open(tester);

      await leaveBy(
        tester,
        way,
        closeKey: AppSheet.closeKey,
        handleKey: AppSheet.handleKey,
      );

      expect(outcome.done, isTrue);
      expect(outcome.value, isFalse);
    });
  }

  testWidgets('returns true on the row tap', (tester) async {
    final outcome = await _open(tester);

    expect(find.text('Entfernen'), findsOneWidget);
    expect(find.text('Die Person verliert den Zugriff.'), findsOneWidget);
    await tester.tap(find.byKey(AppChoiceSheet.choiceKey(0)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(outcome.value, isTrue);
  });
}
