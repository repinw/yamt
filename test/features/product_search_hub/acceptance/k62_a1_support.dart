// Support of the acceptance tests of K62 (A1, round 4 of #940): what a hit
// row and the line above its group show for a typed amount. The example
// values are those of the criteria's paragraph "The rows, A1", not those of
// the server examples (their protein and fat values differ).
import 'package:flutter/widgets.dart' show Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/utils/no_break_space.dart';

import 'a2_support.dart';
import 'generic_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

/// A plain food of the criteria's fixtures: [kcal], [fat], [carbs] and
/// [protein] per 100 g (or per 100 ml with [basis] "ml").
Map<String, Object?> plainFood(
  String id,
  String name, {
  required double kcal,
  required double fat,
  required double carbs,
  required double protein,
  String basis = 'g',
  List<(String, String, double, bool)> portions = const [],
}) => serverFood(
  id: id,
  name: name,
  note: null,
  icon: id,
  basis: basis,
  kcal: kcal,
  fat: fat,
  carbs: carbs,
  protein: protein,
  portions: portions,
);

/// Generic Apfel: 58 kcal, F 0,5, KH 11,7, E 0,4 per 100 g, with the pieces
/// of the server (small 90 g, medium 125 g).
final Map<String, Object?> fixtureApfel = plainFood(
  'apfel',
  'Apfel',
  kcal: 58,
  fat: 0.5,
  carbs: 11.7,
  protein: 0.4,
  portions: const [
    ('small', '1 Stück, klein', 90.0, true),
    ('medium', '1 Stück, mittel', 125.0, true),
  ],
);

/// Generic "Milch, 3,5 % Fett": 62 kcal, F 3,5, KH 4,8, E 3,3 per 100 ml.
final Map<String, Object?> fixtureMilch = plainFood(
  'milch',
  'Milch',
  kcal: 62,
  fat: 3.5,
  carbs: 4.8,
  protein: 3.3,
  basis: 'ml',
);

/// Generic Mehl: 348 kcal, F 1, KH 72, E 10 per 100 g.
final Map<String, Object?> fixtureMehl = plainFood(
  'mehl',
  'Mehl',
  kcal: 348,
  fat: 1,
  carbs: 72,
  protein: 10,
);

/// Generic Skyr: 63 kcal, F 0,2, KH 4, E 11 per 100 g.
final Map<String, Object?> fixtureSkyr = plainFood(
  'skyr',
  'Skyr',
  kcal: 63,
  fat: 0.2,
  carbs: 4,
  protein: 11,
);

/// The lines that stand above a group: "für 200 g" or "je 100 g/ml".
final RegExp _linePattern = RegExp(r'^(für [\d.,]+ (g|kg|ml|l)|je 100 g/ml)$');

/// A line of a group found on the page: its text and where it stands.
typedef GroupLine = ({String text, double y, double x});

/// Every line text of a group that the page shows outside the bars of its
/// rows, with its place.
List<GroupLine> groupLines(WidgetTester tester) {
  final inBar = find
      .descendant(of: find.byKey(kcalBarKey), matching: find.byType(Text))
      .evaluate()
      .toSet();
  final texts = find.byElementPredicate(
    (element) => element.widget is Text && !inBar.contains(element),
  );
  return [
    for (var i = 0; i < texts.evaluate().length; i++)
      if (_linePattern.hasMatch(tester.widget<Text>(texts.at(i)).data ?? ''))
        (
          text: tester.widget<Text>(texts.at(i)).data!,
          y: tester.getCenter(texts.at(i)).dy,
          x: tester.getCenter(texts.at(i)).dx,
        ),
  ];
}

