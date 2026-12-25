import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_decoration.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The field right of the number. A tap opens the list of portions above it.
/// The list takes no focus, so the keyboard stays.
class EatDockPortionField extends StatefulWidget {
  /// Creates the field.
  const new({
    required this.label,
    required this.rows,
    required this.onNewPortion,
    super.key,
  });

  /// Text of the closed field.
  final String label;

  /// Rows of the list from the top.
  final List<EatDockRow> rows;

  /// Called by "+ Neue Portion", the last row; without it there is no such
  /// row.
  final VoidCallback? onNewPortion;

  @override
  State<EatDockPortionField> createState() => _EatDockPortionFieldState();
}

class _EatDockPortionFieldState extends State<EatDockPortionField> {
  final _list = OverlayPortalController();
  final _link = LayerLink();
  final GlobalKey _selected = GlobalKey();

  /// Opens or closes the list. It opens with the selected row in view, also
  /// when not all rows fit.
  void _toggle() {
    setState(_list.toggle);
    if (!_list.isShowing) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _selected.currentContext;
      if (mounted && row != null) {
        Scrollable.ensureVisible(row, alignment: 0.5);
      }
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
      child: CompositedTransformTarget(
        link: _link,
        child: OverlayPortal(
          controller: _list,
          overlayChildBuilder: _buildList,
          child: Semantics(
            button: true,
            child: Material(
              key: const Key('eat_dock_portion_field'),
              color: eatDockFieldColor(context),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: InkWell(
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
                          widget.label,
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
      ),
    );
  }

  Widget _buildList(BuildContext overlayContext) {
    final field = context.findRenderObject()! as RenderBox;
    // The list ends at the field and may reach up to the status bar. It is
    // as wide as the field, and wider when a row would break, up to the left
    // edge of the screen.
    final end = field.localToGlobal(Offset(field.size.width, 0));
    final room =
        end.dy - MediaQuery.viewPaddingOf(overlayContext).top - AppSpacing.md;
    final colors = FoodLabelColors.of(context);
    final selected = widget.rows.indexWhere((row) => row.isSelected);
    final rows = [
      for (final (index, row) in widget.rows.indexed)
        KeyedSubtree(
          key: index == selected ? _selected : null,
          child: _row(
            label: row.label,
            color: row.isSelected ? colors.paper : colors.ink,
            fill: row.isSelected ? colors.ink : null,
            onTap: row.onPick,
          ),
        ),
    ];
    final onNewPortion = widget.onNewPortion;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => setState(_list.hide),
          ),
        ),
        CompositedTransformFollower(
          link: _link,
          targetAnchor: Alignment.topRight,
          followerAnchor: Alignment.bottomRight,
          offset: const Offset(0, -AppSpacing.tight),
          child: TextFieldTapRegion(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: field.size.width,
                maxWidth: math.max(field.size.width, end.dx - AppSpacing.md),
                // Room for one portion above "+ Neue Portion".
                maxHeight: math.max(2 * kMinInteractiveDimension, room),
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
                      // From the bottom, so the rows nearest to the field
                      // show when no row is selected.
                      Flexible(
                        child: SingleChildScrollView(
                          reverse: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: rows,
                          ),
                        ),
                      ),
                      // Stays in place below the scrolling rows.
                      if (onNewPortion != null)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: colors.rule)),
                          ),
                          child: _row(
                            label: AppLocalizations.of(context)!
                                .eatDockNewPortionRow,
                            color: colors.accentText,
                            onTap: onNewPortion,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row({
    required String label,
    required Color color,
    required VoidCallback onTap,
    Color? fill,
  }) {
    return Material(
      type: fill == null ? MaterialType.transparency : MaterialType.canvas,
      color: fill,
      child: InkWell(
        canRequestFocus: false,
        onTap: () {
          setState(_list.hide);
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
