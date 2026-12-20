import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/progress/presentation/widgets/'
    'progress_weighing_edit_sheet.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'rueckfrage_harness.dart';

// Source: D1 in lib/features/progress/CRITERIA.md, section "Rückfrage vor
// Datenverlust" (Decision A; diary RA1, RA2, RA3). Not tested (phone only):
// how the question looks above "Gewicht bearbeiten".

Future<WeighingApp> _askToDelete(WidgetTester tester) async {
  final app = await openEditSheet(tester);
  await tester.tap(find.byKey(ProgressWeighingEditSheet.deleteKey));
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testWidgets('D1: "Löschen" opens the question; the weighing is still '
      'there while it is open', (tester) async {
    final app = await _askToDelete(tester);

    expectQuestion(
      tester,
      title: 'Gewicht löschen?',
      deed: 'Löschen',
      sentence: 'Wir löschen dieses Gewicht.',
      safe: safeKeep,
    );
    expect(app.stored, isNotNull);
    expect(app.fakes.manual.deletedEntries, isEmpty);
  });

  testWidgets('D1: tap "Löschen": the weighing is gone, no "Rückgängig"', (
    tester,
  ) async {
    final app = await _askToDelete(tester);

    await tapDeed(tester);
    await tester.pumpAndSettle();

    expect(app.stored, isNull);
    expect(app.fakes.manual.deletedEntries, hasLength(1));
    expect(find.byKey(ProgressWeighingEditSheet.weightKey), findsNothing);
    expect(find.text('Rückgängig'), findsNothing);
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('D1: ${way.name} closes the question, "Gewicht bearbeiten" '
        'stays open, 72,4 kg stays', (tester) async {
      final app = await _askToDelete(tester);
      expect(questionIsOpen(), isTrue, reason: 'the question opened');

      await leaveQuestionBy(tester, way);

      expect(questionIsOpen(), isFalse);
      expect(find.byKey(ProgressWeighingEditSheet.weightKey), findsOneWidget);
      expect(app.stored?.weightKg, 72.4);
      expect(app.fakes.manual.deletedEntries, isEmpty);
    });
  }
}
