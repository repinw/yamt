// K75 (Look): on "Was kommt dazu?" the button "Hinzufügen" is off while the
// field holds no text.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_type_sheet.dart';

import 'vorbereiten_harness.dart';

void main() {
  testWidgets('K75: "Hinzufügen" is off until the field holds text', (
    tester,
  ) async {
    final v = await Vorbereiten.open(tester);
    await v.tap(find.byKey(KochmodusAssignStep.addLineKey));
    await tester.pumpAndSettle();
    bool on() => tester
        .widget<FilledButton>(find.byKey(KochmodusTypeSheet.addKey))
        .enabled;
    Future<void> type(String text) async {
      await tester.enterText(find.byKey(KochmodusTypeSheet.fieldKey), text);
      await tester.pump();
    }

    expect(on(), isFalse, reason: 'the field is empty');
    await type('   ');
    expect(on(), isFalse, reason: 'only spaces');
    await type('1 Zwiebel');
    expect(on(), isTrue);
    await type('');
    expect(on(), isFalse, reason: 'emptied again');
  });
}
