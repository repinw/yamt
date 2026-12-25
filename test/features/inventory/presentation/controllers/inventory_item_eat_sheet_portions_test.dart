import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_serving_suggestion_service.dart';
import 'package:yamt/features/inventory/domain/eat_portion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_item_eat_sheet_controller.dart';

import '../../acceptance/eat_dock_harness.dart' show eier, stockFood;
import '../../acceptance/eat_memory.dart';

// addPortion and deletePortion of the eat page controller (K108, K147).

final _now = DateTime(2026, 12, 12, 12);

const EatPortionNames _names = (
  portion: 'Portion',
  piece: 'Stück',
  package: 'Packung',
  halfPackage: '½ Packung',
  quarterPackage: '¼ Packung',
  decimalSeparator: ',',
);

Future<
  ({
    ProviderContainer container,
    InventoryItemEatSheetControllerProvider provider,
  })
>
_open(InventoryItem item, EatMemory memory) async {
  final container = ProviderContainer(
    overrides: [clockProvider.overrideWithValue(() => _now), ...memory.provide],
  );
  addTearDown(container.dispose);
  // The opener of the page has read what is known of the food (K122).
  await container.read(itemServingSuggestionsProvider(item).future);
  final provider = inventoryItemEatSheetControllerProvider(
    item: item,
    names: _names,
  );
  container.listen(provider, (_, _) {});
  return (container: container, provider: provider);
}

void main() {
  group('addPortion', () {
    test('saves the portion with the food and counts it once', () async {
      final memory = EatMemory();
      final (:container, :provider) = await _open(
        stockFood('Skyr', id: 'skyr', weight: '500 g'),
        memory,
      );
      final saved = await container
          .read(provider.notifier)
          .addPortion('Schüssel', 250);

      expect(saved, isTrue);
      final state = container.read(provider);
      expect(state.portion?.name, 'Schüssel');
      expect(state.portion?.amount, 250);
      expect(state.numberText, '1');
      expect(memory.ownOf('Skyr').map((p) => (p.label, p.amount)), [
        ('Schüssel', 250.0),
      ]);
    });

    test('the same name again replaces the older portion', () async {
      final memory = EatMemory();
      final (:container, :provider) = await _open(
        stockFood('Skyr', id: 'skyr', weight: '500 g'),
        memory,
      );
      final controller = container.read(provider.notifier);
      await controller.addPortion('Schüssel', 250);
      await controller.addPortion('schüssel', 300);

      final own = container.read(provider).learned.ownPortions;
      expect(own.map((p) => p.amount), [300]);
    });
  });

  group('deletePortion', () {
    test('forgets the portion; the amount the number counted stays, now '
        'in the unit', () async {
      final memory = EatMemory()
        ..seedOwn('Skyr', label: 'Schüssel', weight: 250);
      final (:container, :provider) = await _open(
        stockFood('Skyr', id: 'skyr', weight: '500 g'),
        memory,
      );
      final controller = container.read(provider.notifier)
        ..pickPortion(
          container
              .read(provider)
              .portions
              .firstWhere((portion) => portion.name == 'Schüssel'),
        )
        ..setNumberText('2');
      expect(container.read(provider).total, 500);

      final deleted = await controller.deletePortion('Schüssel');

      expect(deleted, isTrue);
      final state = container.read(provider);
      expect(state.portion, isNull);
      expect(state.unit, ConsumedUnit.grams);
      expect(state.numberText, '500');
      expect(
        state.portions.map((portion) => portion.name),
        isNot(contains('Schüssel')),
      );
      expect(memory.deletedPortions, hasLength(1));
    });

    test('"Eier", no weight but my "Stück (60 g)": deleting it leaves '
        '"Stück" (no weight) with 2, not 120', () async {
      final memory = EatMemory()..seedOwn('Eier', label: 'Stück', weight: 60);
      final (:container, :provider) = await _open(eier(), memory);
      final controller = container.read(provider.notifier)
        ..pickPortion(
          container
              .read(provider)
              .portions
              .firstWhere((portion) => portion.name == 'Stück'),
        )
        ..setNumberText('2');
      expect(container.read(provider).stockAmount, 2000);

      await controller.deletePortion('Stück');

      final state = container.read(provider);
      expect(state.portions, isEmpty, reason: 'no weight is left');
      expect(state.unit, isNull, reason: 'pieces of an unknown weight');
      expect(state.portion, isNull);
      expect(state.numberText, '2');
      expect(state.stockAmount, 2000);
      expect(state.canSubmit, isTrue);
    });

    test('a failed delete returns false and changes nothing', () async {
      final memory = EatMemory()
        ..seedOwn('Skyr', label: 'Schüssel', weight: 250)
        ..deleteFails = true;
      final (:container, :provider) = await _open(
        stockFood('Skyr', id: 'skyr', weight: '500 g'),
        memory,
      );
      final before = container.read(provider);

      final deleted = await container
          .read(provider.notifier)
          .deletePortion('Schüssel');

      expect(deleted, isFalse);
      expect(container.read(provider).learned.ownPortions, hasLength(1));
      expect(container.read(provider).numberText, before.numberText);
    });
  });
}
