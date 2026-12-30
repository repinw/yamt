import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_dashed_frame_painter.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag_scope.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A row that a hold lifts, so the finger can drag it to another meal. While
/// it is lifted, an empty dashed place stays where it was.
class DiaryDraggableRow extends StatefulWidget {
  /// Makes [child], the row of [row], draggable.
  const new({required this.row, required this.child, super.key});

  /// What moves.
  final DiaryMovableRow row;

  /// The row.
  final Widget child;

  /// Key of the place that the lifted row with the first id [id] leaves.
  static Key placeKey(String id) => ValueKey('diary-row-drag-place-$id');

  /// Key of the words over the dragged copy: what letting go does.
  static const hintKey = Key('diary_row_drag_hint');

  /// The other meals as actions a screen reader offers on the row [row].
  static Map<CustomSemanticsAction, VoidCallback>? actionsOf(
    BuildContext context,
    DiaryMovableRow row,
  ) {
    final drag = DiaryRowDragScope.maybeOf(context);
    if (drag == null) {
      return null;
    }
    final l10n = AppLocalizations.of(context)!;
    return {
      for (final meal in MealType.sectionOrder)
        if (meal != row.meal)
          CustomSemanticsAction(label: diaryMoveLabel(l10n, row, meal)): () =>
              drag.onDrop(row, meal),
    };
  }

  @override
  State<DiaryDraggableRow> createState() => _DiaryDraggableRowState();
}

/// What moving [row] to [meal] does, such as "Für Abendessen planen".
String diaryMoveLabel(
  AppLocalizations l10n,
  DiaryMovableRow row,
  MealType meal,
) {
  final name = meal.localizedName(l10n);
  return row.isPlan ? l10n.diaryPlanForMeal(name) : l10n.diaryMoveToMeal(name);
}

class _DiaryDraggableRowState extends State<DiaryDraggableRow> {
  DiaryRowDrag? _drag;

  /// Whether this row carries the running drag.
  var _carries = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _drag = DiaryRowDragScope.maybeOf(context);
  }

  @override
  void dispose() {
    // A row that goes away, such as one eaten on another phone, takes its
    // drag with it. Listeners cannot build now, so they hear of it later.
    if (_drag case final drag? when _carries) {
      scheduleMicrotask(drag.cancel);
    }
    super.dispose();
  }

  void _end(VoidCallback? end) {
    if (_carries) {
      _carries = false;
      end?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final drag = _drag;
    if (drag == null) {
      return widget.child;
    }
    return GestureDetector(
      excludeFromSemantics: true,
      onLongPressStart: (details) {
        if (drag.row != null) {
          return;
        }
        _carries = true;
        drag.lift(
          context,
          row: widget.row,
          pointer: details.globalPosition,
          bottomInset: homeShellPageBottomPadding(context),
          copy: _Copy(drag: drag, row: widget.row, child: widget.child),
        );
      },
      onLongPressMoveUpdate: (details) {
        if (_carries) {
          drag.follow(details.globalPosition);
        }
      },
      onLongPressEnd: (_) => _end(drag.drop),
      onLongPressCancel: () => _end(drag.cancel),
      child: ListenableBuilder(
        listenable: drag,
        builder: (context, child) {
          final isLifted = drag.isLifted(widget.row);
          // The row stays below its empty place, so that it keeps its size
          // and its state.
          return Stack(
            fit: StackFit.passthrough,
            clipBehavior: Clip.none,
            children: [
              Visibility.maintain(visible: !isLifted, child: child!),
              if (isLifted)
                Positioned.fill(
                  child: CustomPaint(
                    key: DiaryDraggableRow.placeKey(widget.row.ids.first),
                    painter: AppDashedFramePainter(
                      color: Theme.of(context).colorScheme.outline,
                      radius: AppRadius.md,
                    ),
                  ),
                ),
            ],
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// The dragged copy of [child], the row of [row]. Over a meal it says above
/// the row, clear of the finger, what letting go does.
class _Copy extends StatelessWidget {
  const new({required this.drag, required this.row, required this.child});

  final DiaryRowDrag drag;
  final DiaryMovableRow row;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: drag,
      builder: (context, child) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (drag.over case final meal?)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                l10n.diaryDropHint(diaryMoveLabel(l10n, row, meal)),
                key: DiaryDraggableRow.hintKey,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: FoodLabelColors.of(context).accentText),
              ),
            ),
          child!,
        ],
      ),
      child: child,
    );
  }
}
