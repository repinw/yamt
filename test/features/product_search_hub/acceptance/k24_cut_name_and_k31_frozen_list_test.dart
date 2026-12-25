// K24 (review 2026-12-25): in the bar at 384 dp with the app fonts a long
// name wraps and shows in full, the amount stands whole. K30, K31, K53: while
// the list saves or plans, it does not react to taps on an amount, on "x" and
// on back.
import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/utils/no_break_space.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'collect_scenario.dart';
import 'round3_harness.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _longBrand =
    'Gutshof Hinterwald Bio Naturland Frische Weidemilch Spezialität';

void main() {
  setUpAll(loadAppFonts);

  searchTest('K24, K38 (review 2026-12-25, user rule 2026-12-17 "A: ganz '
      'zeigen"): a very long row name at 384 dp wraps and shows in full, has '
      'no "…", and "100 g" stays on one line', (tester) async {
    await openRound3(
      tester,
      essenSnack,
      theme: AppTheme.light(),
      hits: [hit('Apfel', brand: _longBrand, nutrition: fullLabel(52))],
    );
    await typeAndCollect(tester, 'Apfel', _longBrand);

    final line = find.text(barText(_longBrand, '100 g'));
    expect(line, findsOneWidget, reason: 'the whole name and the amount');
    final text = tester.widget<Text>(line).data!;
    expect(text, isNot(contains('…')), reason: 'nothing is cut');
    expect(text, contains(', 100${noBreakSpace}g'), reason: 'no-break space');
    expect(text, startsWith('Gutshof'));
    final paragraph = tester.renderObject<RenderParagraph>(line);
    expect(paragraph.didExceedMaxLines, isFalse, reason: 'no line dropped');
    final all = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: text.length),
    );
    expect(
      {for (final box in all) box.top.round()}.length,
      greaterThan(1),
      reason: 'a name this long wraps to more lines at 384 dp',
    );
    final amount = paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: text.length - '100 g'.length,
        extentOffset: text.length,
      ),
    );
    expect(
      {for (final box in amount) box.top.round()},
      hasLength(1),
      reason: '"100 g" never breaks inside',
    );
    expect(tester.takeException(), isNull, reason: 'no overflow');
    expect(find.text('52 kcal'), findsOneWidget, reason: 'kcal stay whole');
  });

  searchTest('K24: a short name at 384 dp stays on one line, with a no-break '
      'space inside the amount and a normal one after the comma', (
    tester,
  ) async {
    await openRound3(
      tester,
      essenSnack,
      theme: AppTheme.light(),
      hits: [hit('Apfel', brand: 'Vergro', nutrition: fullLabel(52))],
    );
    await typeAndCollect(tester, 'Apfel', 'Vergro');

    final line = find.text(barText('Vergro', '100 g'));
    expect(line, findsOneWidget);
    final text = tester.widget<Text>(line).data!;
    expect(text, 'Vergro, 100${noBreakSpace}g');
    expect(text.contains('\u00A0 '), isFalse);
    expect(find.textContaining('…'), findsNothing);
    expectOneWholeLine(tester, line, 'line 1');
  });

  // (name, whether its longest word fits beside the button)
  for (final (name, fitsBeside) in [
    ('Pelmeni mit Hähnchenfleischfüllung', false),
    ('Gemischter Salat', true),
  ]) {
    searchTest('K24 (review 2026-12-25): "$name" at 384 dp: no word breaks '
        'inside, the button ${fitsBeside ? 'stays beside' : 'stands below'} '
        'the text', (tester) async {
      await openRound3(
        tester,
        essenSnack,
        theme: AppTheme.light(),
        hits: [hit('Apfel', brand: name, nutrition: fullLabel(52))],
      );
      await typeAndCollect(tester, 'Apfel', name);

      final line = find.text(barText(name, '100 g'));
      expect(line, findsOneWidget);
      final text = tester.widget<Text>(line).data!;
      final paragraph = tester.renderObject<RenderParagraph>(line);
      var start = 0;
      for (final word in text.split(' ')) {
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: start + word.length),
        );
        expect(
          {for (final box in boxes) box.top.round()},
          hasLength(1),
          reason: '"$word" stands on one line',
        );
        start += word.length + 1;
      }
      final button = tester.getRect(find.text('Ins Tagebuch'));
      expect(
        button.top,
        fitsBeside
            ? lessThan(tester.getRect(line).bottom)
            : greaterThan(tester.getRect(line).bottom),
        reason: 'the place of the button',
      );
      expect(tester.takeException(), isNull, reason: 'no overflow');
    });
  }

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
