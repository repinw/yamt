import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/core/widgets/app_snack_bar_pages.dart';
import 'package:yamt/core/widgets/app_snack_bar_place.dart';
import 'package:yamt/core/widgets/app_snack_bar_wait.dart';

/// The snack bar on screen: comes up from behind the menu, the bar or the
/// edge at the bottom or, over the keyboard and a sheet, fades in above them.
/// It never moves from there: when the bottom changes, it fades out, and
/// comes again where something closed. It hides itself after [timeout] (with a
/// screen reader on, only when it has no action), and closes on a swipe down
/// or on its action.
class AppSnackBarView extends StatefulWidget {
  /// Creates the snack bar around the card that [cardBuilder] returns.
  const new({
    required this.cardBuilder,
    required this.overlay,
    required this.hasAction,
    required this.timeout,
    required this.pagesOpened,
    required this.onClosed,
    required this.onGone,
    super.key,
  });

  /// Builds the card. It gets what the card grows out of, null while it
  /// floats, and what closes the snack bar as its action.
  final Widget Function({
    required AppSnackBarDock? dock,
    required VoidCallback close,
  })
  cardBuilder;

  /// The overlay the snack bar stands in.
  final OverlayState overlay;

  /// Whether the card has an action.
  final bool hasAction;

  /// How long the card stays; null keeps it until the user closes it.
  final Duration? timeout;

  /// [appPagesOpened] when the message was sent.
  final int pagesOpened;

  /// Called when the card closes; true when its action closed it.
  final void Function({required bool byAction}) onClosed;

  /// Called when the card leaves the tree without closing, for example
  /// with its overlay.
  final VoidCallback onGone;

  @override
  State<AppSnackBarView> createState() => _AppSnackBarViewState();
}

/// Where the card is between coming and going.
enum _Phase {
  /// Not on screen, until the bottom of the screen is still.
  waiting,

  /// On screen, also while it comes in.
  shown,

  /// On its way out, to wait and come again.
  leaving,

  /// On its way out for good.
  closing,
}

