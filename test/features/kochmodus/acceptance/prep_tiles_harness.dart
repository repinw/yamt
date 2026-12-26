// The cooking of the criteria example "Hackpfanne mit Hörnchennudeln und
// Gemüse" (K78 to K83): twelve lines, all used by step 1, opened on
// "Bereitlegen" (`mise: true`) or at step 1.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeData;
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_lines_harness.dart';

/// The lines of the example, `line-0` to `line-11`.
const prepLines = [
  '500 g Rinderhackfleisch', // 0: set to 400 g, "statt 500 g"
  '250 g Hörnchennudeln', // 1: plain
  '1000 ml Gemüsebrühe', // 2
  '1 Stange/n Lauch (in feine Streifen geschnitten)', // 3: with a bracket
  '300 g Paprikaschote(n), rote (klein gewürfelt)', // 4: with a bracket
  '30 g Tomatenmark', // 5
  '2 EL Pflanzenöl', // 6: estimated, "≈ 20 ml"
  '1 Prise(n) Zucker', // 7: "Nicht wiegen"
  'Salz und Pfeffer, schwarzer', // 8: "Nicht wiegen", no estimate
  '1 TL Kümmel', // 9: left out
  'Petersilie (frische, gehackt)', // 10: no estimate, "Gewicht fehlt"
  'Crème fraîche', // 11: its Vorrat item is gone
];

/// The food of each line, as the step names it.
const prepFoods = [
  'Rinderhackfleisch',
  'Hörnchennudeln',
  'Gemüsebrühe',
  'Lauch',
  'Paprikaschote',
  'Tomatenmark',
  'Pflanzenöl',
  'Zucker',
  'Salz',
  'Kümmel',
  'Petersilie',
  'Crème fraîche',
];

/// The six lines of the look criterion K83, as they stand in the example.
const lookLines = [
  '500 g Rinderhackfleisch',
  '250 g Hörnchennudeln',
  '1 Stange/n Lauch (in feine Streifen geschnitten)',
  '300 g Paprikaschote(n), rote (klein gewürfelt)',
  'Salz und Pfeffer, schwarzer',
  'Crème fraîche',
];

/// What a line of the example is taken as: `line-i` is `ids[i]`.
const _ids = [
  'beef',
  'noodles',
  'stock',
  'leek',
  'pepper',
  'paste',
  'oil',
  'sugar',
  'salt',
  'caraway',
  'parsley',
  'gone',
];

List<LineSettlement> _settlements() => [
  for (final id in _ids)
    if (id == 'caraway')
      const LineIgnored()
    else if (id == 'oil')
      assigned({id: 20}) // 2 EL Öl: the bottle counts in ml, "≈ 20 ml"
    else if (id == 'parsley')
      assigned({id: 1}) // a bunch kept as a pack: no weight known
    else
      assigned({id: 10}),
];

List<InventoryItem> _stock(List<String> foods) => [
  for (var i = 0; i < foods.length; i++)
    if (_ids[i] == 'oil')
      stockItem(
        _ids[i],
        5000,
        unit: InventoryAmountUnit.milliliter,
      ).copyWith(name: foods[i])
    else if (_ids[i] == 'parsley')
      packItem(_ids[i], 3).copyWith(name: foods[i])
    else if (_ids[i] != 'gone')
      stockItem(_ids[i], 5000).copyWith(name: foods[i]),
];

/// The cooking of the example at "Bereitlegen" ([mise]) or at step 1, [width]
/// wide at [textScale]. Gives the id of the cooking.
Future<String> openPrep(
  WidgetTester tester,
  KochmodusCookingHarness harness, {
  bool mise = true,
  double width = 411,
  double textScale = 1.0,
  List<String> lines = prepLines,
  List<String> foods = prepFoods,
  ThemeData? theme,
}) {
  final count = lines.length;
  return openLines(
    tester,
    harness,
    lines: lines,
    foods: foods,
    settlements: count == prepLines.length
        ? _settlements()
        : [
            for (var i = 0; i < count; i++) assigned({'x$i': 10}),
          ],
    stock: count == prepLines.length
        ? _stock(foods)
        : [
            for (var i = 0; i < count; i++)
              stockItem('x$i', 5000).copyWith(name: foods[i]),
          ],
    mise: mise,
    notWeighed: count == prepLines.length
        ? const {'line-7', 'line-8'}
        : const {},
    edits: count == prepLines.length
        ? {
            0: (line) => line.copyWith(
              amount: () => 400,
              amountPortions: () => 4,
              weighed: () => 400,
            ),
            1: (line) => line.copyWith(weighed: () => 250),
          }
        : const {},
    width: width,
    textScale: textScale,
    theme: theme ?? AppTheme.light(),
  );
}

/// How many lines [paragraph] is set in.
int linesOf(RenderParagraph paragraph) {
  final length = paragraph.text.toPlainText().length;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: length),
  );
  return {for (final box in boxes) box.top.toStringAsFixed(1)}.length;
}
