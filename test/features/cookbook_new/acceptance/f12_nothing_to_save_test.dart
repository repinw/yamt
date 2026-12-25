// F12: nothing to save means no sheet and no copy. "Weiter" is never locked.
// The row "Wie letztes Mal" waits for F6 and is not tested here.
import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart' show isEnabled;
import 'edit_harness.dart';

void main() {
  testWidgets('F12: nothing changed, Original: "Weiter" closes the page, '
      'nothing is saved, no Fassung', (tester) async {
    final edit = await openEditor(tester);
    final before = edit.original;
    final writes = edit.app.templates.writeCount;

    await edit.next();

    expect(edit.saveSheet, findsNothing);
    expect(edit.open, findsNothing);
    expect(await edit.stored(), isEmpty);
    expect(edit.app.templates.writeCount, writes);
    expect(edit.original, before);
  });

  testWidgets('F12: nothing changed, an own Fassung: the sheet opens with '
      'only "„Mit Hähnchenhack“ ändern", to rename it', (tester) async {
    final edit = await openEditor(
      tester,
      versions: [haehnchen()],
      choose: 'v-haehnchen',
    );

    await edit.next();

    expect(edit.saveSheet, findsOneWidget);
    expect(find.text('„Mit Hähnchenhack“ ändern'), findsOneWidget);
    expect(find.text('Als neue Fassung'), findsNothing);
  });

  testWidgets('F12: an amount from 500 g to 400 g and back: as nothing', (
    tester,
  ) async {
    final edit = await openEditor(tester);

    await edit.setAmount(0, '400');
    await edit.setAmount(0, '500');
    await edit.next();

    expect(edit.saveSheet, findsNothing);
    expect(edit.open, findsNothing);
    expect(await edit.stored(), isEmpty);
  });

  testWidgets('F12: one amount changed: the sheet of F10 opens', (
    tester,
  ) async {
    final edit = await openEditor(tester);

    await edit.setAmount(0, '400');
    await edit.next();

    expect(edit.saveSheet, findsOneWidget);
  });

  testWidgets('F12: only a step added: the sheet opens as well', (
    tester,
  ) async {
    final edit = await openEditor(tester);

    final step = edit.fieldWith('Nächster Schritt');
    await tester.enterText(step, 'Reis garen.');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await edit.pump();
    await edit.next();

    expect(edit.saveSheet, findsOneWidget);
    await edit.tapLabel('Als neue Fassung');
    final saved = (await edit.stored()).single;
    expect(saved.steps, [...originalSteps, 'Reis garen.']);
    expect(saved.ingredients, originalLines);
  });

  testWidgets('F12: "Weiter" is never locked, with nothing changed and with '
      'a change', (tester) async {
    final edit = await openEditor(tester);

    expect(isEnabled(tester, 'Weiter'), isTrue);
    await edit.setAmount(0, '400');
    expect(isEnabled(tester, 'Weiter'), isTrue);
  });
}
