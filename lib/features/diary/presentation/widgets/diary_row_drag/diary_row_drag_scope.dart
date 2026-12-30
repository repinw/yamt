import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag.dart';

/// Lets the rows below it move to another meal by a drag, or by an action of
/// a screen reader. Without a scope, as on the page of one meal, a row stays
/// where it is.
class DiaryRowDragScope extends StatefulWidget {
  /// Creates the scope of the food list that [builder] draws. [builder] runs
  /// again when a drag starts or ends and hears whether one runs.
  const new({required this.onMove, required this.builder, super.key});

  /// Moves the row to the meal.
  final void Function(DiaryMovableRow row, MealType meal) onMove;

  /// Draws the food list.
  final Widget Function(BuildContext context, {required bool isDragging})
  builder;

  /// The drag of the food list around [context], or null outside of one.
  static DiaryRowDrag? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DragScope>()?.drag;

  @override
  State<DiaryRowDragScope> createState() => _DiaryRowDragScopeState();
}

class _DiaryRowDragScopeState extends State<DiaryRowDragScope> {
  late final _drag = DiaryRowDrag(
    onDrop: (row, meal) => widget.onMove(row, meal),
  )..addListener(_onDrag);
  var _isDragging = false;

  void _onDrag() {
    if (mounted && _isDragging != (_drag.row != null)) {
      setState(() => _isDragging = _drag.row != null);
    }
  }

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _DragScope(
    drag: _drag,
    child: Builder(
      builder: (context) => widget.builder(context, isDragging: _isDragging),
    ),
  );
}

class _DragScope extends InheritedWidget {
  const new({required this.drag, required super.child});

  final DiaryRowDrag drag;

  @override
  bool updateShouldNotify(_DragScope oldWidget) => drag != oldWidget.drag;
}
