import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate_take.dart';
import 'package:yamt/features/kochmodus/application/cook_finish_check.dart';
import 'package:yamt/features/kochmodus/application/cook_refill.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/kochmodus/application/cook_takes.dart';
import 'package:yamt/features/kochmodus/application/cooking_edit.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/no_last_cook.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import 'cook_services_harness.dart';

// P28 (PR review 2026-12-27): one cooking, one jar of 10 g, two lines of 6 g
// that both picked it (A takes 6, B 4). "Nicht wiegen" on B takes 6 g for B,
// and B's take gives way to A's firm 6 g: A still has the whole jar, nothing
// blocks finishing, the jar ends at 0 and never below.

const _parser = TemplateIngredientParser();

const _meal = CookMealDraft(
  potId: 'pot-a',
  name: 'Eintopf',
  count: 2,
  inPieces: false,
  grossWeight: 1500,
);

InventoryItem _jar() => stockItem('jar', 10).copyWith(name: 'Paprikapulver');

CookRun _run() => buildCookRun(
  step: CookRunStep.portion,
  portions: 2,
  basePortions: 2,
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  meals: const [_meal],
  lines: [
    textLine('a', '6 g Paprikapulver', settlement: assigned({'jar': 6})),
    textLine('b', '6 g Paprikapulver', settlement: assigned({'jar': 4})),
  ],
);

CookRun _marked() =>
    cookWithoutWeighing(_run(), 'b', {'jar': _jar()}, const {});

int _take(CookRun run, String line) =>
    (run.lineOf(line)!.settlement as LineAssigned).takes.single.amount;

void main() {
  test('"Nicht wiegen" on B: B takes 6 g, "nicht gewogen"', () {
    final run = _marked();

    expect(run.isNotWeighed('b'), isTrue);
    expect(_take(run, 'b'), 6);
    expect(_take(run, 'a'), 6);
  });

  test("A still has the whole jar of 10 g; B sees A's firm 6 g as taken (4 "
      'g left)', () {
    final run = _marked();

    expect(
      cookAvailableFor(run, run.lineOf('a')!, _jar(), const {}),
      10,
      reason: 'a "nicht gewogen" line gives way',
    );
    expect(
      cookAvailableFor(run, run.lineOf('b')!, _jar(), const {}),
      4,
      reason: 'counter-case: the firm take of A is reserved for B',
    );
  });

  test('nothing blocks finishing', () {
    expect(cookFinishBlocks(_marked(), {'jar': _jar()}), isEmpty);
  });

  test('"Menge ändern" on A refills to 6 g, not the 4 that B leaves', () {
    final refilled = const CookingAmountChange('a', 6).apply(_marked(), (
      items: [_jar()],
      otherReservations: const <String, int>{},
      parser: _parser,
      refill: (run, lineId, itemIds) => refillKochmodusTakes(
        run,
        lineId,
        itemIds,
        items: [_jar()],
        otherReservations: const {},
        parser: _parser,
      ),
    ));

    expect(_take(refilled, 'a'), 6);
  });

  test('a refill of A at "Zuweisen" keeps 6 g', () {
    final opened = cookRunOpened(
      _marked(),
      (run, lineId, itemIds) => refillKochmodusTakes(
        run,
        lineId,
        itemIds,
        items: [_jar()],
        otherReservations: const {},
        parser: _parser,
      ),
    );

    expect(_take(opened, 'a'), 6);
  });

  test('finishing succeeds, the jar ends at 0 and never below', () async {
    final harness = await CookHarness.open();
    final service = CookRunFinishService(
      runs: harness.runs,
      inventory: harness.inventory,
      meals: harness.meals,
      templates: harness.templates,
      clock: () => DateTime.utc(2026, 12, 27, 12),
      lastCook: noLastCook(),
      utensils: FakeKitchenUtensilRepository(),
    );
    final run = _marked();
    await harness.stock([_jar()]);
    await harness.start(run);

    await service.finish(run.id);
    await harness.settle();

    expect((await harness.storedItem('jar'))?.currentAmount ?? 0, 0);
  });
}
