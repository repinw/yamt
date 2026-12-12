import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'firestore_kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';

void main() {
  test(
    'repository reads empty and refuses writes without a household',
    () async {
      final container = ProviderContainer(
        overrides: [householdDataScopeProvider.overrideWithValue(null)],
      );
      addTearDown(container.dispose);

      final repository = container.read(kitchenUtensilRepositoryProvider);

      expect(repository, isA<FirestoreKitchenUtensilRepository>());
      expect(await repository.readAll(), isEmpty);
      expect(await repository.watchAll().first, isEmpty);
      expect(
        await repository.save(
          KitchenUtensil(
            id: 'pot-1',
            name: 'Pot',
            weightGrams: 420,
            createdAt: DateTime.parse('2026-04-01T10:00:00Z'),
            updatedAt: DateTime.parse('2026-04-01T10:00:00Z'),
          ),
        ),
        isFalse,
      );
      expect(await repository.delete('pot-1'), isFalse);
    },
  );
}
