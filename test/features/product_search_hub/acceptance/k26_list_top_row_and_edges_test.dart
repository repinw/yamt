import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

const _width = 384.0;
const _planArrowKey = Key('eat_page_plan_days_button');

Future<void> _listWithTwo(WidgetTester tester, {double textScale = 1}) async {
  await openRound3(
    tester,
    essenSnack,
    theme: AppTheme.light(),
    textScale: textScale,
    hits: appleAndRice(),
  );
  await typeAndCollect(tester, 'Apfel', 'Vergro');
  await typeAndCollect(tester, 'Reis', 'Uncle');
  await openList(tester, 2);
}

void main() {
  setUpAll(loadAppFonts);

  for (final scale in [1.0, 2.0]) {
    searchTest('K26 (S80): the top row at 384 dp, text $scale: back arrow, '
        'day and meal beside it at the left, "Planen" and its arrow at the '
        'right, nothing cut', (tester) async {
      await _listWithTwo(tester, textScale: scale);

      final back = tester.getRect(
        find.bySemanticsLabel('Zurück zur Suche').first,
      );
      expect(
        find.text('Heute · Snack'),
        findsOneWidget,
        reason: 'day and meal',
      );
      expect(find.text('Planen'), findsOneWidget, reason: 'the part "Planen"');
      expect(find.byKey(_planArrowKey), findsOneWidget, reason: 'its arrow');
      final pill = tester.getRect(find.text('Heute · Snack'));
      final plan = tester.getRect(find.text('Planen'));
      final arrow = tester.getRect(find.byKey(_planArrowKey));

      expect(pill.left, greaterThanOrEqualTo(back.right - 1), reason: 'beside');
      expect(
        pill.left,
        lessThan(_width / 2),
        reason: 'day and meal at the left',
      );
      expect(arrow.right, lessThanOrEqualTo(_width), reason: 'the arrow fits');
      expect(arrow.left, greaterThanOrEqualTo(plan.right - 1));
      expect(
        plan.right,
        greaterThan(_width / 2),
        reason: '"Planen" at the right',
      );
      expectTextWhole(tester, find.text('Heute · Snack'));
      expectTextWhole(tester, find.text('Planen'));
      expect(find.textContaining('…'), findsNothing, reason: 'nothing cut');
      if (scale == 1.0) {
        expect(
          (plan.center.dy - pill.center.dy).abs(),
          lessThan(12),
          reason: 'one row at text size 1.0',
        );
        expect(plan.left, greaterThan(pill.right), reason: '"Planen" after it');
      }
    });
  }

  searchTest('K26 (S80): "Planen" stands at the top, not at the bottom; '
      'the button "Ins Tagebuch" stays fixed there', (tester) async {
    await _listWithTwo(tester);
    expect(find.text('Planen'), findsOneWidget, reason: 'one "Planen"');
    final plan = tester.getRect(find.text('Planen'));
    final firstRow = tester.getRect(find.text('Apfel'));
    expect(plan.bottom, lessThan(firstRow.top), reason: 'above the rows');
    final save = tester.getRect(find.text('Ins Tagebuch 239 kcal'));
    expect(
      save.top,
      greaterThan(tester.getRect(find.text('Noch etwas')).bottom),
    );
    expect(find.text('Einplanen'), findsNothing, reason: 'today is not later');
  });

  searchTest('K26 (S80): a tap on day and meal still changes them', (
    tester,
  ) async {
    await _listWithTwo(tester);
    expect(find.text('Heute · Snack'), findsOneWidget);
    await tester.tap(find.text('Heute · Snack'));
    await settle(tester);
    expect(find.text('Abendessen'), findsWidgets, reason: 'the menu opens');
  });

  searchTest(
    'K89: the amounts end on one right edge, the kcal stand in bars of '
    'one width',
    (tester) async {
      await _listWithTwo(tester);
      for (final (amount, kcal) in [
        ('90 g', '52 kcal'),
        ('160 g', '187 kcal'),
      ]) {
        expect(find.text(amount), findsOneWidget, reason: amount);
        expect(find.text(kcal), findsOneWidget, reason: kcal);
        expect(
          tester.getRect(find.text(amount)).right,
          closeTo(tester.getRect(find.text('90 g')).right, 0.5),
          reason: 'the amounts end on one right edge',
        );
        expect(
          find.descendant(
            of: find.byKey(AppKcalPicture.barKey),
            matching: find.text(kcal),
          ),
          findsOneWidget,
        );
      }
    },
  );

  searchTest('K56: the amount in the diary list opens with the old number '
      'selected, and a typed 200 replaces 145', (tester) async {
    await openRound3(
      tester,
      essenSnack,
      off: await serverWith(
        eaten: [serverBirne],
        raw: [serverBirne],
        perWord: true,
      ),
    );
    await typeAndCollect(tester, 'Birne', 'Birne');
    await openList(tester, 1);
    expect(find.text('145 g'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Menge Birne ändern'));
    await settle(tester);
    final before = sheetField(tester);
    expect(before.text, '145');
    expect(
      (before.selection.start, before.selection.end),
      (0, 3),
      reason: 'the old number is selected',
    );
    await typeLikeAKeyboard(tester, '200');
    expect(sheetField(tester).text, '200', reason: 'not "145200"');
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect(find.text('200 g'), findsOneWidget);
  });
}
