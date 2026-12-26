// F2: with other portions, a hint above the steps says for whom the text's
// amounts are. Rows with "Wie letztes Mal" are not built yet.
import 'package:flutter_test/flutter_test.dart';

import 'recipe_page_harness.dart';

void main() {
  final hint = find.byKey(key('recipe-portions-hint'));

  Future<void> tapTimes(WidgetTester tester, String tooltip, int times) async {
    for (var i = 0; i < times; i++) {
      await tester.tap(find.byTooltip(tooltip));
      await settlePage(tester);
    }
  }

  testWidgets('F2: the Original for 4 at 4 portions: no hint', (tester) async {
    await openRecipePage(tester);
    expect(hint, findsNothing);
  });

  testWidgets('F2: the Original for 4 at 6 portions: the hint, once, above '
      'the first step; the steps keep their words', (tester) async {
    await openRecipePage(tester);
    await tapTimes(tester, 'Eine Portion mehr', 2);

    expect(hint, findsOneWidget);
    expect(textOf(hint), 'Mengen im Text gelten für 4 Portionen. Du kochst 6.');
    expect(topOf(tester, txtCi('Zubereitung')), lessThan(topOf(tester, hint)));
    expect(
      topOf(tester, hint),
      lessThan(topOf(tester, txt('Das Hack anbraten.'))),
    );
    expect(txt('Das Hack anbraten.'), findsOneWidget);
    expect(txt('Mit Kümmel würzen.'), findsOneWidget);
  });

  testWidgets('F2: the Original for 4 at 2 portions', (tester) async {
    await openRecipePage(tester);
    await tapTimes(tester, 'Eine Portion weniger', 2);

    expect(textOf(hint), 'Mengen im Text gelten für 4 Portionen. Du kochst 2.');
  });

  testWidgets('F2: a recipe for 1 at 2 portions says "1 Portion"', (
    tester,
  ) async {
    await openRecipePage(tester, recipes: [pageOriginal(portions: 1)]);
    await tapTimes(tester, 'Eine Portion mehr', 1);

    expect(textOf(hint), 'Mengen im Text gelten für 1 Portion. Du kochst 2.');
  });

  testWidgets('F2: a recipe without steps: no hint at any portions', (
    tester,
  ) async {
    await openRecipePage(tester, recipes: [pageOriginal(stepCount: 0)]);
    await tapTimes(tester, 'Eine Portion mehr', 2);

    expect(hint, findsNothing);
  });

  testWidgets('F2: an own Fassung for 6 with the steps of the Original: the '
      'steps are written for 4', (tester) async {
    await openRecipePage(tester, versions: [reis()], choose: 'v-reis');

    expect(textOf(hint), 'Mengen im Text gelten für 4 Portionen. Du kochst 6.');
  });

  testWidgets('F2: an own Fassung for 6 whose steps were changed: no hint', (
    tester,
  ) async {
    await openRecipePage(
      tester,
      versions: [
        reis(steps: const ['Reis aufsetzen.', 'Alles anbraten.']),
      ],
      choose: 'v-reis',
    );

    expect(hint, findsNothing);
  });
}
