import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

/// The ways out of a question that is a choice sheet (RA2): X, scrim,
/// system back and dragging it down.
enum QuestionWayOut { closeButton, scrim, back, drag }

/// The choice sheet that holds the question; the sheet or page below it, if
/// any, is not part of it.
Finder get questionSheet => find.ancestor(
  of: find.byKey(AppChoiceSheet.choiceKey(0)),
  matching: find.byType(AppSheet),
);

/// Whether a question (a choice sheet) is open.
bool questionIsOpen() =>
    find.byKey(AppChoiceSheet.choiceKey(0)).evaluate().isNotEmpty;

/// Lets a sheet or page animation finish.
Future<void> settleQuestion(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Expects the open question to be the choice sheet of RA1: [title] as the
/// question, exactly one row named [row] in the error colour with [sentence]
/// below it, and none of the answers the criteria forbid.
void expectQuestion(
  WidgetTester tester, {
  required String title,
  required String row,
  required String sentence,
}) {
  expect(
    find.byKey(AppChoiceSheet.choiceKey(0)),
    findsOneWidget,
    reason: 'a choice sheet opens',
  );
  expect(find.byKey(AppChoiceSheet.choiceKey(1)), findsNothing);
  expect(
    find.descendant(of: questionSheet, matching: find.text(title)),
    findsOneWidget,
    reason: 'the title is the question "$title"',
  );
  final label = find.descendant(
    of: find.byKey(AppChoiceSheet.choiceKey(0)),
    matching: find.text(row),
  );
  expect(label, findsOneWidget, reason: 'the row is named "$row"');
  expect(
    find.descendant(
      of: find.byKey(AppChoiceSheet.choiceKey(0)),
      matching: find.text(sentence),
    ),
    findsOneWidget,
    reason: 'the row says "$sentence"',
  );
  final error = Theme.of(tester.element(label)).colorScheme.error;
  expect(tester.widget<Text>(label).style?.color, error);
  for (final word in ['OK', 'Ja', 'Nein', 'Abbrechen']) {
    expect(
      find.descendant(of: questionSheet, matching: find.text(word)),
      findsNothing,
      reason: 'no row or button "$word"',
    );
  }
}

/// Taps the one row of the open question.
Future<void> tapQuestionRow(WidgetTester tester) async {
  await tester.tap(find.byKey(AppChoiceSheet.choiceKey(0)));
  await settleQuestion(tester);
}

/// Leaves the open question by [way] without choosing its row.
Future<void> leaveQuestionBy(WidgetTester tester, QuestionWayOut way) async {
  switch (way) {
    case QuestionWayOut.closeButton:
      await tester.tap(
        find.descendant(
          of: questionSheet,
          matching: find.byKey(AppSheet.closeKey),
        ),
      );
    case QuestionWayOut.scrim:
      await tester.tapAt(const Offset(5, 5));
    case QuestionWayOut.back:
      await tester.binding.handlePopRoute();
    case QuestionWayOut.drag:
      await tester.fling(
        find.descendant(
          of: questionSheet,
          matching: find.byKey(AppSheet.handleKey),
        ),
        const Offset(0, 600),
        2000,
      );
  }
  await settleQuestion(tester);
}
