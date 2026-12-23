import 'dart:math' as math;

import 'package:yamt/core/constants/app_shopping_constants.dart';

/// How far the tray is pulled up.
enum ShoppingTraySize {
  /// Only the input shows.
  compact,

  /// The input and the first rows of tiles.
  normal,

  /// All but the last row of the list.
  large,
}

/// The heights of the tray in the [room] above the keyboard.
class ShoppingTrayHeights {
  /// Creates the heights; the compact tray is [compactContent] high.
  factory fromRoom(double room, {required double compactContent}) {
    final normal = math.min(
      AppShopping.trayHeight,
      room * AppShopping.trayHeightFraction,
    );
    return ShoppingTrayHeights._(
      room: room,
      compact: math.min(normal, compactContent),
      normal: normal,
      large: math.max(normal, room - AppShopping.trayListStrip),
    );
  }

  const new _({
    required this.room,
    required this.compact,
    required this.normal,
    required this.large,
  });

  /// The room of the page above the keyboard.
  final double room;

  /// Height of the compact tray.
  final double compact;

  /// Height of the normal tray.
  final double normal;

  /// Height of the large tray.
  final double large;

  /// The height of [size].
  double of(ShoppingTraySize size) => switch (size) {
    ShoppingTraySize.compact => compact,
    ShoppingTraySize.normal => normal,
    ShoppingTraySize.large => large,
  };

  /// Where [height] lies between the sizes: 0 is compact, 1 normal, 2 large.
  double stepOf(double height) {
    if (height <= normal) {
      return normal == compact ? 1 : (height - compact) / (normal - compact);
    }
    return large == normal ? 2 : 1 + (height - normal) / (large - normal);
  }

  /// The height at [step] between the sizes.
  double atStep(double step) => step <= 1
      ? compact + (normal - compact) * step
      : normal + (large - normal) * (step - 1);

  /// The size a tray let go at [height] with [speed] (less than zero for up)
  /// takes: the nearest, and after a quick pull one in its direction.
  ShoppingTraySize settle(double height, double speed) {
    // The room can change under the finger and leave [height] outside.
    final at = height.clamp(compact, large);
    final ahead = speed.abs() <= AppShopping.trayFlingSpeed
        ? ShoppingTraySize.values
        : [
            for (final size in ShoppingTraySize.values)
              if (speed < 0 ? of(size) >= at : of(size) <= at) size,
          ];
    double distance(ShoppingTraySize size) => (of(size) - at).abs();
    return ahead.reduce((a, b) => distance(b) < distance(a) ? b : a);
  }
}
