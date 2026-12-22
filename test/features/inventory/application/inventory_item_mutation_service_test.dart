import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/inventory_item_mutation_service.dart';
import 'package:yamt/features/inventory/application/inventory_item_writer.dart';
import 'package:yamt/features/inventory/data/inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/inventory_item_whole_list_writes.dart';

final _now = DateTime.utc(2026, 10, 8, 12);

InventoryItem _milk({int quantity = 3}) => InventoryItem.create(
  id: 'milk',
  name: 'Milk',
  entryDate: _now,
  storeName: 'Store',
  quantity: quantity,
  initialQuantity: 3,
  unitPrice: 1,
);

class _Repository extends Fake with InventoryItemWholeListWrites {
  new(this.items);

  List<InventoryItem> items;
  bool saves = true;

  @override
  Future<List<InventoryItem>> readAll() async => items;

  @override
  Future<bool> replaceItems(List<InventoryItem> next) async {
    if (!saves) return false;
    items = next;
    return true;
  }

  @override
  Future<bool> appendAll(List<InventoryItem> added) =>
      replaceItems([...items, ...added]);
}

class _Activity extends Fake implements InventoryActivityEventRepository {
  final events = <InventoryActivityEvent>[];

  @override
  Future<bool> appendAll(List<InventoryActivityEvent> added) async {
    events.addAll(added);
    return true;
  }
}

void main() {
  late _Repository repository;
  late _Activity activity;

  InventoryItemWriter writer() {
    var id = 0;
    return InventoryItemWriter(
      inventory: repository,
      activity: activity,
      actor: const InventoryActivityActor(userId: 'u', displayName: null),
      newId: () => 'id-${id++}',
    );
  }

  InventoryItemMutationService service() =>
      InventoryItemMutationService(writer: writer(), clock: () => _now);

  setUp(() {
    repository = _Repository([_milk()]);
    activity = _Activity();
  });

  test('throwAway caps at the stock and records itemDiscarded without a '
      'reason', () async {
    final change = await service().throwAway(repository.items, 'milk', 5);

    expect(change.result?.removedAmount, 3);
    expect(repository.items.single.quantity, 0);
    final event = activity.events.single;
    expect(event.type, InventoryActivityEventType.itemDiscarded);
  });

  test('throwAway takes only the asked amount from a larger stock', () async {
    final change = await service().throwAway(repository.items, 'milk', 2);

    expect(change.result?.removedAmount, 2);
    expect(repository.items.single.quantity, 1);
  });

  test('a refused save changes nothing and records nothing', () async {
    repository.saves = false;
    final change = await service().throwAway(repository.items, 'milk', 2);

    expect(change.result, isNull);
    expect(change.written, isNull);
    expect(repository.items.single.quantity, 3);
    expect(activity.events, isEmpty);
  });

  test('a deleted item comes back at its place', () async {
    repository.items = [_milk(), _milk().copyWith(id: 'oat')];
    final mutations = service();

    final deleted = await mutations.delete(repository.items, 'milk');
    expect(repository.items.map((item) => item.id), ['oat']);

    final restored = await mutations.restoreDeleted(
      deleted.written!,
      deleted.result!,
    );
    expect(restored.result, isTrue);
    expect(restored.written?.map((item) => item.id), ['milk', 'oat']);
  });
}
