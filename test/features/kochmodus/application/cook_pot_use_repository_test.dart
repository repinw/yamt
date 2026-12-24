import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/kitchen_utensils/data/firestore_kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_store.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kochmodus/application/cook_pot_use.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';

final _made = DateTime.utc(2026);
final _now = DateTime.utc(2026, 12, 24, 18);

KitchenUtensil _utensil(String id) => KitchenUtensil(
  id: id,
  name: id,
  weightGrams: 500,
  createdAt: _made,
  updatedAt: _made,
);

// What another member did to the utensils since this phone listed them, against
// the real repository.
void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreKitchenUtensilRepository repository;
  final run = buildCookRun(
    pots: CookPotsChosen(pots: const [cookPotA, cookPotB], inCans: false),
  );

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreKitchenUtensilRepository(
      household: (
        householdId: 'h1',
        store: FirestoreKitchenUtensilStore(
          firestore: firestore,
          cipher: PayloadCipher(await PayloadCipher.newDataKey()),
        ),
      ),
      sessionShutdownSignal: SessionShutdownSignal(),
    );
    await repository.save(_utensil('pot-a'));
    await repository.save(_utensil('pot-b'));
  });

  Future<Map<String, KitchenUtensil>> stored() async => {
    for (final utensil in await repository.readAll()) utensil.id: utensil,
  };

  test('a utensil changed meanwhile keeps the change', () async {
    await repository.save(
      _utensil('pot-a').copyWith(name: 'Bräter', weightGrams: 900),
    );

    await rememberCookedPots(repository, run, _now);

    final pot = (await stored())['pot-a']!;
    expect(pot.name, 'Bräter');
    expect(pot.weightGrams, 900);
    expect(pot.updatedAt, _made);
    expect(pot.lastCookedAt, _now);
  });

  test('a utensil deleted meanwhile stays gone, the other is marked', () async {
    await repository.delete('pot-a');

    await rememberCookedPots(repository, run, _now);

    final left = await stored();
    expect(left.keys, ['pot-b']);
    expect(left['pot-b']!.lastCookedAt, _now);
  });
}
