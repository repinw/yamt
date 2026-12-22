import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/inventory/domain/inventory_item_product_snapshot.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

ShoppingListItem _entry({ItemIcon? icon}) => ShoppingListItem(
  id: 'milch',
  name: 'Milch',
  normalizedName: 'milch',
  normalizedBrand: '',
  quantity: 1,
  estimatedUnitPrice: 0,
  icon: icon,
);

CalorieEntry _diary({ItemIcon? icon}) => CalorieEntry.create(
  id: 'e1',
  userId: 'u1',
  name: 'Skyr',
  mealType: MealType.breakfast,
  consumedAmount: 100,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: 60,
  per100Protein: 10,
  per100Carbs: 4,
  per100Fat: 0.2,
  loggedAt: DateTime(2026, 12, 1, 9),
  createdAt: DateTime(2026, 12, 1, 9),
  updatedAt: DateTime(2026, 12, 1, 9),
).copyWith(icon: icon);

CalorieEntryBundleComponent _component({ItemIcon? icon}) =>
    CalorieEntryBundleComponent(
      name: 'Reis',
      amountLabel: '100 g',
      totalKcal: 130,
      totalProtein: 2,
      totalCarbs: 28,
      totalFat: 0.3,
      icon: icon,
    );

void main() {
  group('ItemIcon', () {
    test('parses name and generation, and round-trips', () {
      final icon = ItemIcon.fromJson(const {'name': 'milch', 'generation': 2});

      expect(icon, const ItemIcon(name: 'milch', generation: 2));
      expect(ItemIcon.fromJson(icon.toJson()), icon);
      expect(
        icon.hashCode,
        const ItemIcon(name: 'milch', generation: 2).hashCode,
      );
    });

    test('"nothing fits" is a null name and keeps its generation', () {
      final icon = ItemIcon.fromJson(const {'name': null, 'generation': 1});

      expect(icon.name, isNull);
      expect(icon.toJson(), {'name': null, 'generation': 1});
    });

    test('a given icon has generation 0 and is never asked again', () {
      const given = ItemIcon.given('milch');

      expect(given.generation, 0);
      expect(given.asksAgain(1), isFalse);
      expect(given.asksAgain(5), isFalse);
    });

    test('"nothing fits" of a newer generation than the server\'s is not '
        'asked again; an older one is', () {
      const newer = ItemIcon(name: null, generation: 5);
      const older = ItemIcon(name: null, generation: 3);

      expect(newer.asksAgain(4), isFalse);
      expect(older.asksAgain(4), isTrue);
    });

    test('only "nothing fits" of another generation asks again', () {
      const none = ItemIcon(name: null, generation: 1);

      expect(none.asksAgain(1), isFalse);
      expect(none.asksAgain(2), isTrue);
      expect(const ItemIcon(name: 'ei', generation: 1).asksAgain(2), isFalse);
    });

    for (final (label, json) in <(String, Map<String, dynamic>)>[
      ('no generation', {'name': 'milch'}),
      ('no name key', {'generation': 1}),
      ('generation as text', {'name': 'milch', 'generation': '1'}),
      ('name as a number', {'name': 3, 'generation': 1}),
      ('empty map', {}),
    ]) {
      test('malformed value throws: $label', () {
        expect(() => ItemIcon.fromJson(json), throwsFormatException);
      });
    }

    test('fromNullableJson: null stays null, a map parses, text throws', () {
      expect(ItemIcon.fromNullableJson(null), isNull);
      expect(
        ItemIcon.fromNullableJson({'name': 'ei', 'generation': 1}),
        const ItemIcon(name: 'ei', generation: 1),
      );
      expect(() => ItemIcon.fromNullableJson('ei'), throwsFormatException);
    });
  });

  group('the icon field round-trips in each stored item', () {
    const icon = ItemIcon(name: 'milch', generation: 1);

    test('ShoppingListItem: kept, and the key is left out when null', () {
      final json = _entry(icon: icon).toJson();
      expect(json['icon'], {'name': 'milch', 'generation': 1});
      expect(ShoppingListItem.fromJson(json).icon, icon);

      final none = _entry().toJson();
      expect(none.containsKey('icon'), isFalse);
      expect(ShoppingListItem.fromJson(none).icon, isNull);
    });

    test('ShoppingListItem: "nothing fits" survives', () {
      final json = _entry(icon: const ItemIcon(name: null, generation: 1))
          .toJson();
      expect(ShoppingListItem.fromJson(json).icon?.name, isNull);
      expect(ShoppingListItem.fromJson(json).icon?.generation, 1);
    });

    test('InventoryItemProductSnapshot: kept, key left out when null', () {
      const snapshot = InventoryItemProductSnapshot(name: 'Milch', icon: icon);
      expect(snapshot.toJson()['icon'], {'name': 'milch', 'generation': 1});
      expect(
        InventoryItemProductSnapshot.fromJson(snapshot.toJson()).icon,
        icon,
      );

      const none = InventoryItemProductSnapshot(name: 'Milch');
      expect(none.toJson().containsKey('icon'), isFalse);
      expect(InventoryItemProductSnapshot.fromJson(none.toJson()).icon, isNull);
    });

    test('InventoryItemProductSnapshot: copyWith sets and clears the icon', () {
      const snapshot = InventoryItemProductSnapshot(name: 'Milch', icon: icon);
      expect(snapshot.copyWith(icon: null).icon, isNull);
      expect(snapshot.copyWith(name: 'Hafermilch').icon, icon);
    });

    test('CalorieEntry: kept, key left out when null', () {
      final json = _diary(icon: icon).toJson();
      expect(json['icon'], {'name': 'milch', 'generation': 1});
      expect(CalorieEntry.fromJson(json).icon, icon);

      final none = _diary().toJson();
      expect(none.containsKey('icon'), isFalse);
      expect(CalorieEntry.fromJson(none).icon, isNull);
    });

    test('CalorieEntryBundleComponent: kept, key left out when null', () {
      final json = _component(icon: icon).toJson();
      expect(json['icon'], {'name': 'milch', 'generation': 1});
      expect(CalorieEntryBundleComponent.fromJson(json).icon, icon);

      final none = _component().toJson();
      expect(none.containsKey('icon'), isFalse);
      expect(CalorieEntryBundleComponent.fromJson(none).icon, isNull);
    });

    test('a malformed stored icon throws on reading', () {
      final bad = _entry(icon: icon).toJson()..['icon'] = {'name': 'milch'};
      expect(() => ShoppingListItem.fromJson(bad), throwsA(anything));
    });
  });
}
