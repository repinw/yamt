import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';
import 'bar_geometry.dart';

Future<void> _pump(
  WidgetTester tester,
  AcceptanceTab tab, {
  double textScale = 1,
  double bottomInset = 0,
}) {
  return pumpHomeShell(
    tester,
    tab: tab,
    size: phoneSize,
    vorratFoods: 30,
    recipes: 30,
    calorieEntries: diaryEntries(24),
    textScale: textScale,
    bottomInset: bottomInset,
  );
}

void main() {
  for (final tab in AcceptanceTab.values) {
    testWidgets('K16: ${tab.name}, scrolled to the end, the last element '
        'stands above the bar', (tester) async {
      await _pump(tester, tab);
      await scrollToEnd(tester);

      expectLastAboveBar(tester);
    });

    testWidgets('K16: ${tab.name}, scrolled to the end, no fade of the bar '
        'lies over the last element', (tester) async {
      await _pump(tester, tab);
      await scrollToEnd(tester);

      expectLastAboveFade(tester);
    });

    for (final scale in textScales.where((scale) => scale > 1)) {
      testWidgets('K17: ${tab.name} at system font $scale, the last element '
          'stands above the bar', (tester) async {
        await _pump(tester, tab, textScale: scale);
        await scrollToEnd(tester);

        expectLastAboveBar(tester);
      });
    }

    for (final inset in bottomInsets.where((inset) => inset > 0)) {
      testWidgets('K18: ${tab.name} with $inset px system navigation, the '
          'last element stands above the bar', (tester) async {
        await _pump(tester, tab, bottomInset: inset);
        await scrollToEnd(tester);

        expectLastAboveBar(tester);
      });
    }
  }

  testWidgets('K17: Tagebuch at system font 2.0, "Heute" is fully visible '
      'above the bar', (tester) async {
    await pumpHomeShell(
      tester,
      size: phoneSize,
      calorieEntries: diaryEntries(24),
      textScale: 2,
    );
    await scrollToEnd(tester);

    final heute = find.text('Heute');
    expect(heute, findsOneWidget);
    expect(tester.getRect(heute).bottom, lessThan(barTop(tester)));
  });

  for (final inset in [0.0, 48.0]) {
    testWidgets('K16: Vorrat history with $inset px system navigation, '
        'scrolled to the end, the last event stands above the bar', (
      tester,
    ) async {
      await pumpHomeShell(
        tester,
        tab: AcceptanceTab.vorrat,
        size: phoneSize,
        activityEvents: activityEventsOf(40),
        bottomInset: inset,
      );
      await tapAndSettle(tester, headerTool('Verlauf'));
      expect(find.textContaining('Ding 0'), findsWidgets);
      await scrollToEnd(tester);

      expect(find.textContaining('Ding 39'), findsWidgets);
      expectLastAboveBar(tester);
      expectLastAboveFade(tester);
    });
  }
}
