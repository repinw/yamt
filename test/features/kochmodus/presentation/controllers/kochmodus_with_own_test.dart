import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_run_edits.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';

void main() {
  final run = buildCookRun(
    lines: [textLine('a', '1 Zwiebel'), textLine('b', 'Milch')],
  );
  CookRunLine lineA(CookRun run) => run.lines.singleWhere((l) => l.id == 'a');

  group('kochmodusWithOwn', () {
    test('without an amount and a weight leaves the run as it is', () {
      final result = kochmodusWithOwn(run, 'a', null, null);

      expect(lineA(result).amount, isNull);
      expect(lineA(result).weighed, isNull);
    });

    test('with a weight weighs the line', () {
      final result = kochmodusWithOwn(run, 'a', null, 500);

      expect(lineA(result).weighed, 500);
      expect(lineA(result).amount, isNull);
    });

    test('with an amount sets it and leaves the weight', () {
      final result = kochmodusWithOwn(run, 'a', (
        amount: 450,
        unit: TemplateIngredientUnit.gram,
      ), null);

      expect(lineA(result).amount, 450);
      expect(lineA(result).weighed, isNull);
    });

    test('with both sets the amount and weighs the line', () {
      final result = kochmodusWithOwn(run, 'a', (
        amount: 2,
        unit: TemplateIngredientUnit.piece,
      ), 180);

      expect(lineA(result).amount, 2);
      expect(lineA(result).weighed, 180);
    });

    test('leaves the other lines alone', () {
      final result = kochmodusWithOwn(run, 'a', null, 500);

      expect(result.lines.singleWhere((l) => l.id == 'b').weighed, isNull);
    });
  });
}
