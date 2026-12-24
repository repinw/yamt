import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart'
    show QuestionWayOut, leaveQuestionBy, questionIsOpen;
import '../../diary/acceptance/am06_harness.dart' show tapBin;
import '../../diary/acceptance/am_harness.dart' show haferflocken, openEntry;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_pages.dart' show phone;

// Source: K144 in lib/features/inventory/CRITERIA.md (#1062, finding 24): a
// dialog or sheet opened from a head page that I close with "Abbrechen",
// system back or a tap beside it leaves the keyboard as it was before it
// opened: closed stays closed, open for the number stays open with its text.

Future<void> _openGewichtAendern(WidgetTester tester) async {
  final action = find.text('Gewicht ändern');
  await tester.ensureVisible(action);
  await tester.tap(action);
  await dockSettle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  for (final way in QuestionWayOut.values) {
    testWidgets('K144: "Chili sin Carne", keyboard closed, "Gewicht '
        'ändern" closed by ${way.name}: the keyboard stays closed', (
      tester,
    ) async {
      phone(tester);
      await openMealPage(tester, chili().copyWith(potTareWeight: 646));
      if (keyboardOpen(tester)) await closeKeyboard(tester);
      await _openGewichtAendern(tester);
      expect(find.text('Abbrechen'), findsWidgets, reason: 'the dialog');
      if (way == QuestionWayOut.safeButton) {
        // "Gewicht ändern" is no confirm question: its own "Abbrechen".
        await tester.tap(find.text('Abbrechen'));
      } else {
        await leaveQuestionBy(tester, way);
      }
      await dockSettle(tester);
      expect(keyboardOpen(tester), isFalse);
      expect(numberHasFocus(tester), isFalse);
    });
  }

  testWidgets('K144: diary entry, keyboard closed, the bin question closed '
      'with "Abbrechen": the keyboard stays closed', (tester) async {
    phone(tester);
    await openEntry(tester, haferflocken());
    if (keyboardOpen(tester)) await closeKeyboard(tester);
    await tapBin(tester);
    expect(questionIsOpen(), isTrue);
    await tester.tap(find.byKey(AppConfirmDialog.safeKey));
    await dockSettle(tester);
    expect(keyboardOpen(tester), isFalse);
  });

  testWidgets('K144: diary entry, keyboard open for the number with 80 '
      'typed, the bin question closed with "Abbrechen": the keyboard stays '
      'open and the number is still 80', (tester) async {
    phone(tester);
    await openEntry(tester, haferflocken());
    if (keyboardOpen(tester)) await closeKeyboard(tester);
    await tapNumber(tester);
    await typeNumber(tester, '80');
    expect(keyboardOpen(tester), isTrue);
    await tapBin(tester);
    expect(questionIsOpen(), isTrue);
    await tester.tap(find.byKey(AppConfirmDialog.safeKey));
    await dockSettle(tester);
    expect(keyboardOpen(tester), isTrue, reason: 'open as before');
    expect(numberText(tester), '80');
  });
}
