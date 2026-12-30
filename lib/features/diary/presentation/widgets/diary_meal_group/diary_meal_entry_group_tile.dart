import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/diary/domain/diary_meal_entry_group.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_combined_food_row.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_entry_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_draggable_row.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_row_drag.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One row per food. A hold lifts the row to drag it to another meal, a
/// merged group with all its entries. A merged group expands on tap to its
/// single entries, and a combined entry to its foods; a single entry opens
/// directly.
class DiaryMealEntryGroupTile extends StatefulWidget {
  /// Creates the group row.
  const new({required this.group, required this.onTapEntry, super.key});

  /// Entries of one food.
  final DiaryMealEntryGroup group;

  /// Called when a single entry is tapped.
  final ValueChanged<DiaryMealEntry> onTapEntry;

  @override
  State<DiaryMealEntryGroupTile> createState() =>
      _DiaryMealEntryGroupTileState();
}

class _DiaryMealEntryGroupTileState extends State<DiaryMealEntryGroupTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final combinedFoods = group.isMerged
        ? null
        : group.entries.single.combinedFoods;
    if (!group.isMerged && combinedFoods == null) {
      final entry = group.entries.single;
      return _draggable(
        [entry],
        child: _WithMoveActions(
          row: _rowOf([entry]),
          child: DiaryMealEntryTile(
            entry: entry,
            onTap: () => widget.onTapEntry(entry),
          ),
        ),
      );
    }

    final head = _WithMoveActions(
      row: _rowOf(group.entries),
      child: DiaryMealEntryTile(
        entry: group.combined,
        count: combinedFoods?.length ?? group.entries.length,
        countLabel: combinedFoods == null
            ? null
            : AppLocalizations.of(context)!
                  .caloriesCombinedFoodCount(combinedFoods.length),
        expanded: _expanded,
        onTap: () => setState(() => _expanded = !_expanded),
      ),
    );
    final rows = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (combinedFoods == null)
          _draggable(group.entries, child: head)
        else
          head,
        AnimatedSize(
          duration: AppDurations.compactMetricExpansion,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _expanded
              ? Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.xxxl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (combinedFoods != null)
                        for (final (index, food) in combinedFoods.indexed)
                          DiaryCombinedFoodRow(
                            key: ValueKey<int>(index),
                            food: food,
                            onTap: () =>
                                widget.onTapEntry(group.entries.single),
                          )
                      else
                        for (final entry in group.entries)
                          KeyedSubtree(
                            key: ValueKey<String>(entry.id),
                            child: _draggable(
                              [entry],
                              child: _WithMoveActions(
                                row: _rowOf([entry]),
                                child: DiaryMealEntryTile(
                                  entry: entry,
                                  onTap: () => widget.onTapEntry(entry),
                                ),
                              ),
                            ),
                          ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
    // The foods of a combined entry move with it, never alone.
    return combinedFoods == null
        ? rows
        : _draggable(group.entries, child: rows);
  }

  DiaryMovableRow _rowOf(List<DiaryMealEntry> entries) => (
    ids: [for (final entry in entries) entry.id],
    isPlan: false,
    meal: entries.first.mealType,
  );

  Widget _draggable(List<DiaryMealEntry> entries, {required Widget child}) =>
      DiaryDraggableRow(row: _rowOf(entries), child: child);
}

/// Offers a screen reader the other meals as actions on [child], the row of
/// [row].
class _WithMoveActions extends StatelessWidget {
  const new({required this.row, required this.child});

  final DiaryMovableRow row;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final actions = DiaryDraggableRow.actionsOf(context, row);
    return actions == null
        ? child
        : MergeSemantics(
            child: Semantics(customSemanticsActions: actions, child: child),
          );
  }
}
