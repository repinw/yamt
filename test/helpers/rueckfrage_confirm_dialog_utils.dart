import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

/// The safe buttons of the confirm dialog (C10 in
/// `lib/core/widgets/CRITERIA.md`).
const safeKeep = 'Behalten';
const safeContinue = 'Weiter bearbeiten';
const safeNotNow = 'Nicht jetzt';

/// The ways out of a question (C9): the safe button, the scrim and system
/// back. The dialog has no X and cannot be dragged away.
enum QuestionWayOut { safeButton, scrim, back }

/// The text of the safe button of the open question, found by its key. It is
/// the one mark of "a confirm dialog is open", in every language: the stock
/// questions of the diary are dialogs too, but have no such button.
Finder get safeLabel => find.descendant(
  of: find.byKey(AppConfirmDialog.safeKey),
  matching: find.byType(Text),
);

/// The dialog that holds the question; the page or sheet below it is not part
/// of it.
Finder get questionDialog =>
    find.ancestor(of: safeLabel, matching: find.byType(Dialog)).first;

/// Whether a question (the confirm dialog) is open.
bool questionIsOpen() => safeLabel.evaluate().isNotEmpty;

/// Lets a dialog, sheet or page animation finish.
Future<void> settleQuestion(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// The two buttons of the open question, left one first. Fails with a clear
/// reason when no confirm dialog is open.
List<Finder> questionButtons() {
  expect(
    safeLabel,
    findsOneWidget,
    reason: 'a confirm dialog with a safe button is open',
  );
  final all = find.descendant(
    of: questionDialog,
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );
  final count = all.evaluate().length;
  final buttons = [for (var i = 0; i < count; i++) all.at(i)]
    ..sort((a, b) {
      final left = (a.evaluate().single.renderObject! as RenderBox)
          .localToGlobal(Offset.zero)
          .dx;
      final right = (b.evaluate().single.renderObject! as RenderBox)
          .localToGlobal(Offset.zero)
          .dx;
      return left.compareTo(right);
    });
  return buttons;
}

/// The colour a text finder is painted in.
Color? paintedColor(WidgetTester tester, Finder text) {
  final paragraph = find.descendant(
    of: text,
    matching: find.byType(RichText),
    matchRoot: true,
  );
  return tester
      .renderObject<RenderParagraph>(paragraph.first)
      .text
      .style
      ?.color;
}

/// Expects the open question to be the confirm dialog of C6 to C10: [title]
/// as the question, [sentence] below it, exactly two buttons side by side,
/// the deed [deed] on the left (in the error colour, or with [deedIsRed]
/// false in the text colour) and the safe button
/// [safe] on the right, and none of the answers the criteria forbid.
void expectQuestion(
  WidgetTester tester, {
  required String title,
  required String deed,
  required String sentence,
  required String safe,
  bool deedIsRed = true,
}) {
  // The safe label is the first expectation: it is the mark of the dialog.
  expect(
    safeLabel,
    findsOneWidget,
    reason: 'a confirm dialog with a safe button "$safe" is open',
  );
  final dialog = questionDialog;
  final safeText = find.descendant(of: dialog, matching: find.text(safe));
  expect(safeText, findsOneWidget, reason: 'the safe button reads "$safe"');
  final titleText = find.descendant(of: dialog, matching: find.text(title));
  expect(titleText, findsOneWidget, reason: 'the title is "$title"');
  final sentenceText = find.descendant(
    of: dialog,
    matching: find.text(sentence),
  );
  expect(sentenceText, findsOneWidget, reason: 'the sentence is "$sentence"');
  expect(
    tester.getRect(sentenceText).top,
    greaterThanOrEqualTo(tester.getRect(titleText).bottom - 1),
    reason: 'the sentence stands below the title',
  );
  final buttons = questionButtons();
  expect(buttons, hasLength(2), reason: 'two buttons: no X, no third button');
  final deedText = find.descendant(
    of: buttons.first,
    matching: find.text(deed),
  );
  expect(deedText, findsOneWidget, reason: 'the left button is "$deed"');
  expect(
    find.descendant(of: buttons.last, matching: find.text(safe)),
    findsOneWidget,
    reason: 'the right button is "$safe"',
  );
  expect(
    tester.getRect(buttons.first).center.dy,
    closeTo(tester.getRect(buttons.last).center.dy, 1),
    reason: 'the buttons stand in one row',
  );
  final scheme = Theme.of(tester.element(deedText)).colorScheme;
  expect(
    paintedColor(tester, deedText),
    deedIsRed ? scheme.error : scheme.onSurface,
    reason: deedIsRed
        ? 'the deed button has its label in the error colour (C8)'
        : 'the deed button has its label in the text colour (E12)',
  );
  expect(
    find.descendant(of: dialog, matching: find.byType(IconButton)),
    findsNothing,
    reason: 'no X in the dialog',
  );
  expect(
    find.descendant(of: dialog, matching: find.byKey(AppSheet.handleKey)),
    findsNothing,
    reason: 'no handle in the dialog',
  );
  for (final word in ['OK', 'Ja', 'Nein', 'Abbrechen']) {
    expect(
      find.descendant(of: dialog, matching: find.text(word)),
      findsNothing,
      reason: 'no button "$word"',
    );
  }
}

/// Taps the deed button (the left one) of the open question. With [settle]
/// false the caller settles itself, e.g. to see a snack bar that goes away
/// after a few seconds.
Future<void> tapDeed(WidgetTester tester, {bool settle = true}) async {
  await tester.tap(find.byKey(AppConfirmDialog.deedKey));
  if (settle) await settleQuestion(tester);
}

/// Leaves the open question by [way] without the deed.
Future<void> leaveQuestionBy(WidgetTester tester, QuestionWayOut way) async {
  switch (way) {
    case QuestionWayOut.safeButton:
      await tester.tap(find.byKey(AppConfirmDialog.safeKey));
    case QuestionWayOut.scrim:
      await tester.tapAt(const Offset(5, 5));
    case QuestionWayOut.back:
      await tester.binding.handlePopRoute();
  }
  await settleQuestion(tester);
}

/// Expects the deed button of the open question to have the tonal grey
/// background of C8: a light grey without an accent tint.
void expectDeedButtonGrey(WidgetTester tester) {
  final deed = find.byKey(AppConfirmDialog.deedKey);
  expect(deed, findsOneWidget, reason: 'the deed button');
  final color = tester
      .widget<Material>(
        find.descendant(of: deed, matching: find.byType(Material)).first,
      )
      .color!;
  final channels = [color.r, color.g, color.b];
  final spread = channels.reduce(math.max) - channels.reduce(math.min);
  expect(spread, lessThan(0.05), reason: 'a grey: no accent tint');
  expect(color.r, greaterThan(0.6), reason: 'a light tonal grey');
  expect(color.r, lessThan(0.97), reason: 'not the white of the dialog');
}
