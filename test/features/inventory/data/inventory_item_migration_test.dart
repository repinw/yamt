import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/inventory_item_migration.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stored_json.dart';

Map<String, dynamic> _stored({bool? neverStocked}) {
  final json = InventoryItem.create(
    id: 'a',
    name: 'Lasagne',
    entryDate: DateTime(2026, 11, 20),
    storeName: 'Manual',
    quantity: 1,
  ).toJson()..remove('never_stocked');
  if (neverStocked != null) json['never_stocked'] = neverStocked;
  return json;
}

// Source: K77 "What I ate before this change" and hygiene.md (a migration
// brings stored data into the strict shape).
void main() {
  test('a stored item without the field gets false', () {
    final stored = _stored();

    final migrated = migrateStoredInventoryItem(stored);

    expect(migrated['never_stocked'], isFalse);
    expect(isUnmigratedStoredInventoryItem(stored), isTrue);
    expect(migrated.keys.toSet(), {...stored.keys, 'never_stocked'});
    expect(stored.containsKey('never_stocked'), isFalse, reason: 'not mutated');
  });

  for (final value in [true, false]) {
    test('a stored item with $value keeps it', () {
      final stored = _stored(neverStocked: value);

      expect(migrateStoredInventoryItem(stored), stored);
      expect(isUnmigratedStoredInventoryItem(stored), isFalse);
    });
  }

  test('readStoredInventoryItem reads an old document', () {
    final item = readStoredInventoryItem('doc-1', _stored()..remove('id'));

    expect(item.id, 'doc-1');
    expect(item.neverStocked, isFalse);
  });
}
