import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sheet_constants.dart';

/// Moves a sheet with a downward drag and pops the route on release when the
/// drag went far or fast enough.
class DragToDismiss extends StatefulWidget {
  /// Creates the drag around the sheet [child].
  const new({required this.child, super.key});

  /// The sheet that moves.
  final Widget child;

  @override
  State<DragToDismiss> createState() => _DragToDismissState();
}

class _DragToDismissState extends State<DragToDismiss>
    with SingleTickerProviderStateMixin {
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: AppSheetTokens.dragSettle,
  )..addListener(_onSettleTick);
  double _dragOffset = 0;
  double _settleFrom = 0;

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  void _onSettleTick() {
    setState(() {
      _dragOffset =
          _settleFrom * (1 - Curves.easeOutCubic.transform(_settle.value));
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _settle.stop();
    setState(() {
      _dragOffset = (_dragOffset + details.delta.dy).clamp(0, double.infinity);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final height = context.size?.height ?? 0;
    final velocity = details.primaryVelocity ?? 0;
    final shouldDismiss =
        velocity > AppSheetTokens.dismissFlingVelocity ||
        _dragOffset > height * AppSheetTokens.dismissDragFraction;
    if (!shouldDismiss) {
      _settleBack();
      return;
    }
    unawaited(_dismiss());
  }

  Future<void> _dismiss() async {
    final route = ModalRoute.of(context);
    await Navigator.of(context).maybePop();
    // PopScope may keep the route open; then return the sheet to its place.
    if (mounted && (route?.isCurrent ?? false)) {
      _settleBack();
    }
  }

  void _settleBack() {
    _settleFrom = _dragOffset;
    _settle.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.deferToChild,
      onVerticalDragUpdate: _onDragUpdate,
      onVerticalDragEnd: _onDragEnd,
      child: Transform.translate(
        offset: Offset(0, _dragOffset),
        child: widget.child,
      ),
    );
  }
}
