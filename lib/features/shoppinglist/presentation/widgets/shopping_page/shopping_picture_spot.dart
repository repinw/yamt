import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_flights.dart';

/// A place for the picture of one product. When the same product stood in
/// another zone a moment ago, its picture flies here above everything else,
/// unless animations are off.
class ShoppingPictureSpot extends StatefulWidget {
  /// Creates the spot.
  const new({
    required this.moveKey,
    required this.zone,
    required this.child,
    super.key,
  });

  /// What the spots of one product share: its normalized name.
  final String moveKey;

  /// The part of the page the spot is in.
  final ShoppingPictureZone zone;

  /// The picture; it takes any size it is given.
  final Widget child;

  @override
  State<ShoppingPictureSpot> createState() => _ShoppingPictureSpotState();
}

class _ShoppingPictureSpotState extends State<ShoppingPictureSpot>
    implements ShoppingPicturePlace {
  // Unseen until the first frame has told whether the picture flies here,
  // unless the tile only moved within its zone.
  var _isShown = false;
  late final ShoppingFlights _flights = ShoppingFlightScope.of(context);
  Rect? _lastRect;
  ScrollPosition? _position;
  OverlayEntry? _flight;

  @override
  void initState() {
    super.initState();
    _isShown = _flights.enter(widget.zone, widget.moveKey, this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _arrive());
  }

  @override
  void didUpdateWidget(ShoppingPictureSpot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _flights
      ..leave(oldWidget.zone, oldWidget.moveKey, this)
      ..enter(widget.zone, widget.moveKey, this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position == _position) return;
    _position?.removeListener(_record);
    _position = position?..addListener(_record);
  }

  @override
  Rect? get rect {
    if (!mounted) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  // The render object is detached before [deactivate], so the place is kept
  // from the last frame and the last scroll.
  void _record() => _lastRect = rect ?? _lastRect;

  void _arrive() {
    if (!mounted) return;
    final from = _flights.arrive(widget.zone, widget.moveKey);
    final to = rect;
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    if (from == null ||
        to == null ||
        MediaQuery.disableAnimationsOf(context) ||
        !(screen.overlaps(from) || screen.overlaps(to))) {
      setState(() => _isShown = true);
      return;
    }
    final flight = _flight = OverlayEntry(
      builder: (_) => _PictureFlight(
        from: from,
        to: () => rect ?? _lastRect ?? to,
        onDone: _land,
        // The overlay lies above the page's own Material, so the letter needs
        // one here to keep the app's font.
        child: Material(type: MaterialType.transparency, child: widget.child),
      ),
    );
    Overlay.of(context).insert(flight);
  }

  void _land() {
    _endFlight();
    if (mounted) setState(() => _isShown = true);
  }

  void _endFlight() {
    _flight
      ?..remove()
      ..dispose();
    _flight = null;
  }

  @override
  void deactivate() {
    if (_lastRect case final from?) {
      _flights.departFrom(widget.zone, widget.moveKey, from);
    }
    super.deactivate();
  }

  @override
  void dispose() {
    _flights.leave(widget.zone, widget.moveKey, this);
    _position?.removeListener(_record);
    _endFlight();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _record());
    return Opacity(opacity: _isShown ? 1 : 0, child: widget.child);
  }
}

class _PictureFlight extends StatefulWidget {
  const new({
    required this.from,
    required this.to,
    required this.onDone,
    required this.child,
  });

  final Rect from;

  /// Where the spot is now: the list may scroll while the picture flies.
  final Rect Function() to;
  final VoidCallback onDone;
  final Widget child;

  @override
  State<_PictureFlight> createState() => _PictureFlightState();
}

class _PictureFlightState extends State<_PictureFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: AppShopping.tileFlight)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) widget.onDone();
        })
        ..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (_, child) => Positioned.fromRect(
      rect: Rect.lerp(
        widget.from,
        widget.to(),
        Curves.easeInOutCubic.transform(_controller.value),
      )!,
      child: IgnorePointer(child: child),
    ),
    child: widget.child,
  );
}
