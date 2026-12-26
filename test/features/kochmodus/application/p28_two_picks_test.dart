import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate_take.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/kochmodus/application/cooking_edit.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/no_last_cook.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import 'cook_services_harness.dart';

// P28 (user 2026-12-26, "abziehen"): "Nicht wiegen" on a line with two picks
// keeps both and fills them in their order: the first up to what it holds,
// the rest from the second. The need follows "Menge ändern" and the portions.

const _parser = TemplateIngredientParser();

// 3 g to the spoon: "2 TL" are 6 g.
const _spoon = CookLineConversion(
  amountPerPiece: 3,
  unit: TemplateIngredientUnit.gram,
);

const _meal = CookMealDraft(
  potId: 'pot-a',
  name: 'Eintopf',
  count: 2,
  inPieces: false,
  grossWeight: 1500,
);

InventoryItem _jarA() => stockItem('ja', 4).copyWith(name: 'Paprikapulver A');
InventoryItem _jarB() => stockItem('jb', 100).copyWith(name: 'Paprikapulver B');

CookRun _picked() => buildCookRun(
  step: CookRunStep.portion,
  portions: 2,
  basePortions: 2,
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  meals: const [_meal],
  lines: [
    textLine(
      'a',
      '2 TL Paprikapulver',
      settlement: assigned({'ja': 4, 'jb': 2}),
      conversion: _spoon,
    ),
  ],
);

CookingEditStock get _stock => (
  items: [_jarA(), _jarB()],
  otherReservations: const <String, int>{},
  parser: _parser,
  refill: (run, lineId, itemIds) => refillKochmodusTakes(
    run,
    lineId,
    itemIds,
    items: [_jarA(), _jarB()],
    otherReservations: const {},
    parser: _parser,
  ),
);

CookRun _kept() => cookWithoutWeighing(_picked(), 'a', {
  'ja': _jarA(),
  'jb': _jarB(),
}, const {});

Map<String, int> _takes(CookRun run) => {
  for (final take in (run.lineOf('a')!.settlement as LineAssigned).takes)
    take.itemId: take.amount,
};

void main() {
  test('"Nicht wiegen" keeps both jars: A 4 g, B 2 g', () {
    final run = _kept();

    expect(run.isNotWeighed('a'), isTrue);
    expect(_takes(run), {'ja': 4, 'jb': 2});
  });

  test('"Menge ändern" to 4 TL: A stays 4, B takes 8; back to 2 TL: B 2', () {
    final doubled = const CookingAmountChange('a', 4).apply(_kept(), _stock);
    final back = const CookingAmountChange('a', 2).apply(doubled, _stock);

    expect(_takes(doubled), {'ja': 4, 'jb': 8});
    expect(doubled.isNotWeighed('a'), isTrue);
    expect(_takes(back), {'ja': 4, 'jb': 2});
  });

  test('the portions doubled: A 4, B 8; back: A 4, B 2', () {
    final doubled = const CookingPortionsChange(4).apply(_kept(), _stock);
    final back = const CookingPortionsChange(2).apply(doubled, _stock);

    expect(_takes(doubled), {'ja': 4, 'jb': 8});
    expect(_takes(back), {'ja': 4, 'jb': 2});
  });

  group('finishing', () {
    late CookHarness harness;
    late CookRunFinishService service;

    setUp(() async {
      harness = await CookHarness.open();
      service = CookRunFinishService(
        runs: harness.runs,
        inventory: harness.inventory,
        meals: harness.meals,
        templates: harness.templates,
        clock: () => DateTime.utc(2026, 12, 26, 12),
        lastCook: noLastCook(),
        utensils: FakeKitchenUtensilRepository(),
      );
    });

    test(
      '12 g over the two jars: A is 0, B 92, the meal counts 12 g',
      () async {
        final doubled = const CookingAmountChange(
          'a',
          4,
        ).apply(_kept(), _stock);
        await harness.stock([_jarA(), _jarB()]);
        await harness.start(doubled);

        await service.finish(doubled.id);
        await harness.settle();

        expect((await harness.storedItem('ja'))?.currentAmount ?? 0, 0);
        expect((await harness.storedItem('jb'))!.currentAmount, 92);
        final meal = await harness.storedMeal('${doubled.cookingId}-pot-a');
        expect(meal!.totalKcal, closeTo(12, 0.5));
      },
    );
  });
}
