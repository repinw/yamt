// D5: while the Schnelleintrag saves, back leaves the page open and asks
// nothing; the save closes the page itself.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_quick_entry_controller.dart';
import 'package:yamt/features/diary/presentation/diary_quick_entry_page.dart';

import 'rueckfrage_harness_b.dart';

void main() {
  testWidgets('D5: back during the save opens no question, the save closes '
      'the page', (tester) async {
    final calorieLog = await pumpQuickEntryFlow(tester);
    await typeValue(tester, DiaryQuickEntryValue.kcal, '100');
    final gate = Completer<void>();
    calorieLog.saveGate = gate.future;
    await tester.tap(find.byKey(DiaryQuickEntryPage.confirmKey));
    await tester.pump();

    await systemBack(tester);

    expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsNothing);
    expect(find.byType(DiaryQuickEntryPage), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(DiaryQuickEntryPage), findsNothing);
    expect(calorieLog.entries, hasLength(1));
  });
}
