// Acceptance tests of D5 (Rückfrage vor Datenverlust): leaving the
// Schnelleintrag with input asks first, by X and by system back.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_quick_entry_controller.dart';
import 'package:yamt/features/diary/presentation/diary_quick_entry_page.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_quick_entry_label.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'rueckfrage_harness_b.dart';

/// The two ways to leave the page.
enum _Leave { closeX, back }

typedef _Input = Future<void> Function(WidgetTester tester);

Future<void> _nothing(WidgetTester tester) async {}

Future<void> _nameAndKcal(WidgetTester tester) async {
  await typeName(tester, 'Kuchen');
  await typeValue(tester, DiaryQuickEntryValue.kcal, '100');
}

Future<void> _onlyKcal(WidgetTester tester) =>
    typeValue(tester, DiaryQuickEntryValue.kcal, '100');

Future<void> _typedAndDeleted(WidgetTester tester) async {
  await typeName(tester, 'Kuchen');
  await typeName(tester, '');
}

Future<void> _onlyMeal(WidgetTester tester) => pickMeal(tester, otherMeal());

String _text(WidgetTester tester, Key key) => tester
    .widget<EditableText>(
      find.descendant(of: find.byKey(key), matching: find.byType(EditableText)),
    )
    .controller
    .text;

Future<void> _leave(WidgetTester tester, _Leave way) async {
  switch (way) {
    case _Leave.closeX:
      await tester.tap(find.byKey(DiaryQuickEntryPage.closeKey));
      await settleSheet(tester);
    case _Leave.back:
      await systemBack(tester);
  }
}

void main() {
  final page = find.byType(DiaryQuickEntryPage);

  // The table of the criterion: input before leaving, and whether it asks.
  final rows = <String, ({_Input input, bool asks})>{
    'nothing': (input: _nothing, asks: false),
    'name Kuchen and 100 kcal': (input: _nameAndKcal, asks: true),
    'only 100 kcal': (input: _onlyKcal, asks: true),
    'Kuchen typed, then deleted again': (input: _typedAndDeleted, asks: false),
    'only the meal changed': (input: _onlyMeal, asks: true),
  };

  for (final way in _Leave.values) {
    for (final MapEntry(:key, :value) in rows.entries) {
      testWidgets('D5: leaving by ${way.name} after $key '
          '${value.asks ? 'asks' : 'closes without a question'}', (
        tester,
      ) async {
        final log = await pumpQuickEntryFlow(tester);
        await value.input(tester);

        await _leave(tester, way);

        if (value.asks) {
          expect(page, findsOneWidget);
          expectQuestion(
            tester,
            title: 'Schnelleintrag verwerfen?',
            deed: 'Verwerfen',
            sentence: 'Wir speichern den Eintrag nicht.',
            safe: safeContinue,
          );
        } else {
          expect(questionIsOpen(), isFalse, reason: 'no question');
          expect(page, findsNothing);
        }
        expect(log.entries, isEmpty);
      });
    }

    testWidgets(
      'D5: leaving by ${way.name}, then the deed button "Verwerfen" closes '
      'the page and saves nothing',
      (tester) async {
        final log = await pumpQuickEntryFlow(tester);
        await _nameAndKcal(tester);
        await _leave(tester, way);
        expect(questionIsOpen(), isTrue, reason: 'the confirm dialog is open');

        await tapDeed(tester);

        expect(page, findsNothing);
        expect(log.entries, isEmpty);
      },
    );

    for (final out in QuestionWayOut.values) {
      testWidgets('D5: leaving by ${way.name}, then ${out.name} on the '
          'question keeps the page with Kuchen and 100 kcal', (tester) async {
        final log = await pumpQuickEntryFlow(tester);
        await _nameAndKcal(tester);
        await _leave(tester, way);
        expect(questionIsOpen(), isTrue, reason: 'the confirm dialog is open');

        await leaveQuestionBy(tester, out);

        expect(questionIsOpen(), isFalse, reason: 'no question');
        expect(page, findsOneWidget);
        expect(_text(tester, DiaryQuickEntryPage.nameKey), 'Kuchen');
        expect(
          _text(
            tester,
            DiaryQuickEntryLabel.valueKey(DiaryQuickEntryValue.kcal),
          ),
          '100',
        );
        expect(log.entries, isEmpty);
      });
    }
  }

  testWidgets('D5: saving closes the page without a question', (tester) async {
    final log = await pumpQuickEntryFlow(tester);
    await _nameAndKcal(tester);

    await tester.tap(find.byKey(DiaryQuickEntryPage.confirmKey));
    await settleSheet(tester);

    expect(questionIsOpen(), isFalse, reason: 'no question');
    expect(page, findsNothing);
    expect(log.entries, hasLength(1));
  });
}
