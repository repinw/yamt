import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_decoration.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_portion_list.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The field right of the number. A tap opens the list of portions above it.
/// The list takes no focus, so the keyboard stays.
class EatDockPortionField extends StatefulWidget {
  /// Creates the field.
  const new({
    required this.label,
    required this.rows,
    required this.action,
    required this.topRowKey,
    super.key,
  });

  /// The top row of the page; the open list ends below it.
  final GlobalKey topRowKey;

  /// Text of the closed field.
  final String label;

  /// Rows of the list from the top.
  final List<EatDockRow> rows;

  /// The last row, such as "+ Neue Portion", which closes the list; without
  /// it there is no such row.
  final EatDockAction? action;

  @override
  State<EatDockPortionField> createState() => _EatDockPortionFieldState();
}

class _EatDockPortionFieldState extends State<EatDockPortionField> {
  final _list = OverlayPortalController();
  var _hasDeleteFailed = false;

  void _toggle() => setState(() {
    _hasDeleteFailed = false;
    _list.toggle();
  });

  void _pick(VoidCallback pick) {
    setState(_list.hide);
    pick();
  }

  /// Asks, then deletes the portion of [row]. The list stays open (K147).
  /// A failed delete says so in the list, which opens again for it.
  Future<void> _askThenDelete(EatDockRow row) async {
    final delete = row.delete!;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await askConfirmation(
      context,
      title: l10n.eatDockDeletePortionQuestion(row.label),
      deed: l10n.eatDockDeletePortionAction,
      consequence: l10n.eatDockDeletePortionConsequence,
    );
    if (!confirmed || !mounted) return;
    setState(() => _hasDeleteFailed = false);
    if (await delete.run() || !mounted) return;
    setState(() {
      _hasDeleteFailed = true;
      _list.show();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = FoodLabelColors.of(context);

    // System back closes the list before it closes the page.
    return PopScope(
      canPop: !_list.isShowing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _list.isShowing) setState(_list.hide);
      },
      child: OverlayPortal.overlayChildLayoutBuilder(
        controller: _list,
        overlayChildBuilder: _buildList,
        child: Semantics(
          button: true,
          child: Material(
            key: const Key('eat_dock_portion_field'),
            color: eatDockFieldColor(context),
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: AppInkWell(
              canRequestFocus: false,
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: _toggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  spacing: AppSpacing.xs,
                  children: [
                    Expanded(
                      child: Text(
                        keepNumbersWithUnits(widget.label),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.ink,
                        ),
                      ),
                    ),
                    Icon(Icons.expand_less_rounded, color: colors.ink),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Built during layout, so the list follows the field while the keyboard
  // moves it.
  Widget _buildList(BuildContext overlayContext, OverlayChildLayoutInfo field) {
    // The list ends at the field and may reach up to the top row. It is as
    // wide as the field, and wider when a row would break, up to the left
    // edge of the screen.
    final end = MatrixUtils.transformPoint(
      field.childPaintTransform,
      Offset(field.childSize.width, 0),
    );
    final topRow =
        widget.topRowKey.currentContext!.findRenderObject()! as RenderBox;
    final room =
        end.dy -
        topRow.localToGlobal(Offset(0, topRow.size.height)).dy -
        AppSpacing.md;
    final action = widget.action;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => setState(_list.hide),
          ),
        ),
        Positioned(
          right: field.overlaySize.width - end.dx,
          bottom: field.overlaySize.height - end.dy + AppSpacing.tight,
          child: TextFieldTapRegion(
            child: EatDockPortionList(
              rows: widget.rows,
              errorText: _hasDeleteFailed
                  ? AppLocalizations.of(context)!.eatDockDeleteFailed
                  : null,
              width: field.childSize.width,
              maxWidth: math.max(field.childSize.width, end.dx - AppSpacing.md),
              // Room for one portion above the row of the action.
              maxHeight: math.max(2 * kMinInteractiveDimension, room),
              onPick: (row) => _pick(row.onPick),
              onDelete: (row) => unawaited(_askThenDelete(row)),
              action: action == null
                  ? null
                  : (label: action.label, onTap: () => _pick(action.onTap)),
            ),
          ),
        ),
      ],
    );
  }
}
