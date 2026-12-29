import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_new_portion.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_number.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_portion_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The dock of an eat page: the amount, and below it the buttons. It sits
/// directly on the keyboard, and at the bottom of the page without it.
///
/// It is the `bottomNavigationBar` of a `Scaffold`, which lays it at the
/// bottom of the screen, behind the keyboard, so the dock lifts itself.
class EatDock extends StatefulWidget {
  /// Creates the dock.
  const new({
    required this.buttons,
    required this.topRowKey,
    required this.onStartOver,
    this.amount,
    super.key,
  });

  /// The top row of the page, which the portion list never covers.
  final GlobalKey topRowKey;

  /// Called when the amount starts over, after "Anders teilen".
  final VoidCallback onStartOver;

  /// The buttons at the bottom.
  final Widget buttons;

  /// The amount above the buttons; none on a page that enters it elsewhere.
  final EatDockAmount? amount;

  @override
  State<EatDock> createState() => _EatDockState();
}

class _EatDockState extends State<EatDock> {
  /// The shares of the number and the portion field in their line.
  static const _numberFlex = 2;
  static const _portionFlex = 3;

  var _isAddingPortion = false;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final amount = widget.amount;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      // A tap on the dock is no tap outside its fields.
      child: TextFieldTapRegion(
        child: Material(
          key: const Key('eat_dock'),
          color: colors.card,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.lg),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              // Scrolls only where even the screen is too low for the dock,
              // such as at the largest text on a small phone.
              child: SingleChildScrollView(
                reverse: true,
                child: amount != null && _isAddingPortion
                    ? EatDockNewPortion(
                        amount: amount.newPortionAmount,
                        unit: amount.newPortionUnit,
                        onSave: amount.onSavePortion!,
                        onSaved: _showNumber,
                        onCancel: _showNumber,
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.xs,
                        children: [
                          if (amount != null) ..._amountRows(amount),
                          widget.buttons,
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _amountRows(EatDockAmount amount) {
    final theme = Theme.of(context);
    final colors = FoodLabelColors.of(context);
    return [
      ?amount.above,
      if (amount.limitText case final limit?)
        Text(
          limit,
          style: theme.textTheme.titleSmall?.copyWith(color: colors.low),
        ),
      LayoutBuilder(
        builder: (context, constraints) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              Expanded(
                flex: _numberFlex,
                child: EatDockNumber(
                  amount: amount,
                  width:
                      (constraints.maxWidth - AppSpacing.xs) *
                      _numberFlex /
                      (_numberFlex + _portionFlex),
                ),
              ),
              Expanded(
                flex: _portionFlex,
                child: EatDockPortionField(
                  topRowKey: widget.topRowKey,
                  label: amount.portionLabel,
                  rows: [
                    for (final row in amount.rows)
                      EatDockRow(
                        label: row.label,
                        isSelected: row.isSelected,
                        onPick: () {
                          row.onPick();
                          _readyNumber();
                        },
                        delete: row.delete,
                      ),
                  ],
                  action: _action(amount),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  /// The last row of the portion list: "+ Neue Portion" of a food, or
  /// "Anders teilen" of a cooked meal.
  EatDockAction? _action(EatDockAmount amount) {
    final l10n = AppLocalizations.of(context)!;
    if (amount.onSavePortion != null) {
      return (
        label: l10n.eatDockNewPortionRow,
        onTap: () => setState(() => _isAddingPortion = true),
      );
    }
    final split = amount.onSplit;
    return split == null
        ? null
        : (
            label: l10n.inventorySplitTitle,
            onTap: () => unawaited(_split(split)),
          );
  }

  /// A divided meal starts its amount over, ready to type.
  Future<void> _split(Future<bool> Function() split) async {
    if (!await split() || !mounted) return;
    widget.onStartOver();
    _readyNumber();
  }

  void _showNumber() {
    setState(() => _isAddingPortion = false);
    _readyNumber();
  }

  /// Gives the number the focus and the keyboard, with all of it selected,
  /// once the next frame shows its value.
  void _readyNumber() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final number = widget.amount?.number;
      if (!mounted || number == null) return;
      if (number.focusNode.hasFocus) {
        // The keyboard may be hidden while the field keeps the focus.
        unawaited(
          SystemChannels.textInput.invokeMethod<void>('TextInput.show'),
        );
      } else {
        number.focusNode.requestFocus();
      }
      number.selectAll();
    });
    WidgetsBinding.instance.scheduleFrame();
  }
}
