import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_typed_entry.dart';

void main() {
  group('readShoppingTypedEntry (K123)', () {
    // Typed, then the name, the note and the quantity of the entry.
    final rows = <(String, String, String?, int)>[
      ('Milch', 'Milch', null, 1),
      ('2 Milch', 'Milch', null, 2),
      ('Milch 2', 'Milch', null, 2),
      ('3x Milch', 'Milch', null, 3),
      ('3 x Milch', 'Milch', null, 3),
      ('3× Milch', 'Milch', null, 3),
      ('Hackfleisch 500 g', 'Hackfleisch', '500 g', 1),
      ('500 g Hackfleisch', 'Hackfleisch', '500 g', 1),
      ('Qqtest 500 g', 'Qqtest', '500 g', 1),
      ('Zaubertrank', 'Zaubertrank', null, 1),
      ('Rote Bete 2', 'Rote Bete', null, 2),
      ('Rote Bete 500 g', 'Rote Bete', '500 g', 1),
      ('2 Rote Bete', 'Rote Bete', null, 2),
      ('  Milch  ', 'Milch', null, 1),
      // Changed 2026-12-23: an amount typed without a space. The last two
      // are guards ("up" and "%" are no amount words).
      ('200g Hackfleisch', 'Hackfleisch', '200 g', 1),
      ('Hackfleisch 200g', 'Hackfleisch', '200 g', 1),
      ('Milch 1,5l', 'Milch', '1,5 l', 1),
      ('2 Milch 500ml', 'Milch', '500 ml', 2),
      ('7up', '7up', null, 1),
      ('Milch 3,5%', 'Milch 3,5%', null, 1),
    ];

    for (final (typed, name, note, quantity) in rows) {
      test('"$typed" is $quantity× $name${note == null ? '' : ' ($note)'}', () {
        final entry = readShoppingTypedEntry(typed);

        expect(
          (entry.name, entry.note, entry.quantity),
          (name, note, quantity),
        );
      });
    }

    test('a count and an amount together: the count is the quantity, the '
        'amount the note', () {
      final entry = readShoppingTypedEntry('2x 500 g Hackfleisch');

      expect(
        (entry.name, entry.note, entry.quantity),
        ('Hackfleisch', '500 g', 2),
      );
    });

    test('a number that is part of the name stays when one word is left', () {
      final entry = readShoppingTypedEntry('7');

      expect((entry.name, entry.quantity), ('7', 1));
    });

    test('a number of three digits is no count', () {
      final entry = readShoppingTypedEntry('Milch 250');

      expect(entry.quantity, 1);
    });

    test('empty text has an empty name', () {
      final entry = readShoppingTypedEntry('   ');

      expect((entry.name, entry.note, entry.quantity), ('', null, 1));
    });
  });

  group('splitShoppingTypedItems (K69)', () {
    test('a comma ends an item; the rest is what is still typed', () {
      final result = splitShoppingTypedItems('Banane, Gurke');

      expect(result.ended, ['Banane']);
      expect(result.rest, 'Gurke');
    });

    test('text without a comma ends nothing', () {
      final result = splitShoppingTypedItems('Banane');

      expect(result.ended, isEmpty);
      expect(result.rest, 'Banane');
    });

    test('a comma inside a number ends nothing', () {
      final result = splitShoppingTypedItems('1,5 l Milch');

      expect(result.ended, isEmpty);
      expect(result.rest, '1,5 l Milch');
    });

    test('a comma inside a number does not hide the one after the item', () {
      final result = splitShoppingTypedItems('1,5 l Milch, Brot');

      expect(result.ended, ['1,5 l Milch']);
      expect(result.rest, 'Brot');
    });

    test('a trailing comma ends the item and leaves an empty rest', () {
      final result = splitShoppingTypedItems('Banane,');

      expect(result.ended, ['Banane']);
      expect(result.rest, '');
    });

    test('several commas end several items, in order', () {
      final result = splitShoppingTypedItems('Banane, Gurke, Milch');

      expect(result.ended, ['Banane', ' Gurke']);
      expect(result.rest, 'Milch');
    });

    test('empty parts end nothing worth adding', () {
      final result = splitShoppingTypedItems('Milch,, Brot');

      expect(
        [
          for (final part in result.ended)
            if (part.trim().isNotEmpty) part,
        ],
        ['Milch'],
      );
      expect(result.rest, 'Brot');
    });

    test('a lone comma ends an empty item and leaves an empty rest', () {
      final result = splitShoppingTypedItems(',');

      expect(result.ended.where((part) => part.trim().isNotEmpty), isEmpty);
      expect(result.rest, '');
    });

    test('empty text has no item and no rest', () {
      final result = splitShoppingTypedItems('');

      expect(result.ended, isEmpty);
      expect(result.rest, '');
    });
  });
}
