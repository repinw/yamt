// K24 (S89): in the bar at 384 dp with the app fonts a long name is cut with
// "…" and the amount stands whole. K30, K31, K53: while the list saves or
// plans, it does not react to taps on an amount, on "x" and on back.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'collect_scenario.dart';
import 'round3_harness.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _longBrand =
    'Gutshof Hinterwald Bio Naturland Frische Weidemilch Spezialität';

void main() {
  setUpAll(loadAppFonts);

  searchTest('K24 (S89): a very long row name at 384 dp: line 1 is one line, '
      'the name ends with "…", the amount "100 g" stands whole', (
    tester,
  ) async {
    await openRound3(
      tester,
      essenSnack,
      theme: AppTheme.light(),
      hits: [hit('Apfel', brand: _longBrand, nutrition: fullLabel(52))],
    );
    await typeAndCollect(tester, 'Apfel', _longBrand);

    final line = find.textContaining(', 100 g');
    expectOneWholeLine(tester, line, 'line 1');
    final text = tester.widget<Text>(line.first).data!;
    expect(
      text,
      endsWith('…, 100 g'),
      reason: 'the name is cut, the amount not',
    );
    expect(text.length, lessThan('$_longBrand, 100 g'.length));
    expect(text, startsWith('Gutshof'));
    expect(find.text('52 kcal'), findsOneWidget, reason: 'line 2');
  });

  searchTest('K24 (S89): a short name at 384 dp is not cut', (tester) async {
    await openRound3(
      tester,
      essenSnack,
      theme: AppTheme.light(),
      hits: [hit('Apfel', brand: 'Vergro', nutrition: fullLabel(52))],
    );
    await typeAndCollect(tester, 'Apfel', 'Vergro');

    expect(find.text('Vergro, 100 g'), findsOneWidget);
    expect(find.textContaining('…'), findsNothing);
  });

  group('the list while it saves does not react', () {
    final hits = [
      hit('Apfel', brand: 'Vergro', nutrition: fullLabel(58)),
      hit('Reis', brand: 'Uncle', nutrition: fullLabel(117)),
    ];

    Future<void> openTwo(
      WidgetTester tester, {
      FlakyDiary? diary,
      FlakyPlans? planned,
    }) async {
      await openRound3(
        tester,
        essenSnack,
        hits: hits,
        diary: diary,
        planned: planned,
      );
      await typeAndCollect(tester, 'Apfel', 'Vergro');
      await typeAndCollect(tester, 'Reis', 'Uncle');
      await openList(tester, 2);
    }

    Future<void> tapLike(WidgetTester tester, Finder finder) async {
      if (finder.evaluate().isEmpty) return; // no node: it cannot be tapped
      await tester.tap(finder.first, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 100));
    }

    Future<void> expectFrozen(WidgetTester tester) async {
      await tapLike(tester, find.bySemanticsLabel('Menge Apfel ändern'));
      expect(find.text('Übernehmen'), findsNothing, reason: 'no amount sheet');
      await tapLike(tester, find.bySemanticsLabel('Apfel entfernen'));
      await tapLike(tester, find.bySemanticsLabel('Zurück zur Suche'));
      await phoneBack(tester);
      expect(find.text('Apfel'), findsOneWidget, reason: 'not removed');
      expect(find.text('Reis'), findsOneWidget);
      expect(find.byKey(searchFieldKey), findsNothing, reason: 'list stays');
      expect(find.text('Gesammeltes verwerfen?'), findsNothing);
    }

    searchTest('K30: while "Ins Tagebuch" saves: amount, "x" and back do '
        'nothing', (tester) async {
      final gate = Completer<void>();
      final diary = GatedDiary([gate]);
      await openTwo(tester, diary: diary);

      await tester.tap(find.textContaining('Ins Tagebuch'));
      await tester.pump(const Duration(milliseconds: 100));
      await expectFrozen(tester);

      gate.complete();
      await settle(tester);
      expect(diary.entries.map((e) => e.name).toSet(), {'Apfel', 'Reis'});
      expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
    });

    searchTest('K53: while "Planen" plans: amount, "x" and back do nothing', (
      tester,
    ) async {
      final plans = SlowPlans();
      await openTwo(tester, planned: plans);

      await tester.tap(find.text('Planen'));
      await tester.pump(const Duration(milliseconds: 100));
      await expectFrozen(tester);

      plans.release.complete();
      await settle(tester);
      expect(plans.plans.map((p) => p.name).toSet(), {'Apfel', 'Reis'});
      expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
    });
  });
}