/// Expects what the kcal of the two groups hold for. Since K88 no line stands
/// above the card or beside "Bestimmte Marke"; the bar of every row says it.
/// [card] is that of the card on top, [brand] that of the rows below the
/// heading: "für 200 g" where a row of the group is converted (the rows whose
/// unit does not fit still say "je 100 …"), "je 100 g/ml" where none is.
/// `null` makes no claim about the group.
void expectLines(WidgetTester tester, {String? card, String? brand}) {
  expect(groupLines(tester), isEmpty, reason: 'no line outside the bars');
  final heading = find.text('Bestimmte Marke');
  final headingY = heading.evaluate().isEmpty
      ? double.infinity
      : tester.getCenter(heading).dy;
  if (brand != null) {
    expect(heading, findsOneWidget, reason: 'the heading "Bestimmte Marke"');
  }
  final ofCard = <String>[];
  final ofBrand = <String>[];
  for (var i = 0; i < searchRows.evaluate().length; i++) {
    final row = searchRows.at(i);
    final reference = referenceOf(tester, row);
    if (reference.isEmpty) continue;
    (tester.getCenter(row).dy < headingY ? ofCard : ofBrand).add(reference);
  }
  for (final (group, line, references) in [
    ('the card on top', card, ofCard),
    ('"Bestimmte Marke"', brand, ofBrand),
  ]) {
    if (line == null) continue;
    final per100 = anyOf('je 100 g', 'je 100 ml');
    if (line == 'je 100 g/ml') {
      expect(references, everyElement(per100), reason: group);
      expect(references, isNotEmpty, reason: group);
    } else {
      expect(references, contains(line), reason: group);
      expect(references, everyElement(anyOf(line, per100)), reason: group);
    }
  }
}

/// What one row has to show.
class RowShows {
  /// Creates the expectation.
  const new(
    this.name,
    this.names, {
    required this.kcal,
    this.fat,
    this.carbs,
    this.protein,
    this.stock,
    this.end,
    this.exact = false,
    this.pencil = false,
  });

  /// The text that finds the row ([exact]: the row whose title is exactly it).
  final String name;

  /// Name and brand, taken away to find the right end.
  final List<String> names;

  /// The kcal as the bar writes them, "116" or "1.160", before " kcal".
  final String kcal;

  /// F as the row writes it; `null` says the row has none.
  final String? fat;

  /// KH as the row writes it; `null` says the row has none.
  final String? carbs;

  /// E as the row writes it; `null` says the row has none.
  final String? protein;

  /// The stock text at the right end of the first line ("3 Stück da"), empty
  /// for none (K50, K85); `null` is not checked.
  final String? stock;

  /// The right end of the second line, bold: what the plus takes or the typed
  /// amount ("200 g", "je 100 ml"), empty for none (K50); `null` is not
  /// checked.
  final String? end;

  /// Whether [name] is the exact title of the row.
  final bool exact;

  /// Whether the row has the pencil of K19 and no plus.
  final bool pencil;

  /// The row's finder.
  Finder get finder => exact ? rowOf(name) : rowWith(name);
}

String? _first(String text, RegExp pattern) =>
    pattern.firstMatch(text)?.group(1);

/// Expects that every row exists once, then that each shows its values.
void expectRows(WidgetTester tester, List<RowShows> rows) {
  for (final row in rows) {
    expect(row.finder, findsOneWidget, reason: 'the row "${row.name}"');
  }
  for (final row in rows) {
    final text = rowText(tester, row.finder);
    expect(
      kcalOf(tester, row.finder),
      '${row.kcal} kcal',
      reason: '${row.name}: the kcal in the bar below the picture',
    );
    for (final (letters, value) in [
      ('F', row.fat),
      ('KH', row.carbs),
      ('E', row.protein),
    ]) {
      expect(
        _first(text, RegExp('(?<![A-Za-z])$letters ([\\d,]+)')),
        value,
        reason: '${row.name}: $letters in "$text"',
      );
    }
    final stock = row.stock;
    if (stock != null) {
      expect(
        stockOf(tester, row.finder, row.names),
        stock,
        reason: '${row.name}: the right end of the first line of "$text"',
      );
    }
    final end = row.end;
    if (end != null) {
      expect(
        endOf(tester, row.finder, row.names),
        end,
        reason: '${row.name}: the right end of the second line of "$text"',
      );
    }
    if (row.pencil) {
      expect(
        find.descendant(
          of: row.finder,
          matching: find.text('Nährwerte fehlen'),
        ),
        findsOneWidget,
        reason: '${row.name}: "Nährwerte fehlen" in the second line',
      );
    }
    expect(
      pencilIn(row.finder),
      row.pencil ? findsOneWidget : findsNothing,
      reason: '${row.name}: the pencil',
    );
  }
}

/// The text of the bar that names the food and [amount], "Apfel, 200 g".
/// The line above a group ("für 200 g") is not that.
Finder inBar(String amount) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (widget.data ?? '').endsWith(', ${keepTogether(amount)}'),
  description: 'a text that ends with ", $amount"',
);
