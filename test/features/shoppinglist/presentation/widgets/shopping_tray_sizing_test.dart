import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray_sizing.dart';

ShoppingTrayHeights _heights(double room, {double content = 80}) =>
    ShoppingTrayHeights.fromRoom(room, compactContent: content);

void main() {
  group('the three heights', () {
    test('a tall phone: the normal tray stops at its largest height, the '
        'large one leaves the last row of the list', () {
      final heights = _heights(800);

      expect(heights.compact, 80);
      expect(heights.normal, AppShopping.trayHeight);
      expect(heights.large, 800 - AppShopping.trayListStrip);
      expect(heights.room, 800);
    });

    test('a smaller phone: the normal tray takes two thirds of the room', () {
      final heights = _heights(500);

      expect(
        heights.normal,
        closeTo(500 * AppShopping.trayHeightFraction, 1e-9),
      );
      expect(heights.compact, lessThan(heights.normal));
      expect(heights.large, greaterThan(heights.normal));
    });

    test('a very small room: the large tray is no smaller than the normal '
        'one', () {
      final heights = _heights(300);

      expect(heights.large, heights.normal);
      expect(heights.compact, lessThanOrEqualTo(heights.normal));
    });

    test('with the keyboard open the room is small and the sizes still '
        'stay in order', () {
      for (final room in [120.0, 200.0, 280.0, 360.0]) {
        final heights = _heights(room, content: 100);

        expect(
          heights.compact,
          lessThanOrEqualTo(heights.normal),
          reason: '$room',
        );
        expect(
          heights.normal,
          lessThanOrEqualTo(heights.large),
          reason: '$room',
        );
        expect(heights.large, lessThanOrEqualTo(room), reason: '$room');
      }
    });

    test('large text: a compact tray that needs more than the normal one '
        'is not higher than it', () {
      final heights = _heights(800, content: 500);

      expect(heights.compact, heights.normal);
    });

    test('of() gives the height of each size', () {
      final heights = _heights(800);

      expect(heights.of(ShoppingTraySize.compact), heights.compact);
      expect(heights.of(ShoppingTraySize.normal), heights.normal);
      expect(heights.of(ShoppingTraySize.large), heights.large);
    });
  });

  group('steps between the sizes', () {
    test('the sizes are the steps 0, 1 and 2', () {
      final heights = _heights(800);

      expect(heights.stepOf(heights.compact), 0);
      expect(heights.stepOf(heights.normal), 1);
      expect(heights.stepOf(heights.large), 2);
      expect(heights.atStep(0), heights.compact);
      expect(heights.atStep(1), heights.normal);
      expect(heights.atStep(2), heights.large);
    });

    test('in between, the step is the share of the way', () {
      final heights = _heights(800);
      final halfway = (heights.compact + heights.normal) / 2;
      final upper = (heights.normal + heights.large) / 2;

      expect(heights.stepOf(halfway), closeTo(0.5, 1e-9));
      expect(heights.stepOf(upper), closeTo(1.5, 1e-9));
      expect(heights.atStep(0.5), closeTo(halfway, 1e-9));
      expect(heights.atStep(1.5), closeTo(upper, 1e-9));
    });

    test('stepOf and atStep undo each other', () {
      final heights = _heights(700);

      for (var step = 0.0; step <= 2; step += 0.25) {
        expect(heights.stepOf(heights.atStep(step)), closeTo(step, 1e-9));
      }
    });

    test('equal sizes do not divide by zero', () {
      final heights = _heights(300);

      expect(heights.large, heights.normal);
      expect(heights.stepOf(heights.normal), isNot(isNaN));
      expect(heights.stepOf(heights.large + 10), 2);
      expect(heights.atStep(2), heights.large);
      final tiny = _heights(120, content: 300);
      expect(tiny.compact, tiny.normal);
      expect(tiny.stepOf(tiny.normal), 1);
      expect(tiny.atStep(0.5), tiny.normal);
    });
  });

  group('settle', () {
    final heights = _heights(800);
    const slow = AppShopping.trayFlingSpeed;

    test('a slow let go takes the nearest size', () {
      expect(heights.settle(heights.compact + 20, 0), ShoppingTraySize.compact);
      expect(heights.settle(heights.normal - 20, 0), ShoppingTraySize.normal);
      expect(heights.settle(heights.normal + 20, 0), ShoppingTraySize.normal);
      expect(heights.settle(heights.large - 20, 0), ShoppingTraySize.large);
    });

    test('a speed at the limit is still slow', () {
      expect(
        heights.settle(heights.normal + 20, -slow),
        ShoppingTraySize.normal,
      );
      expect(
        heights.settle(heights.normal - 20, slow),
        ShoppingTraySize.normal,
      );
    });

    test('a quick pull up takes the nearest size above, though another is '
        'nearer', () {
      final nearCompact = heights.compact + 10;

      expect(heights.settle(nearCompact, 0), ShoppingTraySize.compact);
      expect(heights.settle(nearCompact, -(slow + 1)), ShoppingTraySize.normal);
      final justAboveNormal = heights.normal + 10;
      expect(
        heights.settle(justAboveNormal, -(slow + 1)),
        ShoppingTraySize.large,
      );
    });

    test('a quick pull down takes the nearest size below', () {
      final nearLarge = heights.large - 10;

      expect(heights.settle(nearLarge, 0), ShoppingTraySize.large);
      expect(heights.settle(nearLarge, slow + 1), ShoppingTraySize.normal);
      final justBelowNormal = heights.normal - 10;
      expect(
        heights.settle(justBelowNormal, slow + 1),
        ShoppingTraySize.compact,
      );
    });

    test('on a size exactly, any speed keeps it', () {
      for (final speed in [-2000.0, -slow - 1, 0.0, slow + 1, 2000.0]) {
        expect(heights.settle(heights.normal, speed), ShoppingTraySize.normal);
      }
    });

    test('a quick pull up from above the large size, or down from below the '
        'compact size, takes the size it is nearest to', () {
      final aboveLarge = heights.large + 30;
      final belowCompact = heights.compact - 30;

      for (final speed in [-3000.0, -(slow + 1), 0.0, slow + 1, 3000.0]) {
        expect(
          heights.settle(aboveLarge, speed),
          ShoppingTraySize.large,
          reason: 'above large at speed $speed',
        );
        expect(
          heights.settle(belowCompact, speed),
          ShoppingTraySize.compact,
          reason: 'below compact at speed $speed',
        );
      }
    });

    test('a pull that ends anywhere between compact and large takes some '
        'size, at every speed', () {
      for (final speed in [-3000.0, -500.0, 0.0, 500.0, 3000.0]) {
        for (var h = heights.compact; h <= heights.large; h += 17) {
          expect(
            () => heights.settle(h, speed),
            returnsNormally,
            reason: 'height $h at speed $speed',
          );
        }
      }
    });
  });
}
