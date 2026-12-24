import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_pot_order.dart';

final _made = DateTime.utc(2026, 1, 1);

KitchenUtensil _pot(String id, {DateTime? cookedAt}) => KitchenUtensil(
  id: id,
  name: id,
  weightGrams: 500,
  createdAt: _made,
  updatedAt: _made,
  lastCookedAt: cookedAt,
);

List<String> _ids(List<KitchenUtensil> pots) => [for (final p in pots) p.id];

void main() {
  group('kochmodusPotOrder', () {
    test('four or fewer keep their order, used or not', () {
      final pots = [
        _pot('a'),
        _pot('b', cookedAt: _made.add(const Duration(days: 3))),
        _pot('c', cookedAt: _made.add(const Duration(days: 9))),
        _pot('d'),
      ];

      expect(_ids(kochmodusPotOrder(pots)), ['a', 'b', 'c', 'd']);
    });

    test('more than four: last used first, then the unused in order', () {
      final pots = [
        _pot('a'),
        _pot('b', cookedAt: _made.add(const Duration(days: 3))),
        _pot('c'),
        _pot('d', cookedAt: _made.add(const Duration(days: 9))),
        _pot('e'),
      ];

      expect(_ids(kochmodusPotOrder(pots)), ['d', 'b', 'a', 'c', 'e']);
    });

    test('pots used at the same moment keep their order', () {
      final at = _made.add(const Duration(days: 1));
      final pots = [
        _pot('a'),
        _pot('b', cookedAt: at),
        _pot('c', cookedAt: at),
        _pot('d'),
        _pot('e'),
      ];

      expect(_ids(kochmodusPotOrder(pots)), ['b', 'c', 'a', 'd', 'e']);
    });
  });

  group('kochmodusShortPots', () {
    final ordered = [for (final id in 'abcdef'.split('')) _pot(id)];

    test('the first four when none is chosen', () {
      expect(kochmodusShortPots(ordered, const []), {'a', 'b', 'c', 'd'});
    });

    test('a chosen pot out of the front takes the last place', () {
      expect(kochmodusShortPots(ordered, const ['e']), {'a', 'b', 'c', 'e'});
    });

    test('two chosen pots take two places', () {
      expect(kochmodusShortPots(ordered, const ['f', 'b']), {
        'a',
        'b',
        'c',
        'f',
      });
    });

    test('more than four chosen all show', () {
      final five = ['a', 'b', 'c', 'd', 'e'];

      expect(kochmodusShortPots(ordered, five), five.toSet());
    });

    test('an id that is no utensil any more is ignored', () {
      expect(kochmodusShortPots(ordered, const ['gone']), {'a', 'b', 'c', 'd'});
    });
  });
}
