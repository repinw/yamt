import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';

/// [child], which scrolls sideways, fading into the page at an edge beyond
/// which more of it is hidden, so a cut word reads as "more follows". Taps go
/// through the fade.
class KochmodusEdgeFade extends StatefulWidget {
  /// Creates the fade over [child].
  const new({required this.child, required this.padding, super.key});

  /// Key of the fade at the start.
  static const startKey = ValueKey<String>('kochmodus-bar-fade-start');

  /// Key of the fade at the end.
  static const endKey = ValueKey<String>('kochmodus-bar-fade-end');

  /// What scrolls.
  final Widget child;

  /// The room at each end of [child] that holds nothing.
  final double padding;

  @override
  State<KochmodusEdgeFade> createState() => _KochmodusEdgeFadeState();
}

class _KochmodusEdgeFadeState extends State<KochmodusEdgeFade> {
  bool _start = false;
  bool _end = false;

  bool _read(ScrollMetrics metrics) {
    final start = metrics.extentBefore > widget.padding;
    final end = metrics.extentAfter > widget.padding;
    if (mounted && (start != _start || end != _end)) {
      setState(() {
        _start = start;
        _end = end;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (notification) => _read(notification.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (notification) => _read(notification.metrics),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              widget.child,
              if (_start)
                const PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  child: _Fade(
                    quarterTurns: 1,
                    fadeKey: KochmodusEdgeFade.startKey,
                  ),
                ),
              if (_end)
                const PositionedDirectional(
                  end: 0,
                  top: 0,
                  bottom: 0,
                  child: _Fade(
                    quarterTurns: 3,
                    fadeKey: KochmodusEdgeFade.endKey,
                  ),
                ),
            ],
          ),
        ),
      );
}

// The app's fade into the page at the edge of a bar ([HomeBarBackdrop], which
// fades upwards from its box), turned sideways: a box without width at the
// edge, the fade inwards from it.
class _Fade extends StatelessWidget {
  const new({required this.quarterTurns, required this.fadeKey});

  final int quarterTurns;
  final Key fadeKey;

  @override
  Widget build(BuildContext context) => RotatedBox(
    quarterTurns: quarterTurns,
    child: HomeBarBackdrop(
      fadeKey: fadeKey,
      child: const SizedBox(width: double.infinity, height: 0),
    ),
  );
}
