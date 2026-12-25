// K71 (Look): every row whose text begins with its amount shows that amount in
// bold, also a swapped line with a weight.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../kochmodus_fixtures.dart';
import 'vorbereiten_harness.dart';

const _spoon = CookLineConversion(
  amountPerPiece: 15,
  unit: TemplateIngredientUnit.gram,
);

// "2 EL Butter" swapped to Margarine and taken with 30 g, beside a line that
// has no weight; [open] leaves one line open, so the page stays "Vorbereiten".
CookRun _run({required bool open}) => vorbereitenRun([
  textLine(
    'butter',
    '2 EL Butter',
    conversion: _spoon,
    settlement: assigned({'marge': 30}),
    weighed: 30,
  ),
  textLine('hack', '400 g Hack', settlement: assigned({'meat': 400})),
  if (open) textLine('mais', '1 Dose Mais'),
]).withSwap('butter', 'Margarine');

// The bold part of the title of the row of [lineId], white space joined.
List<String> _bold(Vorbereiten v, String lineId) {
  // The picture's letter stands before the title, which names the food.
  final title = v.tester
      .widgetList<RichText>(
        find.descendant(of: v.row(lineId), matching: find.byType(RichText)),
      )
      .map((rich) => rich.text)
      .firstWhere((text) => text.toPlainText().contains(' '));
  final bold = <String>[];
  title.visitChildren((span) {
    if (span case TextSpan(:final text?, :final style?)
        when (style.fontWeight?.value ?? 0) >= FontWeight.w700.value) {
      bold.add(text.replaceAll(RegExp(r'\s+'), ' '));
    }
    return true;
  });
  return bold;
}

void main() {
  for (final (page, open) in [('Vorbereiten', true), ('Alles bereit', false)]) {
    testWidgets('K71: "$page": "2 EL Margarine" has its amount in bold', (
      tester,
    ) async {
      final v = await Vorbereiten.open(
        tester,
        run: _run(open: open),
        stock: [food('marge', 'Margarine', 500), food('meat', 'Hack', 500)],
      );

      expect(v.flat(v.row('butter')), contains('2 EL Margarine'));
      expect(_bold(v, 'hack'), ['400 g']);
      expect(_bold(v, 'butter'), ['2 EL']);
    });
  }
}
