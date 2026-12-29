// F17: the values of a Fassung that was just saved from "Bearbeiten": while
// the estimate runs, after a failed call, and at once when only amounts
// changed and the estimate has values per line.
import 'package:flutter_test/flutter_test.dart';

import 'edit_harness.dart';

void main() {
  const waiting = 'Nährwerte werden geschätzt';
  const failed = 'Wir konnten die Nährwerte noch nicht schätzen.';
  final values = find.byKey(key('recipe-values'));
  final table = nutritionTable;

  Future<void> save(EditApp edit) async {
    await edit.next();
    await edit.tapLabel('Als neue Fassung');
  }

  testWidgets('F17: a swapped line: while the estimate runs the page says '
      'so, the table shows "–", then the values with "≈" come', (tester) async {
    final edit = await openEditor(tester);
    edit.app.estimates.hold();
    await edit.swap(1, 'Chinakohl');

    await save(edit);

    expect(txtHas(waiting), findsOneWidget);
    expect(values, findsNothing);
    expect(txt('–', within: table), findsWidgets);
    expect(await edit.stored(), hasLength(1));

    edit.app.estimates.release();
    await tester.runAsync(edit.app.settle);
    await edit.pump();

    expect(txtHas(waiting), findsNothing);
    expect(textOf(values), '≈ 999 kcal F 99 g KH 99 g E 99 g');
  });

  testWidgets('F17: the call failed: the Fassung is saved, the page says '
      '"Wir konnten die Nährwerte noch nicht schätzen.", no values, no 0', (
    tester,
  ) async {
    final edit = await openEditor(tester);
    edit.app.estimates.failure = Exception('no answer');
    await edit.swap(1, 'Chinakohl');

    await save(edit);
    await tester.runAsync(edit.app.settle);
    await edit.pump();

    expect(await edit.stored(), hasLength(1));
    expect(txt(failed), findsOneWidget);
    expect(values, findsNothing);
    expect(txt('–', within: table), findsWidgets);
    expect(txtHas('0 kcal'), findsNothing);
  });

  testWidgets('F17: only amounts changed, values per line known: the '
      'recomputed values with "≈" at once, no waiting line, no AI', (
    tester,
  ) async {
    final edit = await openEditor(tester);
    await edit.setAmount(0, '400');

    await save(edit);

    expect(txtHas(waiting), findsNothing);
    expect(textOf(values), '≈ 360 kcal F 9 g KH 18 g E 36 g');
    expect(edit.app.estimates.calls, 0);
  });

  testWidgets('F17: only amounts changed, values only for the whole portion '
      '(typed by hand): saved at once, waiting until the estimate comes', (
    tester,
  ) async {
    final edit = await openEditor(
      tester,
      recipes: [pageOriginal(hasLineValues: false)],
      // The page asks for the values per line, but no answer came yet.
      holdsEstimates: true,
    );
    await edit.setAmount(0, '400');

    await save(edit);

    expect(await edit.stored(), hasLength(1));
    expect(txtHas(waiting), findsOneWidget);
    expect(values, findsNothing);
    expect(txt('–', within: table), findsWidgets);

    edit.app.estimates.release();
    await tester.runAsync(edit.app.settle);
    await edit.pump();

    expect(textOf(values), '≈ 999 kcal F 99 g KH 99 g E 99 g');
  });

  testWidgets('F17: the Original keeps its own values while the Fassung '
      'waits', (tester) async {
    final edit = await openEditor(tester);
    edit.app.estimates.hold();
    await edit.swap(1, 'Chinakohl');
    await save(edit);

    await tester.tap(find.byKey(key('recipe-version')));
    await edit.pump();
    await tester.tap(find.byKey(key('recipe-version-original')));
    await edit.pump();

    expect(textOf(values), '≈ 400 kcal F 10 g KH 20 g E 40 g');
    edit.app.estimates.release();
    await tester.runAsync(edit.app.settle);
    await edit.pump();
  });
}
