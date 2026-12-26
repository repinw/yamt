import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/application/cooking_edit.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';

// F16: each change of "Für dieses Kochen ändern" on the run as it is then.
final CookingEditStock _stock = (
  items: const [],
  otherReservations: const <String, int>{},
  parser: const TemplateIngredientParser(),
  refill: (run, lineId, itemIds) => run,
);

CookRunLine _added(String id, String text) =>
    textLine(id, text, origin: CookLineOrigin.added);

CookRun _run({List<CookRunLine>? lines, int portions = 4}) => buildCookRun(
  portions: portions,
  lines: lines ?? [textLine('line-0', '500 g Rinderhack')],
);

void main() {
  group('CookingAmountChange', () {
    test('the line takes the amount for the portions of the run', () {
      final run = const CookingAmountChange(
        'line-0',
        400,
      ).apply(_run(), _stock);

      expect(run.lineOf('line-0')!.amount, 400);
      expect(run.lineOf('line-0')!.amountPortions, 4);
    });

    test('null goes back to the recipe amount', () {
      final changed = const CookingAmountChange(
        'line-0',
        400,
      ).apply(_run(), _stock);

      final back = const CookingAmountChange(
        'line-0',
        null,
      ).apply(changed, _stock);

      expect(back.lineOf('line-0')!.amount, isNull);
    });

    test('a line another device removed is left quiet', () {
      final run = _run();

      expect(const CookingAmountChange('gone', 400).apply(run, _stock), run);
    });
  });

  group('CookingRemoveChange', () {
    test('a recipe line is weggelassen, stays in the run, and is not '
        '"nicht gewogen"', () {
      final run = const CookingRemoveChange('line-0').apply(_run(), _stock);

      expect(run.lineOf('line-0')!.settlement, isA<LineIgnored>());
      expect(run.isNotWeighed('line-0'), isFalse);
    });

    test('an added line is taken out of the run', () {
      final base = _run(
        lines: [textLine('line-0', '500 g Hack'), _added('a1', '50 g Sahne')],
      );

      final run = const CookingRemoveChange('a1').apply(base, _stock);

      expect(run.lineOf('a1'), isNull);
      expect(run.lineOf('line-0'), isNotNull);
    });

    test('the rest of the line on the shopping list goes with it', () {
      final rest = _added(
        cookRestLineId('line-0'),
        '100 g Rinderhack',
      ).copyWith(settlement: const LineShopping());
      final base = _run(lines: [textLine('line-0', '500 g Hack'), rest]);

      final run = const CookingRemoveChange('line-0').apply(base, _stock);

      expect(run.lineOf(cookRestLineId('line-0')), isNull);
    });

    test('a line that is gone changes nothing', () {
      final run = _run();

      expect(const CookingRemoveChange('gone').apply(run, _stock), run);
    });
  });

  group('CookingAddChange', () {
    test('the new open line is added, with no Vorrat food', () {
      final line = _added('a1', '50 g Sahne');

      final run = CookingAddChange(line).apply(_run(), _stock);

      expect(run.lineOf('a1')!.settlement, isA<LineOpen>());
      expect(run.lineOf('a1')!.addedItemIds, isEmpty);
    });

    test('the same line applied twice is added once', () {
      final change = CookingAddChange(_added('a1', '50 g Sahne'));

      final run = change.apply(change.apply(_run(), _stock), _stock);

      expect(run.lines.where((line) => line.id == 'a1'), hasLength(1));
    });
  });

  group('CookingPortionsChange', () {
    test('the portions of the run change', () {
      final run = const CookingPortionsChange(6).apply(_run(), _stock);

      expect(run.portions, 6);
    });

    test('the same portions change nothing', () {
      final run = _run();

      expect(const CookingPortionsChange(4).apply(run, _stock), run);
    });

    test('an added amount grows with the portions', () {
      final base = _run(
        lines: [textLine('line-0', '500 g Hack'), _added('a1', '50 g Sahne')],
      );

      final run = const CookingPortionsChange(6).apply(base, _stock);

      expect(run.lineOf('a1')!.amount, 75);
    });

    test('a recipe line and a weighed line keep their amount fields', () {
      final base = _run(
        lines: [
          textLine('line-0', '500 g Hack'),
          textLine('line-1', '200 g Möhren', weighed: 210),
        ],
      );

      final run = const CookingPortionsChange(6).apply(base, _stock);

      expect(run.lineOf('line-0')!.amount, isNull);
      expect(run.lineOf('line-1')!.weighed, 210);
    });

    test('a weggelassen line stays weggelassen', () {
      final base = _run(
        lines: [
          textLine('line-0', '1 TL Kümmel', settlement: const LineIgnored()),
        ],
      );

      final run = const CookingPortionsChange(6).apply(base, _stock);

      expect(run.lineOf('line-0')!.settlement, isA<LineIgnored>());
    });
  });
}
