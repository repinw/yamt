import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_take_ask.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';

void main() {
  /// What `cookTakeAsksWeight` says for the line [text] on [item], read the
  /// way the take flow reads it (`line.parsed ?? line.need`).
  bool asks(
    String text,
    InventoryItem item, {
    int? weighed,
    int? there,
    CookRoughWeight? roughWeight,
  }) {
    final view = buildKochmodusView(
      run: buildCookRun(
        lines: [
          textLine('a', text, weighed: weighed, roughWeight: roughWeight),
        ],
      ),
      saved: true,
      ended: false,
      busy: false,
      reopened: false,
      finished: null,
      tab: null,
      items: [item],
      otherReservations: const {},
      utensils: const [],
      parser: const TemplateIngredientParser(),
    );
    final line = view.lines.single;
    return cookTakeAsksWeight(
      line: line.line,
      need: line.parsed ?? line.need,
      item: item,
      there: there ?? view.stockLeftOf(line, item),
    );
  }

  group('cookTakeAsksWeight', () {
    test('a line without an amount on a food in grams asks', () {
      expect(asks('Salz', stockItem('f', 1000)), isTrue);
    });

    test('a line in pieces on a food in grams asks', () {
      expect(asks('1 Zwiebel', stockItem('f', 500)), isTrue);
    });

    test('a spoon on a food in ml asks', () {
      expect(
        asks(
          '2 EL Mayonnaise',
          stockItem('f', 250, unit: InventoryAmountUnit.milliliter),
        ),
        isTrue,
      );
    });

    test('a line in grams does not ask', () {
      expect(asks('400 g Nudeln', stockItem('f', 500)), isFalse);
      expect(asks('200 g Nudeln', stockItem('f', 1000)), isFalse);
    });

    test('a line in ml does not ask', () {
      expect(
        asks(
          '200 ml Milch',
          stockItem('f', 1000, unit: InventoryAmountUnit.milliliter),
        ),
        isFalse,
      );
    });

    test('a line that is weighed already does not ask', () {
      expect(asks('1 Zwiebel', stockItem('f', 500), weighed: 90), isFalse);
    });

    test('a food with nothing there for the line does not ask', () {
      expect(asks('1 Zwiebel', stockItem('f', 500), there: 0), isFalse);
    });

    test('a food not kept by weight does not ask', () {
      expect(asks('1 Zwiebel', packItem('f', 3)), isFalse);
      expect(
        asks(
          '1 Zwiebel',
          stockItem('f', 3000, unit: InventoryAmountUnit.piece, scale: 1000),
        ),
        isFalse,
      );
    });

    test('a rough weight stays a guess and does not ask', () {
      expect(
        asks(
          'etwas Zucker',
          stockItem('f', 1000),
          roughWeight: const CookRoughWeight(
            amount: 3,
            unit: TemplateIngredientUnit.gram,
          ),
        ),
        isFalse,
      );
    });

    test('a null need on a food in grams asks, in grams it does not', () {
      final line = buildCookRun(lines: [textLine('a', 'Salz')]).lines.single;
      final food = stockItem('f', 1000);

      expect(
        cookTakeAsksWeight(line: line, need: null, item: food, there: 1000),
        isTrue,
      );
      expect(
        cookTakeAsksWeight(
          line: line,
          need: const TemplateIngredientRequirement(
            amount: 100,
            unit: TemplateIngredientUnit.piece,
            name: 'Salz',
          ),
          item: food,
          there: 1000,
        ),
        isTrue,
      );
      expect(
        cookTakeAsksWeight(
          line: line,
          need: const TemplateIngredientRequirement(
            amount: 100,
            unit: TemplateIngredientUnit.gram,
            name: 'Salz',
          ),
          item: food,
          there: 1000,
        ),
        isFalse,
      );
    });
  });
}
