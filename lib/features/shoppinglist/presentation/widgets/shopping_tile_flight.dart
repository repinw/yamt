import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';

/// Lets a copy of the tile behind [tileContext] fly small into the tab with
/// the key [target], above everything else. The data does not wait for it.
void flyShoppingTile(BuildContext tileContext, GlobalKey target) {
  final tile = tileContext.findRenderObject();
  final end = target.currentContext?.findRenderObject();
  if (tile is! RenderBox || end is! RenderBox) return;
  if (MediaQuery.disableAnimationsOf(tileContext)) return;
  final from = tile.localToGlobal(Offset.zero) & tile.size;
  final to = end.localToGlobal(Offset.zero) & end.size;
  final overlay = Overlay.of(tileContext);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Flight(from: from, to: to, onDone: entry.remove),
  );
  overlay.insert(entry);
}

class _Flight extends StatefulWidget {
  const new({required this.from, required this.to, required this.onDone});

  final Rect from;
  final Rect to;
  final VoidCallback onDone;

  @override
  State<_Flight> createState() => _FlightState();
}

class _FlightState extends State<_Flight> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: AppShopping.tileFlight)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) widget.onDone();
        });

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    return AnimatedBuilder(
      animation: curve,
      builder: (context, _) {
        final t = curve.value;
        final scale = 1 - t * (1 - AppShopping.tileFlightEndScale);
        return Positioned.fromRect(
          rect: Rect.lerp(widget.from, widget.to, t)!,
          child: IgnorePointer(
            child: Opacity(
              opacity: 1 - t * AppShopping.tileFlightFade,
              child: Transform.scale(
                scale: scale,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
