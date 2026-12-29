import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';

/// The snack bar on screen: comes up from behind the menu or, over any other
/// page, floats in above what stands at the bottom. It hides itself after
/// [timeout] (with a screen reader on, only when it has no action), and closes
/// on a swipe down or on its action.
class AppSnackBarView extends StatefulWidget {
  /// Creates the snack bar around the card that [cardBuilder] returns.
  const new({
    required this.cardBuilder,
    required this.overlay,
    required this.hasAction,
    required this.timeout,
    required this.onClosed,
    required this.onGone,
    super.key,
  });

  /// Builds the card. It gets whether the card sits on the menu's frame, and
  /// what closes the snack bar as its action.
  final Widget Function({required bool isAttached, required VoidCallback close})
  cardBuilder;

  /// The overlay the snack bar stands in.
  final OverlayState overlay;

  /// Whether the card has an action.
  final bool hasAction;

  /// How long the card stays; null keeps it until the user closes it.
  final Duration? timeout;

  /// Called when the card closes; true when its action closed it.
  final void Function({required bool byAction}) onClosed;

  /// Called when the card leaves the tree without closing, for example
  /// with its overlay.
  final VoidCallback onGone;

  @override
  State<AppSnackBarView> createState() => _AppSnackBarViewState();
}

class _AppSnackBarViewState extends State<AppSnackBarView>
    with SingleTickerProviderStateMixin {
  late final _slide = AnimationController(
    vsync: this,
    duration: AppGraphit.stateChange,
  );
  late final _curve = CurvedAnimation(parent: _slide, curve: Curves.easeOut);
  Timer? _timeout;
  var _closing = false;

  /// What the card stands on; null until the first frame measured it.
  AppSnackBarGround? _ground;

  @override
  void initState() {
    super.initState();
    _followGround();
    final timeout = widget.timeout;
    // The time on screen starts once the card is fully in.
    unawaited(
      _slide.forward().then((_) {
        if (timeout != null && mounted) {
          _timeout = Timer(timeout, _onTimeout);
        }
      }),
    );
  }

  /// Measures the ground after each frame that is drawn while the card shows:
  /// the page below it may close, open a sheet, or bring up the keyboard.
  void _followGround() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final ground = appSnackBarGround(widget.overlay, current: _ground);
      if (ground != _ground) {
        setState(() => _ground = ground);
      }
      _followGround();
    });
  }

  void _onTimeout() {
    // Like the Material snack bar: with a screen reader on, a card with an
    // action stays until the user reaches and uses or closes it.
    if (widget.hasAction && MediaQuery.accessibleNavigationOf(context)) {
      return;
    }
    unawaited(_hide());
  }

  @override
  void dispose() {
    _timeout?.cancel();
    _curve.dispose();
    _slide.dispose();
    if (!_closing) {
      widget.onGone();
    }
    super.dispose();
  }

  Future<void> _hide() async {
    if (_closing) {
      return;
    }
    _closing = true;
    await _slide.reverse();
    widget.onClosed(byAction: false);
  }

  void _close({required bool byAction}) {
    if (_closing) {
      return;
    }
    _closing = true;
    widget.onClosed(byAction: byAction);
  }

  @override
  Widget build(BuildContext context) {
    final ground = _ground;
    final isAttached = ground?.isMenu ?? false;
    final insets = MediaQuery.viewPaddingOf(context);
    Widget card = Dismissible(
      key: const ValueKey<String>('app-snack-bar'),
      direction: DismissDirection.down,
      onDismissed: (_) => _close(byAction: false),
      child: Semantics(
        container: true,
        liveRegion: true,
        onDismiss: () => _close(byAction: false),
        child: widget.cardBuilder(
          isAttached: isAttached,
          close: () => _close(byAction: true),
        ),
      ),
    );
    card = SlideTransition(
      position: Tween(
        begin: Offset(0, isAttached ? 1 : AppSizes.snackBarFloatSlide),
        end: Offset.zero,
      ).animate(_curve),
      child: card,
    );
    return Positioned.fill(
      child: Visibility.maintain(
        visible: ground != null,
        child: CustomSingleChildLayout(
          delegate: _AboveGround(
            bottom: switch (ground) {
              (:final height, isMenu: true) =>
                height - AppSizes.snackBarOverlap,
              final ground => (ground?.height ?? 0) + AppSpacing.xs,
            },
            top: insets.top + AppSpacing.xs,
            left: insets.left + AppSpacing.md,
            right: insets.right + AppSpacing.md,
          ),
          // On the menu's frame the card shows only above the frame's edge, so
          // it seems to come from behind it.
          child: ClipPath(
            clipper: isAttached ? const _AboveFrame() : null,
            clipBehavior: isAttached ? Clip.antiAlias : Clip.none,
            child: FadeTransition(
              opacity: isAttached ? kAlwaysCompleteAnimation : _curve,
              child: card,
            ),
          ),
        ),
      ),
    );
  }
}

/// Stands the card [bottom] above the lower edge, but never higher than [top],
/// between [left] and [right].
class _AboveGround extends SingleChildLayoutDelegate {
  const new({
    required this.bottom,
    required this.top,
    required this.left,
    required this.right,
  });

  final double bottom;
  final double top;
  final double left;
  final double right;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tightFor(
        width: math.max(0, constraints.maxWidth - left - right),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      Offset(left, math.max(top, size.height - bottom - childSize.height));

  @override
  bool shouldRelayout(_AboveGround old) =>
      old.bottom != bottom ||
      old.top != top ||
      old.left != left ||
      old.right != right;
}

/// The card and the room for its shadow down to the frame's top edge, and
/// below it only the strip of the card that fills the frame's round corners.
class _AboveFrame extends CustomClipper<Path> {
  const new();

  @override
  Path getClip(Size size) => Path()
    ..addRect(
      Rect.fromLTRB(
        -AppSizes.snackBarShadowRoom,
        -AppSizes.snackBarShadowRoom,
        size.width + AppSizes.snackBarShadowRoom,
        size.height - AppSizes.snackBarOverlap,
      ),
    )
    ..addRect(Offset.zero & size);

  @override
  bool shouldReclip(_AboveFrame old) => false;
}
