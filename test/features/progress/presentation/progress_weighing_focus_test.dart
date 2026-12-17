import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show EditableText;
import 'package:yamt/features/progress/presentation/widgets/progress_weighing_edit_sheet.dart';

import '../../../helpers/progress_weighing_harness.dart';

// The edit sheet turns dirty with the first change in its weight field. The
// field must keep its focus then, so a backspace in "80.7" can go on.
void main() {
  testWidgets('the weight field keeps focus when the first change makes the '
      'sheet dirty', (tester) async {
    final fakes = ProgressWeighingFakes();
    await pumpProgressWeights(tester, fakes);
    await tester.tap(
      find.byKey(progressWeighingRowKey(entry: progressManualWeighing)),
    );
    await tester.pumpAndSettle();
    final field = find.byKey(ProgressWeighingEditSheet.weightKey);
    await tester.tap(field);
    await tester.pumpAndSettle();
    final editable = find.descendant(
      of: field,
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(editable).focusNode.hasFocus, isTrue);

    // A backspace in 80.7.
    await tester.enterText(field, '80.');
    await tester.pumpAndSettle();

    expect(tester.widget<EditableText>(editable).controller.text, '80.');
    expect(tester.widget<EditableText>(editable).focusNode.hasFocus, isTrue);
  });
}
