import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/progress/presentation/widgets/'
    'progress_weighing_edit_sheet.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'rueckfrage_harness.dart';

// Source: D2 in lib/features/progress/CRITERIA.md, section "Rückfrage vor
// Datenverlust" (Decision Eingabe; diary RA4). The criterion names four ways
// out of "Gewicht bearbeiten": its X, a tap on the scrim, dragging it down,
// system back. The X is AppSheet.closeKey, as on every sheet (Decision X);
// the sheet has no X today.

enum _Way { closeButton, scrim, drag, back }

Future<void> _leave(WidgetTester tester, _Way way) async {
  switch (way) {
    case _Way.closeButton:
      await tester.tap(find.byKey(AppSheet.closeKey));
    case _Way.scrim:
      await tester.tapAt(const Offset(5, 5));
    case _Way.drag:
      await tester.fling(
        find.text('Gewicht bearbeiten'),
        const Offset(0, 800),
        2000,
      );
    case _Way.back:
      await tester.binding.handlePopRoute();
  }
  await tester.pumpAndSettle();
}

bool _editSheetOpen(WidgetTester tester) =>
    find.byKey(ProgressWeighingEditSheet.weightKey).evaluate().isNotEmpty;

void _expectQuestion(WidgetTester tester) => expectQuestion(
  tester,
  title: 'Änderungen verwerfen?',
  deed: 'Verwerfen',
  sentence: 'Das Gewicht bleibt, wie es war.',
  safe: safeContinue,
);

typedef _Change = Future<void> Function(WidgetTester tester);

void main() {
  final asks = <String, _Change>{
    'changed the weight to 72,0': (tester) => typeWeight(tester, '72,0'),
    'cleared the weight field': (tester) => typeWeight(tester, ''),
    'only changed the day to the 16th': pickDay16,
    'only changed the time to 8:00': pickTime8,
  };
  final closes = <String, _Change>{
    'nothing': (tester) async {},
    'changed the weight to 72,0, then back to 72,4': (tester) async {
      await typeWeight(tester, '72,0');
      await typeWeight(tester, '72,4');
    },
  };

  for (final way in _Way.values) {
    for (final MapEntry(key: what, value: change) in closes.entries) {
      testWidgets('D2: ${way.name} after "$what" closes the sheet, no '
          'question', (tester) async {
        final app = await openEditSheet(tester);
        await change(tester);

        await _leave(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(_editSheetOpen(tester), isFalse);
        expect(app.stored?.weightKg, 72.4);
      });
    }

    for (final MapEntry(key: what, value: change) in asks.entries) {
      testWidgets('D2: ${way.name} after "$what" asks "Änderungen '
          'verwerfen?"', (tester) async {
        final app = await openEditSheet(tester);
        await change(tester);

        await _leave(tester, way);

        _expectQuestion(tester);
        expect(_editSheetOpen(tester), isTrue);
        expect(app.stored?.weightKg, 72.4);
      });
    }
  }

  testWidgets('D2: tap "Verwerfen": question and sheet close, 72,4 kg on '
      '15 December at 7:30 stays', (tester) async {
    final app = await openEditSheet(tester);
    await typeWeight(tester, '72,0');
    await _leave(tester, _Way.back);
    expect(questionIsOpen(), isTrue, reason: 'the question opened');

    await tapDeed(tester);
    await tester.pumpAndSettle();

    expect(questionIsOpen(), isFalse);
    expect(_editSheetOpen(tester), isFalse);
    expect(app.stored?.weightKg, 72.4);
    expect(app.stored?.recordedAt, DateTime(2026, 9, 15, 7, 30));
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('D2: ${way.name} on the question closes it, the sheet stays '
        'open with my changes', (tester) async {
      final app = await openEditSheet(tester);
      await typeWeight(tester, '72,0');
      await _leave(tester, _Way.back);
      expect(questionIsOpen(), isTrue, reason: 'the question opened');

      await leaveQuestionBy(tester, way);

      expect(questionIsOpen(), isFalse);
      expect(_editSheetOpen(tester), isTrue);
      expect(weightText(tester), '72,0');
      expect(app.stored?.weightKg, 72.4);
    });
  }

  testWidgets('D2: "Speichern" closes the sheet without a question', (
    tester,
  ) async {
    final app = await openEditSheet(tester);
    await typeWeight(tester, '72,0');

    await tester.tap(find.byKey(ProgressWeighingEditSheet.saveKey));
    await tester.pumpAndSettle();

    expect(questionIsOpen(), isFalse);
    expect(_editSheetOpen(tester), isFalse);
    expect(app.stored?.weightKg, 72.0);
  });
}
