// F5: choosing "Wie letztes Mal" shows it and changes nothing; F15: it keeps
// its amounts until the portions change, then the lines that were 10 % or
// more off the Original ask.
import 'package:flutter_test/flutter_test.dart';

import 'f_last_time_harness.dart';
import 'recipe_page_harness.dart';

void main() {
  final portions = find.byKey(key('recipe-portions'));
  const question = 'Letztes Mal 850 g bei 6 Portionen. So lassen?';

  Future<void> setPortions(WidgetTester tester, int to) async {
    while (int.parse(RegExp(r'\d+').firstMatch(textOf(portions))!.group(0)!) !=
        to) {
      final more =
          int.parse(RegExp(r'\d+').firstMatch(textOf(portions))!.group(0)!) <
          to;
      await tester.tap(
        more
            ? find.byKey(key('recipe-portions-more'))
            : find.byTooltip('Eine Portion weniger'),
      );
      await settlePage(tester);
    }
  }

  Future<PageApp> open(WidgetTester tester) => openLastTimePage(
    tester,
    lastCooks: [sixCook(swap: 'Chinakohl')],
    choose: lastCookId,
  );

  testWidgets('F5: choosing "Wie letztes Mal": 6 portions, 850 g Rinderhack, '
      'and Kümmel struck as "weggelassen"', (tester) async {
    await openLastTimePage(
      tester,
      lastCooks: [sixCook()],
      versions: [haehnchen()],
    );
    await openMenu(tester);

    await tester.tap(lastEntry);
    await settlePage(tester);

    expect(
      txtHas('Wie letztes Mal · 22. Dez.', within: button),
      findsOneWidget,
    );
    expect(textOf(portions), contains('6'));
    expect(txt('850 g', within: row(0)), findsOneWidget);
    expect(txt('Rinderhack', within: row(0)), findsOneWidget);
    expect(
      txtHas('Kümmel (letztes Mal weggelassen)', within: row(4)),
      findsOneWidget,
    );
  });

  testWidgets('F5: choosing changes nothing stored and asks the AI nothing', (
    tester,
  ) async {
    final app = await openLastTimeHousehold(
      tester,
      lastCooks: [sixCook()],
      versions: [haehnchen()],
    );
    await showPage(tester, app);
    final lastBefore = await rawLastCooks(tester, app);
    final versionsBefore = await tester.runAsync(app.store.raw);
    final original = app.templates.templates.single;

    await openMenu(tester);
    await tester.tap(lastEntry);
    await settlePage(tester);
    await tester.runAsync(app.settle);

    expect(await rawLastCooks(tester, app), lastBefore);
    expect(await tester.runAsync(app.store.raw), versionsBefore);
    expect(app.templates.templates.single, original);
    expect(app.estimates.calls, 0);
    expect(app.assignments.calls, 0);
  });

  testWidgets('F15: 4 portions: the Möhren and the Chinakohl are computed '
      'from the Original, Rinderhack keeps 850 g and asks', (tester) async {
    await open(tester);

    await setPortions(tester, 4);

    expect(txt('200 g', within: row(2)), findsOneWidget);
    expect(txt('Möhren', within: row(2)), findsOneWidget);
    expect(txtHas('800 g', within: row(1)), findsOneWidget);
    expect(txtHas('Chinakohl', within: row(1)), findsOneWidget);
    expect(txt('850 g', within: row(0)), findsOneWidget);
    expect(txt('Rinderhack', within: row(0)), findsOneWidget);
    expect(txt(question, within: row(0)), findsOneWidget);
    expect(txt('Bei 850 g bleiben', within: row(0)), findsOneWidget);
    expect(txt('Original: 500 g', within: row(0)), findsOneWidget);
    expect(
      txtHas('So lassen?'),
      findsOneWidget,
      reason: 'only Rinderhack asks',
    );
    expect(
      txtHas('Kümmel (letztes Mal weggelassen)', within: row(4)),
      findsOneWidget,
    );
  });

  testWidgets('F15: "Bei 850 g bleiben": 850 g, the question is gone', (
    tester,
  ) async {
    await open(tester);
    await setPortions(tester, 4);

    await tester.tap(txt('Bei 850 g bleiben'));
    await settlePage(tester);

    expect(txt('850 g', within: row(0)), findsOneWidget);
    expect(txt('Rinderhack', within: row(0)), findsOneWidget);
    expect(txtHas('So lassen?'), findsNothing);
  });

  testWidgets('F15: "Original: 500 g": 500 g, the question is gone', (
    tester,
  ) async {
    await open(tester);
    await setPortions(tester, 4);

    await tester.tap(txt('Original: 500 g'));
    await settlePage(tester);

    expect(txt('500 g', within: row(0)), findsOneWidget);
    expect(txt('Rinderhack', within: row(0)), findsOneWidget);
    expect(txtHas('So lassen?'), findsNothing);
  });

  testWidgets('F15: the portions back to 6: 850 g, the question is gone', (
    tester,
  ) async {
    await open(tester);
    await setPortions(tester, 4);
    await setPortions(tester, 6);

    expect(txt('850 g', within: row(0)), findsOneWidget);
    expect(txt('Rinderhack', within: row(0)), findsOneWidget);
    expect(txtHas('So lassen?'), findsNothing);
  });

  testWidgets('F15: nothing of it changes "Wie letztes Mal" or the Original', (
    tester,
  ) async {
    final app = await openLastTimeHousehold(
      tester,
      lastCooks: [sixCook(swap: 'Chinakohl')],
    );
    await showPage(tester, app, choose: lastCookId);
    final before = await rawLastCooks(tester, app);
    final original = app.templates.templates.single;

    await setPortions(tester, 4);
    await tester.tap(txt('Original: 500 g'));
    await settlePage(tester);
    await tester.runAsync(app.settle);

    expect(await rawLastCooks(tester, app), before);
    expect(app.templates.templates.single, original);
    expect(app.estimates.calls, 0);
  });
}