class _AppSnackBarViewState extends State<AppSnackBarView>
    with TickerProviderStateMixin {
  /// 0 while the card is behind what it grows out of, 1 in its place.
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: AppDurations.move,
  );
  late final _slideCurve = CurvedAnimation(
    parent: _slide,
    curve: AppCurves.move,
  );
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: AppDurations.move,
  );
  late final CurvedAnimation _fadeCurve = CurvedAnimation(
    parent: _fade,
    curve: AppCurves.move,
  );
  Timer? _timeout;
  _Phase _phase = _Phase.waiting;

  /// What the card stands on; null until it first shows. It changes only
  /// while nothing of the card shows.
  AppSnackBarGround? _ground;

  /// [appPagesOpened] when the card came, or when the message was sent.
  late int _pagesOpened = widget.pagesOpened;

  /// Whether the keyboard was open when the card came.
  var _hadKeyboard = false;

  /// The text field that had the focus when the card came.
  FocusNode? _field;

  final _wait = AppSnackBarWait();

  @override
  void initState() {
    super.initState();
    _followGround();
  }

  /// Looks at the ground after each frame that is drawn while the card is
  /// there: the page below it may close, open a sheet, or bring up the
  /// keyboard.
  void _followGround() {
    SchedulerBinding.instance.addPostFrameCallback((now) {
      if (!mounted) {
        return;
      }
      switch (_phase) {
        case _Phase.waiting:
          _waitForGround(now);
        case _Phase.shown:
          _checkGround();
        case _Phase.leaving || _Phase.closing:
      }
      _followGround();
    });
  }

  /// Whether the card goes for good when the user opens something else. One
  /// that has to stay until it is read comes back.
  bool get _endsWithPage => widget.timeout != null && !_staysForReader;

  // Like the Material snack bar: with a screen reader on, a card with an
  // action stays until the user reaches and uses or closes it.
  bool get _staysForReader =>
      widget.hasAction && MediaQuery.accessibleNavigationOf(context);

  double get _keyboard =>
      MediaQuery.viewInsetsOf(widget.overlay.context).bottom;

  void _waitForGround(Duration now) {
    final opened = appPageOpenedSince(_pagesOpened);
    if (opened != null) {
      if (isDialogOrMenu(opened)) {
        // The frames in which it closes come by themselves.
        _wait.restart();
        return;
      }
      if (_ground != null && _endsWithPage) {
        _close(byAction: false);
        return;
      }
    }
    final ground = _wait.ground(widget.overlay, now, isFirst: _ground == null);
    if (ground == null) {
      // Nothing else may draw the frame that ends the wait.
      SchedulerBinding.instance.scheduleFrame();
    } else {
      _show(ground);
    }
  }

  void _show(AppSnackBarGround ground) {
    _wait.restart();
    _pagesOpened = appPagesOpened();
    _hadKeyboard = _keyboard > 0;
    _field = focusedFieldOnTopPage();
    setState(() {
      _ground = ground;
      _phase = _Phase.shown;
    });
    final isDocked = ground.dock != null;
    _slide.value = isDocked ? 0 : 1;
    _fade.value = isDocked ? 1 : 0;
    final coming = isDocked ? _slide : _fade;
    // The time on screen starts once the card is fully in.
    unawaited(
      coming.forward().then((_) {
        final timeout = widget.timeout;
        if (timeout != null && mounted && _phase == _Phase.shown) {
          _timeout = Timer(timeout, _onTimeout);
        }
      }),
    );
  }

  void _checkGround() {
    final opened = appPageOpenedSince(_pagesOpened);
    final opensKeyboard = !_hadKeyboard && _keyboard > 0;
    // Without a newly tapped field the keyboard only came up late.
    final field = opensKeyboard ? focusedFieldOnTopPage() : null;
    final opensField = field != null && field != _field;
    if ((opened != null && !isDialogOrMenu(opened)) || opensField) {
      unawaited(_fadeOut(forGood: _endsWithPage));
    } else if (opened != null ||
        opensKeyboard ||
        appSnackBarGround(widget.overlay) != _ground) {
      unawaited(_fadeOut(forGood: false));
    }
  }

  /// Fades the card out where it stands.
  Future<void> _fadeOut({required bool forGood}) async {
    _timeout?.cancel();
    _slide.stop();
    setState(() => _phase = forGood ? _Phase.closing : _Phase.leaving);
    await _fade.reverse();
    if (!mounted) {
      return;
    }
    if (forGood) {
      widget.onClosed(byAction: false);
      return;
    }
    setState(() => _phase = _Phase.waiting);
  }

  void _onTimeout() {
    if (_phase != _Phase.shown || _staysForReader) {
      return;
    }
    unawaited(_goBackOrFade());
  }

  Future<void> _goBackOrFade() async {
    if (_ground!.dock == null) {
      return await _fadeOut(forGood: true);
    }
    setState(() => _phase = _Phase.closing);
    await _slide.reverse();
    if (mounted) {
      widget.onClosed(byAction: false);
    }
  }

  @override
  void dispose() {
    _timeout?.cancel();
    _slideCurve.dispose();
    _slide.dispose();
    _fadeCurve.dispose();
    _fade.dispose();
    // Does nothing for a card that closed.
    widget.onGone();
    super.dispose();
  }

  void _close({required bool byAction}) {
    _phase = _Phase.closing;
    widget.onClosed(byAction: byAction);
  }

  @override
  Widget build(BuildContext context) {
    final ground = _ground;
    Widget card = Dismissible(
      key: const ValueKey<String>('app-snack-bar'),
      direction: DismissDirection.down,
      onDismissed: (_) => _close(byAction: false),
      child: Semantics(
        container: true,
        liveRegion: true,
        onDismiss: () => _close(byAction: false),
        child: widget.cardBuilder(
          dock: ground?.dock,
          close: () => _close(byAction: true),
        ),
      ),
    );
    card = SlideTransition(
      position: Tween(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(_slideCurve),
      child: card,
    );
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: _phase != _Phase.shown,
        child: Visibility.maintain(
          visible: ground != null && _phase != _Phase.waiting,
          child: AppSnackBarStand(
            ground: ground,
            child: FadeTransition(opacity: _fadeCurve, child: card),
          ),
        ),
      ),
    );
  }
}
