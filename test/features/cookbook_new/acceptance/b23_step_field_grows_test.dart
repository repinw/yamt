// B23: the field for a new step starts with one line, grows with its text to
// four lines, and Enter still adds the step.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'add_field_pages.dart';

const _long =
    'Die Zwiebeln fein würfeln und in etwas Öl bei kleiner Hitze glasig '
    'dünsten, dann die Nudeln zugeben.';

void main() {
  setUpAll(loadRealFonts);

  double lines(WidgetTester tester, Finder field) {
    final editable = tester
        .state<EditableTextState>(
          find.descendant(of: field, matching: find.byType(EditableText)).first,
        )
        .renderEditable;
    return editable.size.height / editable.preferredLineHeight;
  }

  Future<void> expectGrows(WidgetTester tester) async {
    final field = addField(const [stepHint, nextStepHint]);
    await tester.ensureVisible(field);
    await settlePage(tester);
    expect(lines(tester, field), closeTo(1, 0.2), reason: 'empty');

    await tester.enterText(field, _long);
    await settlePage(tester);
    expect(lines(tester, field), greaterThan(1.8), reason: 'grows');

    await tester.enterText(field, '$_long $_long $_long');
    await settlePage(tester);
    expect(lines(tester, field), closeTo(4, 0.2), reason: 'stops at four');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settlePage(tester);
    expect(
      tester.widget<TextField>(field).controller!.text,
      isEmpty,
      reason: 'Enter adds the step.',
    );
  }

  testWidgets('B23: guided page 3', (tester) async {
    await openGuidedSteps(tester);
    await expectGrows(tester);
  });

  testWidgets('B23: the editor of a new recipe', (tester) async {
    await openNewEditor(tester);
    await expectGrows(tester);
  });

  testWidgets('B23: "Bearbeiten"', (tester) async {
    await openSmallEditor(tester);
    await expectGrows(tester);
  });
}
