import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

void main() {
  test('toJson/fromJson roundtrip preserves values', () {
    const item = ShoppingListItem(
      id: 'item-1',
      name: 'Milk',
      brand: 'Acme',
      normalizedName: 'milk',
      normalizedBrand: 'acme',
      quantity: 2,
      estimatedUnitPrice: 1.49,
      isDone: true,
    );

    final decoded = ShoppingListItem.fromJson(item.toJson());

    expect(decoded.id, item.id);
    expect(decoded.name, item.name);
    expect(decoded.brand, item.brand);
    expect(decoded.normalizedName, item.normalizedName);
    expect(decoded.normalizedBrand, item.normalizedBrand);
    expect(decoded.quantity, item.quantity);
    expect(decoded.estimatedUnitPrice, item.estimatedUnitPrice);
    expect(decoded.isDone, isTrue);
  });

  test('the planned meal is stored as a day and a meal, without words', () {
    final item = ShoppingListItem(
      id: 'item-1',
      name: 'Milk',
      normalizedName: 'milk',
      normalizedBrand: '',
      quantity: 1,
      estimatedUnitPrice: 0,
      plannedFor: (day: DateTime(2026, 11, 19), mealType: MealType.breakfast),
    );

    final json = item.toJson();
    final decoded = ShoppingListItem.fromJson(json);

    expect(json['planned_for'], {
      'day': '2026-11-19',
      'meal_type': 'breakfast',
    });
    expect(decoded.plannedFor, (
      day: DateTime(2026, 11, 19),
      mealType: MealType.breakfast,
    ));
  });

  test('GP17: a planned day without a meal is stored where old versions do '
      'not look', () {
    final item = ShoppingListItem(
      id: 'item-1',
      name: 'Milk',
      normalizedName: 'milk',
      normalizedBrand: '',
      quantity: 1,
      estimatedUnitPrice: 0,
      plannedFor: (day: DateTime(2026, 11, 19), mealType: null),
    );

    final json = item.toJson();

    // Up to 3.11.1 a planned_for without a known meal is an error.
    expect(json['planned_for'], isNull);
    expect(json['planned_day'], '2026-11-19');
    expect(ShoppingListItem.fromJson(json).plannedFor, (
      day: DateTime(2026, 11, 19),
      mealType: null,
    ));
  });

  test('GP17: an entry for a meal or for no plan stores no planned day', () {
    const item = ShoppingListItem(
      id: 'item-1',
      name: 'Milk',
      normalizedName: 'milk',
      normalizedBrand: '',
      quantity: 1,
      estimatedUnitPrice: 0,
    );

    for (final entry in [
      item,
      item.copyWith(
        plannedFor: (day: DateTime(2026, 11, 19), mealType: MealType.lunch),
      ),
    ]) {
      expect(entry.toJson(), isNot(contains('planned_day')));
    }
    expect(
      () => ShoppingListItem.fromJson({
        ...item.toJson(),
        'planned_day': 'Wednesday',
      }),
      throwsFormatException,
    );
  });

  test('fromJson throws on a planned meal it cannot read', () {
    final json = {
      ...const ShoppingListItem(
        id: 'item-1',
        name: 'Milk',
        normalizedName: 'milk',
        normalizedBrand: '',
        quantity: 1,
        estimatedUnitPrice: 0,
      ).toJson(),
      'planned_for': {'day': '2026-11-19', 'meal_type': 'brunch'},
    };

    expect(() => ShoppingListItem.fromJson(json), throwsFormatException);
  });

  test('fromJson throws without the done flag', () {
    const item = ShoppingListItem(
      id: 'item-1',
      name: 'Milk',
      normalizedName: 'milk',
      normalizedBrand: '',
      quantity: 1,
      estimatedUnitPrice: 0,
    );

    expect(
      () => ShoppingListItem.fromJson(item.toJson()..remove('is_done')),
      throwsFormatException,
    );
  });

  test('an entry is open, in the cart, or archived', () {
    const open = ShoppingListItem(
      id: 'item-1',
      name: 'Milk',
      normalizedName: 'milk',
      normalizedBrand: '',
      quantity: 2,
      estimatedUnitPrice: 0,
    );
    final inCart = open.copyWith(isDone: true);
    final archived = open.copyWith(quantity: 0, isArchived: true);

    expect((open.isOpen, open.isInCart), (true, false));
    expect((inCart.isOpen, inCart.isInCart), (false, true));
    expect((archived.isOpen, archived.isInCart), (false, false));
  });

  test('fromJson throws on invalid payload types', () {
    expect(
      () => ShoppingListItem.fromJson(<String, dynamic>{
        'id': 'item-1',
        'name': 'Milk',
        'brand': 'Acme',
        'normalized_name': 'milk',
        'normalized_brand': 'acme',
        'quantity': '1',
        'estimated_unit_price': 1.0,
      }),
      throwsFormatException,
    );
  });

  group('stock link', () {
    const base = ShoppingListItem(
      id: 'item-1',
      name: 'Vollmilch',
      normalizedName: 'vollmilch',
      normalizedBrand: '',
      quantity: 1,
      estimatedUnitPrice: 0,
    );

    test('item id and image survive the round trip', () {
      final item = base.copyWith(
        stock: (itemId: 'v1', imageUrl: 'https://x.test/m.jpg'),
      );

      final json = item.toJson();
      final decoded = ShoppingListItem.fromJson(json);

      expect(json['inventory_item_id'], 'v1');
      expect(json['image_url'], 'https://x.test/m.jpg');
      expect(decoded.stock, (itemId: 'v1', imageUrl: 'https://x.test/m.jpg'));
    });

    test('an item id without an image is a link without an image', () {
      final decoded = ShoppingListItem.fromJson(
        base.copyWith(stock: (itemId: 'v1', imageUrl: null)).toJson(),
      );

      expect(decoded.stock, (itemId: 'v1', imageUrl: null));
    });

    test('an entry typed by hand has no link', () {
      final json = base.toJson();

      expect(json['inventory_item_id'], isNull);
      expect(json['image_url'], isNull);
      expect(ShoppingListItem.fromJson(json).stock, isNull);
    });

    test('fromJson throws on an image without an item id', () {
      final json = {...base.toJson(), 'image_url': 'https://x.test/m.jpg'};

      expect(() => ShoppingListItem.fromJson(json), throwsFormatException);
    });

    test('copyWith keeps the link when none is given', () {
      final item = base.copyWith(stock: (itemId: 'v1', imageUrl: null));

      expect(item.copyWith(quantity: 3).stock, (itemId: 'v1', imageUrl: null));
    });
  });

  group('the times and recipes of an entry', () {
    final added = DateTime.utc(2026, 12, 20, 9, 30);
    final ticked = DateTime.utc(2026, 12, 21, 18);
    final item = ShoppingListItem(
      id: 'item-1',
      name: 'Milk',
      normalizedName: 'milk',
      normalizedBrand: '',
      quantity: 1,
      estimatedUnitPrice: 0,
      isDone: true,
      addedAt: added,
      doneAt: ticked,
      recipes: const ['Lasagne', 'Chili'],
    );

    test('survive the round trip as the same moments', () {
      final decoded = ShoppingListItem.fromJson(item.toJson());

      expect(decoded.addedAt!.isAtSameMomentAs(added), isTrue);
      expect(decoded.doneAt!.isAtSameMomentAs(ticked), isTrue);
      expect(decoded.recipes, ['Lasagne', 'Chili']);
    });

    test('are stored in UTC, as added_at, done_at and recipes', () {
      final json = ShoppingListItem.fromJson(item.toJson())
          .copyWith(addedAt: added.toLocal())
          .toJson();

      expect(json['added_at'], '2026-12-20T09:30:00.000Z');
      expect(json['done_at'], '2026-12-21T18:00:00.000Z');
      expect(json['recipes'], ['Lasagne', 'Chili']);
    });

    test('an entry of 3.11.1 has none of the three keys and reads without '
        'times and recipes', () {
      final json = item.toJson()
        ..remove('added_at')
        ..remove('done_at')
        ..remove('recipes');

      final decoded = ShoppingListItem.fromJson(json);

      expect(decoded.addedAt, isNull);
      expect(decoded.doneAt, isNull);
      expect(decoded.recipes, isEmpty);
    });

    test('an entry that is taken back has no time of ticking, also stored', () {
      final back = item.copyWith(isDone: false);

      expect(back.doneAt, isNull);
      expect(back.toJson()['done_at'], isNull);
      expect(ShoppingListItem.fromJson(back.toJson()).doneAt, isNull);
    });

    test('an entry without recipes stores no recipes key', () {
      expect(
        item.copyWith(recipes: const []).toJson(),
        isNot(contains('recipes')),
      );
    });

    test('a time or recipes of the wrong type throw', () {
      expect(
        () => ShoppingListItem.fromJson(item.toJson()..['added_at'] = 5),
        throwsFormatException,
      );
      expect(
        () => ShoppingListItem.fromJson(item.toJson()..['recipes'] = 'Lasagne'),
        throwsFormatException,
      );
    });
  });
}
