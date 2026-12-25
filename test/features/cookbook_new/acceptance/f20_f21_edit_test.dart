// F20: "Bearbeiten" without internet: a save and a rename show at once on the
// phone. F21: the sheet "Als Fassung speichern" at text scale 2.0 on a screen
// 320 wide wraps and cuts nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'edit_harness.dart';

const _long = 'Hähnchen und Chinakohl mit extra viel Knoblauch';

void main() {
  Future<EditApp> offline(WidgetTester tester, {bool hand = false}) async {
    final store = await tester.runAsync(
      () => VersionStore.open(OfflineFirestore()),
    );
    return await openEditor(
      tester,
      store: store,
      recipes: [pageOriginal(hasLineValues: !hand)],
    );
  }

  testWidgets('F20: offline, a save with only other amounts, a saved '
      'Rezeptidee: in the menu at once, with recomputed values', (
    tester,
  ) async {
    final edit = await offline(tester);
    await edit.setAmount(0, '400');

    await edit.next();
    await edit.tapLabel('Als neue Fassung');

    final button = find.byKey(key('recipe-version'));
    expect(txt('Fassung 1', within: button), findsOneWidget);
    expect(
      textOf(find.byKey(key('recipe-values'))),
      '≈ 360 kcal F 9 g KH 18 g E 36 g',
    );
    await tester.tap(button);
    await edit.pump();
    expect(txt('Fassung 1'), findsWidgets);
  });

  testWidgets('F20: offline, a swapped line: in the menu at once, "Wir '
      'konnten die Nährwerte noch nicht schätzen."', (tester) async {
    final edit = await offline(tester, hand: true);
    edit.app.estimates.failure = Exception('offline');
    await edit.swap(1, 'Chinakohl');

    await edit.next();
    await edit.tapLabel('Als neue Fassung');
    await tester.runAsync(edit.app.settle);
    await edit.pump();

    expect(
      txt('Fassung 1', within: find.byKey(key('recipe-version'))),
      findsOneWidget,
    );
    expect(
      txt('Wir konnten die Nährwerte noch nicht schätzen.'),
      findsOneWidget,
    );
  });

  testWidgets('F20: offline, a new name shows at once on the recipe page', (
    tester,
  ) async {
    final edit = await offline(tester);

    await edit.setName('Hack-Kohl-Pfanne');
    await edit.next();

    expect(edit.open, findsNothing);
    expect(txt('Hack-Kohl-Pfanne'), findsWidgets);
  });

  for (final brightness in Brightness.values) {
    testWidgets('F21 (${brightness.name}): the sheet wraps the buttons and '
        'cuts nothing', (tester) async {
      final edit = await openEditor(
        tester,
        versions: [haehnchen(name: _long)],
        choose: 'v-haehnchen',
        width: 320,
        height: 9000,
        textScale: 2,
        brightness: brightness,
      );
      await edit.setAmount(0, '300');

      await edit.next();

      expect(edit.saveSheet, findsOneWidget);
      expect(find.text('Als neue Fassung'), findsOneWidget);
      expect(find.text('„$_long“ ändern'), findsOneWidget);
      expectNothingCut(edit.saveSheet);
      expect(tester.takeException(), isNull);
    });
  }
}
