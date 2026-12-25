// K24 (S89, round 3): in Essen the bar names the food as the row I tapped
// named it, then a comma and the amount. A long name wraps and shows in full,
// the amount never breaks inside (review 2026-12-25).
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show TextSelection;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Text;
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'k53_support.dart' show setListAmount;
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

void main() {
  setUpAll(loadAppFonts);

  searchTest('K24 (S89): the brand hit "Apfel", Vergro, 90 g, row "Vergro": '
      '"Vergro, 90 g" and "52 kcal"', (tester) async {
    await openRound3(
      tester,
      essenSnack,
      theme: AppTheme.light(),
      hits: appleAndRice(),
    );
    await typeAndCollect(tester, 'Apfel', 'Vergro');
    expect(
      find.text(barText('Vergro', '90 g')),
      findsOneWidget,
      reason: 'line 1',
    );
    expect(
      find.text(barText('Apfel', '90 g')),
      findsNothing,
      reason: 'not the product',
    );
    expect(find.text('52 kcal'), findsOneWidget, reason: 'line 2');
    expect(find.text('Ins Tagebuch'), findsOneWidget);
  });

  searchTest('K24 (S89): a second food: line 1 names the row of the food '
      'taken last, line 2 sums up', (tester) async {
    await openRound3(
      tester,
      essenSnack,
      theme: AppTheme.light(),
      hits: appleAndRice(),
    );
    await typeAndCollect(tester, 'Apfel', 'Vergro');
    await typeAndCollect(tester, 'Reis', 'Uncle');
    expect(find.text(barText('Uncle', '160 g')), findsOneWidget);
    expect(find.text('zusammen 239 kcal'), findsOneWidget);
    expect(find.text(barText('Vergro', '90 g')), findsNothing);
  });

  searchTest('K24 (S89): a drink, 100 ml: "<row name>, 100 ml"', (
    tester,
  ) async {
    await openRound3(
      tester,
      essenSnack,
      theme: AppTheme.light(),
      hits: [
        hit('Saft', brand: 'Milbona', size: '1 l', nutrition: fullLabel(45)),
      ],
    );
    await typeAndCollect(tester, 'Saft', 'Milbona');
    expect(
      find.text(barText('Milbona', '100 ml')),
      findsOneWidget,
      reason: 'line 1',
    );
    expect(find.text('45 kcal'), findsOneWidget, reason: 'line 2');
  });

  searchTest('K24 (S89): Birne 145 g, then "Birne", Babylove 100 g (row '
      '"Babylove"): "Babylove, 100 g" and "zusammen 146 kcal"', (tester) async {
    await openRound3(
      tester,
      essenSnack,
      theme: AppTheme.light(),
      off: await serverWith(
        eaten: [serverBirne],
        raw: [serverBirne],
        perWord: true,
        hits: [
          hit(
            'Birne',
            brand: 'Babylove',
            size: '190 g',
            nutrition: fullLabel(62),
          ),
        ],
      ),
    );
    await typeSearch(tester, 'Birne');
    await collect(tester, 'Birne');
    expect(
      find.text(barText('Birne', '145 g')),
      findsOneWidget,
      reason: 'generic row',
    );
    expect(find.text('84 kcal'), findsOneWidget);

    await typeSearch(tester, 'Birne');
    expect(plusLike('Babylove'), findsOneWidget);
    await tester.tap(plusLike('Babylove'));
    await settle(tester);
    expect(
      find.text(barText('Babylove', '100 g')),
      findsOneWidget,
      reason: 'line 1',
    );
    expect(
      find.text(barText('Birne', '100 g')),
      findsNothing,
      reason: 'not the product',
    );
    expect(find.text('zusammen 146 kcal'), findsOneWidget, reason: 'line 2');
  });

  searchTest('K24 (S89): an AI estimate "Gemischter Salat", 250 g, on a '
      '384 dp phone: the name shows in full, the amount whole', (tester) async {
    await openRound3(
      tester,
      essenSnack,
      theme: AppTheme.light(),
      hits: appleAndRice(),
      moreOverrides: [
        foodEstimateRepositoryProvider.overrideWithValue(
          const FixedEstimates('Gemischter Salat'),
        ),
      ],
    );
    await typeAndCollect(tester, 'Apfel', 'Vergro');
    await askTheAi(tester, description: 'Gemischter Salat');
    await confirmMainButton(tester);
    await openList(tester, 2);
    await setListAmount(tester, 'Gemischter Salat', 250);
    await backToSearchFromList(tester);

    expect(barOf(2), findsWidgets, reason: 'the estimate joined');
    final line = find.text(barText('Gemischter Salat', '250 g'));
    expect(line, findsOneWidget, reason: 'line 1: the whole name and amount');
    expectOneWholeLine(tester, find.textContaining('zusammen'), 'line 2');
    expect(
      tester.getRect(line).bottom,
      lessThanOrEqualTo(
        tester.getRect(find.textContaining('zusammen')).top + 1,
      ),
      reason: 'line 1 stands above line 2',
    );
    final text = tester.widget<Text>(line).data!;
    final amount = tester
        .renderObject<RenderParagraph>(line)
        .getBoxesForSelection(
          TextSelection(
            baseOffset: text.length - '250 g'.length,
            extentOffset: text.length,
          ),
        );
    expect(
      {for (final box in amount) box.top.round()},
      hasLength(1),
      reason: '"250 g" never breaks inside',
    );
  });
}
