import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';

// "Wiegen" opens for a line unless its food is gone from the Vorrat, or
// weighing cannot help it and there is no weight to take back.
void main() {
  KochmodusLineView view(CookRunLine line, List<InventoryItem> items) =>
      buildKochmodusView(
        run: buildCookRun(lines: [line]),
        saved: true,
        ended: false,
        busy: false,
        reopened: false,
        finished: null,
        tab: null,
        items: items,
        otherReservations: const {},
        utensils: const [],
        parser: const TemplateIngredientParser(),
      ).lines.single;

  test('a line with its food opens the sheet', () {
    final line = textLine('a', '200 g Mehl', settlement: assigned({'f': 200}));

    expect(view(line, [stockItem('f', 1000)]).opensWeighSheet, isTrue);
  });

  test('a line whose food is gone from the Vorrat does not', () {
    final line = textLine('a', '200 g Mehl', settlement: assigned({'f': 200}));

    final shown = view(line, const []);

    expect(shown.entryMissing, isTrue);
    expect(shown.opensWeighSheet, isFalse);
  });

  test(
    'a weighed line that takes nothing opens it, to take the weight back',
    () {
      final line = textLine(
        'a',
        'Salz',
        weighed: 5,
        settlement: assigned({'f': 0}),
      );

      final shown = view(line, [packItem('f', 2)]);

      expect(shown.needsOtherFood, isTrue);
      expect(shown.opensWeighSheet, isTrue);
    },
  );

  test('a line that takes nothing, cannot follow a weight and was not '
      'weighed does not', () {
    final line = textLine('a', '200 g Mehl', settlement: assigned({'f': 0}));

    final shown = view(line, [packItem('f', 2)]);

    expect(shown.needsOtherFood, isTrue);
    expect(shown.opensWeighSheet, isFalse);
  });
}
