import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_decoration.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The open list of portions: the rows, which scroll when they do not fit, and
/// the row of an action, which stays below them. A list that goes on cuts its
/// last visible row through the middle (K141).
class EatDockPortionList extends StatefulWidget {
  /// Creates the list.
  const new({
    required this.rows,
    required this.errorText,
    required this.width,
    required this.maxWidth,
    required this.maxHeight,
    required this.onPick,
    required this.onDelete,
    required this.action,
    super.key,
  });

  /// Rows from the top.
  final List<EatDockRow> rows;

  /// Why the last deed of the list failed, shown below the rows, or null.
  final String? errorText;

  /// Smallest width, that of the closed field.
  final double width;

  /// Largest width, which a row that would break takes.
  final double maxWidth;

  /// Height up to which the list may reach.
  final double maxHeight;

  /// Called with the tapped row.
  final ValueChanged<EatDockRow> onPick;

  /// Called by the X of a row of the user's own portion.
  final ValueChanged<EatDockRow> onDelete;

  /// The last row, such as "+ Neue Portion"; without it there is no such row.
  final EatDockAction? action;

  @override
  State<EatDockPortionList> createState() => _EatDockPortionListState();
}

class _EatDockPortionListState extends State<EatDockPortionList> {
  ScrollController? _scroll;
  // How high the rows stand. It never grows while the list is open: a dialog
  // takes the keyboard for a moment, and a list that grew then would lose its
  // place.
  double _height = double.infinity;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final action = widget.action;
    final errorText = widget.errorText;
    final errorStyle = Theme.of(context).textTheme.bodySmall!
        .copyWith(color: Theme.of(context).colorScheme.error);
    var footer = action == null
        ? 0.0
        : _rowHeight(context, action.label, hasDelete: false);
    if (errorText != null) {
      footer += measureWrappedTextHeight(
        context,
        errorText,
        errorStyle,
        maxWidth: widget.maxWidth - 2 * AppSpacing.md,
      );
      footer += 2 * AppSpacing.xs;
    }
    final heights = [
      for (final row in widget.rows)
        _rowHeight(context, row.label, hasDelete: row.delete != null),
    ];
    final window = _window(heights, widget.maxHeight - footer);
    _height = math.min(_height, window.height);
    // The first build decides where the list opens.
    final scroll = _scroll ??= ScrollController(
      initialScrollOffset: window.offset,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: widget.width,
        maxWidth: widget.maxWidth,
      ),
      child: Material(
        key: const Key('eat_dock_portion_list'),
        color: eatDockFieldColor(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: colors.rule),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: _height),
                // From the top, so the rows below a deleted one move up.
                child: SingleChildScrollView(
                  controller: scroll,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final row in widget.rows)
                        _row(
                          label: row.label,
                          color: row.isSelected ? colors.paper : colors.ink,
                          fill: row.isSelected ? colors.ink : null,
                          deleteName: row.delete?.name,
                          onTap: () => widget.onPick(row),
                          onDelete: () => widget.onDelete(row),
                        ),
                    ],
                  ),
                ),
              ),
              if (errorText != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(errorText, style: errorStyle),
                ),
              // Stays in place below the scrolling rows.
              if (action != null)
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: colors.rule)),
                  ),
                  child: _row(
                    label: action.label,
                    color: colors.accentText,
                    onTap: action.onTap,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _style(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium!;

  double _rowHeight(
    BuildContext context,
    String label, {
    required bool hasDelete,
  }) {
    final textWidth =
        widget.maxWidth -
        AppSpacing.md -
        (hasDelete ? kMinInteractiveDimension : AppSpacing.md);
    final text = measureWrappedTextHeight(
      context,
      label,
      _style(context),
      maxWidth: math.max(0, textWidth),
    );
    return math.max(kMinInteractiveDimension, text + 2 * AppSpacing.xs);
  }

  /// How high the scrolling rows of [heights] stand in [room], and how far
  /// they are scrolled down from the top. When they do not all fit, the row
  /// at an edge with more rows behind it is cut through its middle, and the
  /// picked row shows.
  ({double height, double offset}) _window(List<double> heights, double room) {
    final total = heights.fold<double>(0, (sum, height) => sum + height);
    final available = math.max(kMinInteractiveDimension, room);
    if (total <= available) return (height: available, offset: 0);
    final picked = widget.rows.indexWhere((row) => row.isSelected);
    double sum(int from, [int? to]) =>
        heights.sublist(from, to).fold(0, (sum, height) => sum + height);

    // At the bottom, where the list opens when the picked row shows there.
    final bottom = _cut(heights.reversed, available);
    if (picked < 0 || picked == heights.length - 1 || sum(picked) <= bottom) {
      return (height: bottom, offset: total - bottom);
    }
    // Else at the top.
    final top = _cut(heights, available);
    if (sum(0, picked + 1) <= top) return (height: top, offset: 0);
    // Else between: both edges cut through a row.
    final below = heights[picked + 1] / 2;
    final height = _cut(
      heights.sublist(0, picked).reversed,
      available,
      shown: below + heights[picked],
    );
    return (height: height, offset: sum(0, picked + 1) + below - height);
  }

  /// The most of [room] that ends in the middle of one of the [next] rows,
  /// after [shown] of whole rows. Without room for that, all of [room].
  double _cut(Iterable<double> next, double room, {double shown = 0}) {
    var whole = shown;
    double? cut;
    for (final height in next) {
      final end = whole + height / 2;
      if (end > room) break;
      // Half a row alone would show no whole one.
      if (whole > 0) cut = end;
      whole += height;
    }
    return cut ?? room;
  }

  Widget _row({
    required String label,
    required Color color,
    required VoidCallback onTap,
    Color? fill,
    String? deleteName,
    VoidCallback? onDelete,
  }) {
    return Material(
      type: fill == null ? MaterialType.transparency : MaterialType.canvas,
      color: fill,
      child: AppInkWell(
        canRequestFocus: false,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    deleteName == null ? AppSpacing.md : 0,
                    AppSpacing.xs,
                  ),
                  child: Text(
                    label,
                    style: _style(context).copyWith(color: color),
                  ),
                ),
              ),
              if (deleteName != null)
                IconButton(
                  key: Key('eat_dock_portion_delete_$deleteName'),
                  tooltip: AppLocalizations.of(context)!
                      .eatDockDeletePortionAction,
                  onPressed: onDelete,
                  icon: Icon(Icons.close_rounded, color: color),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
