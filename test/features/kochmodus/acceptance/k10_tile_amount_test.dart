// K10, part "Amount and name on the tile" of the kochmodus criteria (user
// decision 2026-12-22): a tile shows the line's amount in this cooking before
// the food's name as one text ("4 EL Öl"), the strongest text of the tile;
// the weight and the state stand under it; a weight that is the amount itself
// is not shown a second time. Texts are compared with no-break spaces read as
// plain spaces.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../../../helpers/look_text_checks.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

/// A row of the table: the recipe line, the portions cooked (4 is the
/// recipe's own), what is said, and what the tile must read.
typedef _Row = ({
  String line,
  String name,
  int portions,
  String? said,
  bool ignored,
  String title,
  Map<String, int> estimates,
  int? takeGrams,
  String? weight,
  String? state,
  bool noWeightNoState,
});

_Row _row({
  required String line,
  required String name,
  required String title,
  int portions = 4,
  String? said,
  bool ignored = false,
  Map<String, int> estimates = const {},
  int? takeGrams,
  String? weight,
  String? state,
  bool noWeightNoState = false,
}) => (
  line: line,
  name: name,
  portions: portions,
  said: said,
  ignored: ignored,
  title: title,
  estimates: estimates,
  takeGrams: takeGrams,
  weight: weight,
  state: state,
  noWeightNoState: noWeightNoState,
);

