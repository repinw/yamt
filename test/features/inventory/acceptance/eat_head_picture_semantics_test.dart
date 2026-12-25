import 'package:flutter_test/flutter_test.dart';

import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';

// The picture of the head is a button "Icon ändern" and still reads its kcal:
// a screen reader finds both, each as a node of its own (a picture that hides
// its button from the reader broke "Icon ändern" on the Vorrat page).

void main() {
  testWidgets('the head reads "Icon ändern" as a button and the kcal as a '
      'node of its own', (tester) async {
    final semantics = tester.ensureSemantics();
    phone(tester);
    await openItemPage(tester, stockFood('Apfel', id: 'apfel', kcal: 52));

    final button = find.bySemanticsLabel('Icon ändern');
    expect(button, findsOneWidget, reason: 'the button is on the screen');
    final buttonNode = tester.getSemantics(button);
    expect(buttonNode, isSemantics(label: 'Icon ändern', isButton: true));

    final kcal = find.bySemanticsLabel(RegExp('kcal'));
    expect(kcal, findsWidgets, reason: 'the kcal are read');
    for (final element in kcal.evaluate()) {
      expect(
        tester.getSemantics(find.byWidget(element.widget)).id,
        isNot(buttonNode.id),
        reason: 'the kcal are not the label of the button',
      );
    }
    expect(find.byKey(eatHeadPictureKey), findsOneWidget);
    semantics.dispose();
  });
}
