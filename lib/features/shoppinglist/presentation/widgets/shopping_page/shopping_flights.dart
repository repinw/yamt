import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';

/// The parts of the list page a picture can stand in.
enum ShoppingPictureZone {
  /// The small tiles of the list on "Zuhause".
  home,

  /// The rows "Im Laden".
  shop,

  /// The tray.
  tray,

  /// The entry ticked last, in the foot "Im Laden".
  last,
}

/// Where a picture that arrives in a zone comes from, the likeliest first. A
/// favorite can stand on the list and in the tray at once, so the zone it
/// left counts.
const Map<ShoppingPictureZone, List<ShoppingPictureZone>> _origins = {
  ShoppingPictureZone.home: [
    ShoppingPictureZone.tray,
    ShoppingPictureZone.shop,
    ShoppingPictureZone.last,
  ],
  ShoppingPictureZone.shop: [
    ShoppingPictureZone.last,
    ShoppingPictureZone.home,
  ],
  ShoppingPictureZone.tray: [ShoppingPictureZone.last],
  ShoppingPictureZone.last: [ShoppingPictureZone.shop],
};

/// A place that shows the picture of one product.
abstract interface class ShoppingPicturePlace {
  /// Where the place is on the screen now; null when it is not laid out.
  Rect? get rect;
}

/// The pictures of one list page: where each product stands, and where it
/// left from a moment ago.
class ShoppingFlights {
  final _departures =
      <(ShoppingPictureZone, String), ({Rect from, Duration when})>{};
  final _places = <(ShoppingPictureZone, String), ShoppingPicturePlace>{};

  static Duration get _now =>
      WidgetsBinding.instance.currentSystemFrameTimeStamp;

  /// Takes [place] for the product [moveKey] in [zone]; returns whether
  /// another place held it, so that the product only moved within its zone.
  bool enter(
    ShoppingPictureZone zone,
    String moveKey,
    ShoppingPicturePlace place,
  ) {
    final held = _places.containsKey((zone, moveKey));
    _places[(zone, moveKey)] = place;
    return held;
  }

  /// Gives the place up, unless another one has taken it since.
  void leave(
    ShoppingPictureZone zone,
    String moveKey,
    ShoppingPicturePlace place,
  ) {
    if (_places[(zone, moveKey)] == place) _places.remove((zone, moveKey));
  }

  /// Remembers that the picture of [moveKey] left [zone] at [from].
  void departFrom(ShoppingPictureZone zone, String moveKey, Rect from) =>
      _departures[(zone, moveKey)] = (from: from, when: _now);

  /// Lets the picture of [moveKey] in [zone] fly on to the place that shows
  /// it next. Needed only where the picture also stays; one that goes away
  /// departs by itself.
  void depart(ShoppingPictureZone zone, String moveKey) {
    if (_places[(zone, moveKey)]?.rect case final from?) {
      // A tap comes between two frames, and the last one can be long gone:
      // the departure counts from the next.
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => departFrom(zone, moveKey, from))
        ..scheduleFrame();
    }
  }

  /// Where the picture of [moveKey] that arrives in [zone] comes from; null
  /// when it did not stand elsewhere a moment ago.
  Rect? arrive(ShoppingPictureZone zone, String moveKey) {
    Rect? from;
    for (final origin in _origins[zone]!) {
      final left = _departures.remove((origin, moveKey));
      if (from == null &&
          left != null &&
          _now - left.when <= AppShopping.flightMemory) {
        from = left.from;
      }
    }
    return from;
  }
}

/// Hands the [ShoppingFlights] of a list page to its pictures.
class ShoppingFlightScope extends InheritedWidget {
  /// Creates the scope.
  const new({required this.flights, required super.child, super.key});

  /// The pictures of the page.
  final ShoppingFlights flights;

  /// The pictures of the page around [context].
  static ShoppingFlights of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShoppingFlightScope>()!.flights;

  @override
  bool updateShouldNotify(ShoppingFlightScope oldWidget) =>
      flights != oldWidget.flights;
}
