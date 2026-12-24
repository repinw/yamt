import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_repository_contract.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kochmodus/application/cook_pot_use.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../recipes/cook_run_fixtures.dart';

final _made = DateTime.utc(2026, 1, 1);
final _now = DateTime.utc(2026, 12, 24, 18);

KitchenUtensil _utensil(String id) => KitchenUtensil(
  id: id,
  name: id,
  weightGrams: 500,
  createdAt: _made,
  updatedAt: _made,
);

CookRun _run(List<CookPot> pots) =>
    buildCookRun(pots: CookPotsChosen(pots: pots, inCans: false));

class _FailingRepository extends FakeKitchenUtensilRepository {
  _FailingRepository({this.readFails = false, this.saveFails = false})
    : super([_utensil('pot-a')]);

  final bool readFails;
  final bool saveFails;

  @override
  Future<List<KitchenUtensil>> readAll() async =>
      readFails ? throw StateError('offline') : super.readAll();

  @override
  Future<bool> save(KitchenUtensil utensil) async =>
      saveFails ? false : super.save(utensil);
}

void main() {
  test('marks each chosen pot as cooked in and keeps updatedAt', () async {
    final repository = FakeKitchenUtensilRepository([
      _utensil('pot-a'),
      _utensil('pot-b'),
      _utensil('pot-c'),
    ]);

    await rememberCookedPots(repository, _run([cookPotA, cookPotB]), _now);

    final byId = {for (final u in repository.utensils) u.id: u};
    expect(byId['pot-a']!.lastCookedAt, _now);
    expect(byId['pot-b']!.lastCookedAt, _now);
    expect(byId['pot-c']!.lastCookedAt, isNull);
    expect(byId['pot-a']!.updatedAt, _made);
    expect(byId['pot-b']!.updatedAt, _made);
  });

  test(
    'a utensil deleted since the cooking started does not come back',
    () async {
      final repository = FakeKitchenUtensilRepository([_utensil('pot-b')]);

      await rememberCookedPots(repository, _run([cookPotA, cookPotB]), _now);

      expect([for (final u in repository.utensils) u.id], ['pot-b']);
    },
  );

  test('a run without chosen pots touches nothing', () async {
    final repository = FakeKitchenUtensilRepository([_utensil('pot-a')]);

    await rememberCookedPots(repository, buildCookRun(), _now);

    expect(repository.utensils.single.lastCookedAt, isNull);
  });

  test('a failing read does not throw', () async {
    await expectLater(
      rememberCookedPots(
        _FailingRepository(readFails: true),
        _run([cookPotA]),
        _now,
      ),
      completes,
    );
  });

  test('a save that is refused does not throw', () async {
    final KitchenUtensilRepository repository = _FailingRepository(
      saveFails: true,
    );

    await expectLater(
      rememberCookedPots(repository, _run([cookPotA]), _now),
      completes,
    );
    expect((await repository.readAll()).single.lastCookedAt, isNull);
  });
}