final _rows = <(String, _Row)>[
  (
    "2 EL Öl at the recipe's portions",
    _row(
      line: '2 EL Öl',
      name: 'Öl',
      title: '2 EL Öl',
      estimates: {'2 EL Öl': 24},
      weight: '≈ 24 g',
      state: 'wiegen',
    ),
  ),
  (
    '2 EL Öl at twice the portions',
    _row(
      line: '2 EL Öl',
      name: 'Öl',
      portions: 8,
      title: '4 EL Öl',
      estimates: {'2 EL Öl': 24},
      weight: '≈ 48 g',
      state: 'wiegen',
    ),
  ),
  (
    "1 Zwiebel at the recipe's portions",
    _row(
      line: '1 Zwiebel',
      name: 'Zwiebel',
      title: '1 Zwiebel',
      estimates: {'1 Zwiebel': 80},
      weight: '≈ 80 g',
      state: 'wiegen',
    ),
  ),
  (
    '1 Zwiebel at twice the portions',
    _row(
      line: '1 Zwiebel',
      name: 'Zwiebel',
      portions: 8,
      title: '2 Zwiebel',
      estimates: {'1 Zwiebel': 80},
      weight: '≈ 160 g',
      state: 'wiegen',
    ),
  ),
  (
    "1 Dose Mais at the recipe's portions",
    _row(
      line: '1 Dose Mais',
      name: 'Mais',
      title: '1 Dose Mais',
      estimates: {'1 Dose Mais': 285},
      weight: '≈ 285 g',
      state: 'wiegen',
    ),
  ),
  (
    '1 Dose Mais at twice the portions',
    _row(
      line: '1 Dose Mais',
      name: 'Mais',
      portions: 8,
      title: '2 Dose Mais',
      estimates: {'1 Dose Mais': 285},
      weight: '≈ 570 g',
      state: 'wiegen',
    ),
  ),
  (
    "240 g Reis at the recipe's portions",
    _row(
      line: '240 g Reis',
      name: 'Reis',
      title: '240 g Reis',
      takeGrams: 240,
      noWeightNoState: true,
    ),
  ),
  (
    '240 g Reis at twice the portions',
    _row(
      line: '240 g Reis',
      name: 'Reis',
      portions: 8,
      title: '480 g Reis',
      takeGrams: 480,
      noWeightNoState: true,
    ),
  ),
  (
    "200 ml Wasser at the recipe's portions",
    _row(
      line: '200 ml Wasser',
      name: 'Wasser',
      title: '200 ml Wasser',
      takeGrams: 200,
      noWeightNoState: true,
    ),
  ),
  (
    '200 ml Wasser at twice the portions',
    _row(
      line: '200 ml Wasser',
      name: 'Wasser',
      portions: 8,
      title: '400 ml Wasser',
      takeGrams: 400,
      noWeightNoState: true,
    ),
  ),
  (
    '2 EL Mayonnaise, said "3 EL Mayo"',
    _row(
      line: '2 EL Mayonnaise',
      name: 'Mayonnaise',
      said: '3 EL Mayo',
      title: '3 EL Mayonnaise',
      estimates: {'2 EL Mayonnaise': 30},
      weight: '≈',
      state: 'statt 2 EL',
    ),
  ),
  (
    '2 EL Mayonnaise at twice the portions, said "3 EL Mayo"',
    _row(
      line: '2 EL Mayonnaise',
      name: 'Mayonnaise',
      portions: 8,
      said: '3 EL Mayo',
      title: '3 EL Mayonnaise',
      estimates: {'2 EL Mayonnaise': 30},
      weight: '≈',
      state: 'statt 4 EL',
    ),
  ),
  (
    '1 TL Kümmel left out',
    _row(
      line: '1 TL Kümmel',
      name: 'Kümmel',
      ignored: true,
      title: '1 TL Kümmel',
      state: 'weggelassen',
      noWeightNoState: true,
    ),
  ),
  (
    '1 TL Kümmel left out at twice the portions',
    _row(
      line: '1 TL Kümmel',
      name: 'Kümmel',
      portions: 8,
      ignored: true,
      title: '2 TL Kümmel',
      state: 'weggelassen',
      noWeightNoState: true,
    ),
  ),
];

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  /// Opens the guide on a step that uses the one line [row.line].
  Future<void> open(
    WidgetTester tester,
    _Row row, {
    double width = 800,
    double? textScale,
  }) async {
    final recipe = assignedRecipe(
      ingredients: [row.line],
      steps: ['${row.name} zugeben.'],
      stepLines: [
        [(0, row.name)],
      ],
      lineWeights: {
        for (final MapEntry(:key, :value) in row.estimates.entries) key: value,
      },
    );
    addRecipe(harness, recipe);
    await harness.stock(tester, noodleStock());
    final base = guideRun(recipe, 0);
    final run = base.copyWith(
      portions: row.portions,
      lines: [
        for (final line in base.lines)
          if (row.ignored)
            line.copyWith(settlement: const LineIgnored())
          else if (row.takeGrams != null)
            line.copyWith(settlement: assigned({'noodles': row.takeGrams!}))
          else if (row.said != null)
            line
          else
            // No usable Vorrat weight (a can of corn with no weight of its
            // own): the harness's take of 200 g noodles on line-0 would be
            // this line's weight, not the recipe's estimate (K17).
            line.copyWith(settlement: assigned({'corn': 1})),
      ],
    );
    await harness.store(tester, run);
    await harness.pumpRun(
      tester,
      run.id,
      locale: const Locale('de'),
      width: width,
      textScale: textScale,
    );
    if (row.said != null) await sayAmount(tester, harness, row.said!);
  }

  Finder tileOf(WidgetTester tester) => find.byKey(tileKey('line-0'));

  for (final (name, row) in _rows) {
    testWidgets('K10: $name reads "${row.title}"', (tester) async {
      await open(tester, row);
      final tile = tileOf(tester);

      // The amount and the name stand in two texts, the amount first (K10).
      expectTitle(tester, tile, row.title);
      // Must not: a plural formed by the tile (checked below).
      final text = joined(tester, tile);
      expect(text, isNot(contains('Zwiebeln')));
      if (row.weight case final weight?) {
        expect(text, contains(weight));
      }
      if (row.state case final state?) {
        expect(
          find.descendant(of: tile, matching: textExactly(state)),
          findsOneWidget,
          reason: 'state "$state" on ${textsIn(tester, tile)}',
        );
      }
      if (row.noWeightNoState) {
        // Nothing but the amount and the name, and "weggelassen" for a line
        // left out: no weight, no "wiegen", no "≈".
        final rest = [
          for (final shown in textsIn(tester, tile))
            if (shown != splitTitle(row.title).amount &&
                shown != splitTitle(row.title).name &&
                shown != row.state)
              shown,
        ];
        expect(rest, isEmpty, reason: 'nothing else stands on the tile');
      }
      await closePage(tester);
    });
  }

  testWidgets('K10: "1 Zwiebel" said as "Zwiebel 90 g" reads "90 g Zwiebel" '
      'with "90 g" once', (tester) async {
    final row = _row(
      line: '1 Zwiebel',
      name: 'Zwiebel',
      said: 'Zwiebel 90 g',
      title: '90 g Zwiebel',
      estimates: {'1 Zwiebel': 80},
    );
    await open(tester, row);
    final tile = tileOf(tester);

    expectTitle(tester, tile, '90 g Zwiebel');
    final text = joined(tester, tile);
    expect(RegExp(r'90\s*g\b').allMatches(text), hasLength(1));
    expect(text, isNot(contains('≈')));
    await closePage(tester);
  });

  testWidgets('K10: "Petersilie" has no amount: the name alone, a weight line '
      'and "wiegen"', (tester) async {
    await open(
      tester,
      _row(line: 'Petersilie', name: 'Petersilie', title: 'Petersilie'),
    );
    final tile = tileOf(tester);

    expect(
      find.descendant(of: tile, matching: textExactly('Petersilie')),
      findsOneWidget,
    );
    final text = joined(tester, tile);
    expect(text, anyOf(contains('≈'), contains('Gewicht fehlt')));
    expect(
      find.descendant(of: tile, matching: textExactly('wiegen')),
      findsOneWidget,
    );
    await closePage(tester);
  });

  testWidgets('K10: "Petersilie" at twice the portions is still "Petersilie"', (
    tester,
  ) async {
    await open(
      tester,
      _row(
        line: 'Petersilie',
        name: 'Petersilie',
        title: 'Petersilie',
        portions: 8,
      ),
    );

    expect(
      find.descendant(of: tileOf(tester), matching: textExactly('Petersilie')),
      findsOneWidget,
    );
    await closePage(tester);
  });

  testWidgets('K10: amount and name are the strongest text of the tile', (
    tester,
  ) async {
    await open(
      tester,
      _row(
        line: '2 EL Öl',
        name: 'Öl',
        title: '2 EL Öl',
        estimates: {'2 EL Öl': 24},
      ),
    );
    final tile = tileOf(tester);
    final title = find.descendant(
      of: tile,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is RichText && plain(widget.text.toPlainText()) == '2 EL',
      ),
    );
    expect(title, findsOneWidget, reason: '${textsIn(tester, tile)}');
    TextStyle? styleOf(RichText rich) => rich.text.style;
    final strong = styleOf(tester.widget<RichText>(title));
    final others = [
      for (final rich in tester.widgetList<RichText>(
        find.descendant(of: tile, matching: find.byType(RichText)),
      ))
        // The picture (its letter) is no text of the tile.
        // The amount "2 EL" is the strong text; the name "Öl" stands with it.
        if (plain(rich.text.toPlainText()) != '2 EL' &&
            plain(rich.text.toPlainText()) != 'Öl' &&
            find
                .ancestor(
                  of: find.byWidget(rich),
                  matching: find.byType(AppItemPicture),
                )
                .evaluate()
                .isEmpty)
          styleOf(rich),
    ];
    expect(others, isNotEmpty);
    for (final other in others) {
      expect(
        strong?.fontSize ?? 0,
        greaterThanOrEqualTo(other?.fontSize ?? 0),
        reason: 'not smaller than the weight or the state',
      );
      expect(
        strong?.fontWeight?.value ?? 400,
        greaterThanOrEqualTo(other?.fontWeight?.value ?? 400),
        reason: 'not lighter than the weight or the state',
      );
    }
    final nameStyle = styleOf(
      tester.widget<RichText>(
        find.descendant(
          of: tile,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is RichText && plain(widget.text.toPlainText()) == 'Öl',
          ),
        ),
      ),
    );
    for (final other in others) {
      expect(
        nameStyle?.fontSize ?? 0,
        greaterThanOrEqualTo(other?.fontSize ?? 0),
        reason: 'the name is not smaller than the weight or the state',
      );
    }
    expect(
      others.any(
        (other) =>
            (strong?.fontSize ?? 0) > (other?.fontSize ?? 0) ||
            (strong?.fontWeight?.value ?? 400) >
                (other?.fontWeight?.value ?? 400),
      ),
      isTrue,
      reason: 'stronger than at least the state',
    );
    await closePage(tester);
  });

  // Look: number and unit never break apart; nothing cut or overflowing.
  for (final scale in [1.3, 2.0]) {
    for (final (name, row) in [
      (
        '4 EL Öl',
        _row(
          line: '2 EL Öl',
          name: 'Öl',
          portions: 8,
          title: '4 EL Öl',
          estimates: {'2 EL Öl': 24},
        ),
      ),
      (
        '480 g Reis',
        _row(
          line: '240 g Reis',
          name: 'Reis',
          portions: 8,
          title: '480 g Reis',
          takeGrams: 480,
        ),
      ),
      (
        '2 Dose Mais',
        _row(
          line: '1 Dose Mais',
          name: 'Mais',
          portions: 8,
          title: '2 Dose Mais',
          estimates: {'1 Dose Mais': 285},
        ),
      ),
    ]) {
      testWidgets('K10: "$name" stays whole and uncut at text scale $scale, '
          'width 320', (tester) async {
        final errors = FlutterErrorLog();
        try {
          await open(tester, row, width: 320, textScale: scale);
          final tile = tileOf(tester);
          final parts = splitTitle(row.title);
          final name = paragraphWhere(
            (words) => words == parts.name,
            within: tile,
            description: 'the name "${parts.name}"',
          );
          expect(name, findsOneWidget, reason: '${textsIn(tester, tile)}');
          expectShownInFull(tester, name);
          expectNotClipped(tester, name, 'the name');
          final title = paragraphWhere(
            (words) => words == parts.amount,
            within: tile,
            description: 'the amount "${parts.amount}"',
          );
          expect(title, findsOneWidget, reason: '${textsIn(tester, tile)}');
          final raw = tester
              .renderObject<RenderParagraph>(title)
              .text
              .toPlainText();
          expect(
            raw,
            matches(RegExp(r'^[\d.,]+[\u00A0\u202F]\S')),
            reason:
                'number and its unit or word are joined by a no-break '
                'space in "$raw"',
          );
          expectPartsOnOneLine(tester, title, [parts.amount]);
          expectShownInFull(tester, title);
          expectNotClipped(tester, title, 'the amount');
          expectOnlyKnownErrors(errors);
        } finally {
          errors.stop();
        }
        await closePage(tester);
      });
    }
  }
}
