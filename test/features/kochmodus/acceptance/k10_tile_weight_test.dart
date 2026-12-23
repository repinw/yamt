// K10, part "Amount and name on the tile" (user decision 2026-12-22): where
// the amount is itself the weight the tile would show, the weight is not
// shown a second time; every other weight stays. A long food name widens the
// tile and is not cut. The real font (Geist) is loaded, since the test font
// makes every text wider than a phone shows it.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_tiles.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUpAll(loadAppFonts);

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  /// Opens the guide on a step that uses the one line [line]; it takes
  /// [grams] g of noodles (a known weight) unless it takes nothing with a
  /// weight; [weighed] is what the cook weighed.
  Future<void> open(
    WidgetTester tester,
    String line,
    String name, {
    int? grams,
    int? weighed,
    Map<String, int> estimates = const {},
    double width = 411,
    double? textScale,
    int portions = 4,
  }) async {
    final recipe = assignedRecipe(
      ingredients: [line],
      steps: ['$name zugeben.'],
      symbols: [noodleSymbols.first],
      stepLines: [
        [(0, name)],
      ],
      lineWeights: estimates,
    );
    addRecipe(harness, recipe);
    await harness.stock(tester, noodleStock());
    final base = guideRun(recipe, 0);
    final run = base.copyWith(
      portions: portions,
      lines: [
        for (final each in base.lines)
          each.copyWith(
            settlement: assigned(
              grams == null ? {'corn': 1} : {'noodles': grams},
            ),
            weighed: () => weighed,
          ),
      ],
    );
    await harness.store(tester, run);
    await harness.pumpRun(
      tester,
      run.id,
      locale: const Locale('de'),
      width: width,
      textScale: textScale,
      theme: AppTheme.light(),
    );
  }

  Finder tile() => find.byKey(tileKey('line-0'));

  // The weight is the amount: it stands once, in the title.
  for (final (name, line, food, grams, title) in [
    ('240 g Reis', '240 g Reis', 'Reis', 240, '240 g Reis'),
    ('200 ml Wasser', '200 ml Wasser', 'Wasser', 200, '200 ml Wasser'),
    ('1000 ml Milch', '1000 ml Milch', 'Milch', 1000, '1000 ml Milch'),
  ]) {
    testWidgets('K10: "$name" shows its weight once, in the title', (
      tester,
    ) async {
      await open(tester, line, food, grams: grams);

      expect(
        find.descendant(of: tile(), matching: textExactly(title)),
        findsOneWidget,
        reason: 'the tile shows ${textsIn(tester, tile())}',
      );
      expect(textsIn(tester, tile()), [
        title,
      ], reason: 'no weight line under "$title"');
      await closePage(tester);
    });
  }

  testWidgets('K10: "1000 g Mehl" is not repeated as "1 kg" under it', (
    tester,
  ) async {
    await open(tester, '1000 g Mehl', 'Mehl', grams: 1000);

    final texts = textsIn(tester, tile());
    expect(texts, hasLength(1), reason: 'the tile shows $texts');
    expect(texts.single, anyOf(startsWith('1000 g'), startsWith('1 kg')));
    expect(texts.single, endsWith('Mehl'));
    await closePage(tester);
  });

  testWidgets('K10: a weighed "1 Zwiebel" reads "90 g Zwiebel" with no '
      'weight under it', (tester) async {
    await open(tester, '1 Zwiebel', 'Zwiebel', grams: 90, weighed: 90);

    expect(
      find.descendant(of: tile(), matching: textExactly('90 g Zwiebel')),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    expect(
      textsIn(tester, tile()).where((text) => text.contains('90')),
      hasLength(1),
      reason: '"90 g" stands once',
    );
    await closePage(tester);
  });

  // The weight stays where the amount is not that weight.
  testWidgets('K10: a piece amount keeps its weight, also with the same '
      'number', (tester) async {
    await open(tester, '3 Zwiebel', 'Zwiebel', grams: 3);

    expect(
      find.descendant(of: tile(), matching: textExactly('3 Zwiebel')),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    expect(
      find.descendant(of: tile(), matching: textExactly('≈ 3 g')),
      findsOneWidget,
      reason:
          'the weight "≈ 3 g" stays; the tile shows '
          '${textsIn(tester, tile())}',
    );
    await closePage(tester);
  });

  testWidgets('K10: a piece amount keeps its weight', (tester) async {
    await open(tester, '2 Zwiebel', 'Zwiebel', grams: 160);

    expect(
      find.descendant(of: tile(), matching: textExactly('2 Zwiebel')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile(), matching: textExactly('≈ 160 g')),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    await closePage(tester);
  });

  testWidgets('K10: an estimate always shows, also with the '
      "amount's number", (tester) async {
    await open(tester, '2 EL Öl', 'Öl', estimates: const {'2 EL Öl': 2});

    expect(
      find.descendant(of: tile(), matching: textExactly('2 EL Öl')),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    expect(joined(tester, tile()), contains('≈ 2 g'));
    await closePage(tester);
  });

  testWidgets('K10: "1 Prise Salz" keeps its amount', (tester) async {
    await open(tester, '1 Prise Salz', 'Salz');

    expect(
      find.descendant(of: tile(), matching: textExactly('1 Prise Salz')),
      findsOneWidget,
      reason: 'the tile shows ${textsIn(tester, tile())}',
    );
    expect(
      find.descendant(of: tile(), matching: textExactly('Salz')),
      findsNothing,
      reason: 'the name does not stand alone',
    );
    await closePage(tester);
  });

  // A long food name.
  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('K10: "Kichererbsennudeln" widens the tile and is not cut at '
        'text scale $scale', (tester) async {
      final errors = FlutterErrorLog();
      try {
        await open(
          tester,
          '300 g Kichererbsennudeln',
          'Kichererbsennudeln',
          grams: 300,
          textScale: scale,
        );

        final title = paragraphWhere(
          (words) => words.contains('Kichererbsennudeln'),
          within: tile(),
          description: 'the amount and name',
        );
        expect(title, findsOneWidget, reason: '${textsIn(tester, tile())}');
        final render = tester.renderObject<RenderParagraph>(title);
        final text = plainWords(render.text.toPlainText());
        final at = text.indexOf('Kichererbsennudeln');
        final lines = render
            .getBoxesForSelection(
              TextSelection(
                baseOffset: at,
                extentOffset: at + 'Kichererbsennudeln'.length,
              ),
            )
            .map((box) => ((box.top + box.bottom) / 2).round())
            .toSet();
        expect(lines.length, 1, reason: 'the food name stands on one line');
        expectShownInFull(tester, title);
        expectNotClipped(tester, title, 'the amount and name');

        // The tile is wider than its column where the word needs it, and
        // stays inside the tiles.
        final tiles = tester.getSize(find.byType(KochmodusStepTiles)).width;
        final columns = scale > kochmodusLargeText
            ? AppGraphit.stepTileColumnsLargeText
            : AppGraphit.stepTileColumns;
        final share = (tiles - AppSpacing.xs * (columns - 1)) / columns;
        expect(
          tester.getSize(tile()).width,
          greaterThan(share + 0.5),
          reason: 'the long name widens the tile',
        );
        expect(
          tester.getRect(tile()).right,
          lessThanOrEqualTo(
            tester.getRect(find.byType(KochmodusStepTiles)).right + 0.5,
          ),
        );
        expectOnlyKnownErrors(errors);
      } finally {
        errors.stop();
      }
      await closePage(tester);
    });
  }
}
