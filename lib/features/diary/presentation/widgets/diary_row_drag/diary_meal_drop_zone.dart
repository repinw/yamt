import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag_scope.dart';

/// A meal of the food list that takes a dragged row. While the finger is over
/// it, it has a frame; the copy of the row says what letting go does.
class DiaryMealDropZone extends StatefulWidget {
  /// Makes [child], everything the list shows of [meal], a place to drop.
  const new({required this.meal, required this.child, super.key});

  /// The meal.
  final MealType meal;

  /// The heading, bar and rows of the meal.
  final Widget child;

  /// Key of the frame of [meal].
  static Key frameKey(MealType meal) =>
      ValueKey('diary-meal-drop-frame-${meal.name}');

  @override
  State<DiaryMealDropZone> createState() => _DiaryMealDropZoneState();
}

class _DiaryMealDropZoneState extends State<DiaryMealDropZone> {
  DiaryRowDrag? _drag;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _drag = DiaryRowDragScope.maybeOf(context)?..addZone(widget.meal, context);
  }

  @override
  void didUpdateWidget(DiaryMealDropZone oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.meal != widget.meal) {
      _drag
        ?..removeZone(oldWidget.meal, context)
        ..addZone(widget.meal, context);
    }
  }

  @override
  void dispose() {
    _drag?.removeZone(widget.meal, context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drag = _drag;
    if (drag == null) {
      return widget.child;
    }
    return ListenableBuilder(
      listenable: drag,
      builder: (context, child) {
        return Stack(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            child!,
            if (drag.over == widget.meal) _Frame(meal: widget.meal),
          ],
        );
      },
      child: widget.child,
    );
  }
}

/// The frame reaches past the meal on both sides, so its content keeps its
/// place.
class _Frame extends StatelessWidget {
  const new({required this.meal});

  final MealType meal;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      left: -AppMealView.dropFrameReach,
      right: -AppMealView.dropFrameReach,
      child: IgnorePointer(
        child: DecoratedBox(
          key: DiaryMealDropZone.frameKey(meal),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: FoodLabelColors.of(context).accentText,
              width: AppMealView.previewBorder,
            ),
          ),
        ),
      ),
    );
  }
}
