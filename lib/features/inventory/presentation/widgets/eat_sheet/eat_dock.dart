import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_decoration.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_new_portion.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_portion_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The dock of an eat page: the amount, and below it the buttons. It sits
/// directly on the keyboard, and at the bottom of the page without it.
///
/// It is the `bottomNavigationBar` of a `Scaffold`, which lays it at the
/// bottom of the screen, behind the keyboard, so the dock lifts itself.
class EatDock extends StatefulWidget {
  /// Creates the dock.
  const new({required this.buttons, this.amount, super.key});

  /// The buttons at the bottom.
  final Widget buttons;

  /// The amount above the buttons; none on a page that enters it elsewhere.
  final EatDockAmount? amount;

  @override
  State<EatDock> createState() => _EatDockState();
}

class _EatDockState extends State<EatDock> {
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
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Expanded(
              flex: 2,
              // The number has no visible label.
              child: Semantics(
                label: AppLocalizations.of(context)!.eatPageCombineAmount,
                child: TextField(
                  key: const Key('eat_dock_number'),
                  controller: amount.number.controller,
                  focusNode: amount.number.focusNode,
                  autofocus: amount.autofocus,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                  ],
                  textInputAction: TextInputAction.done,
                  textAlignVertical: TextAlignVertical.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  decoration: eatDockFieldDecoration(context),
                  onChanged: amount.onChanged,
                  // Also a number that has the focus already: typing
                  // replaces it.
                  onTap: amount.number.selectAll,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: EatDockPortionField(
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
                onNewPortion: amount.onSavePortion == null
                    ? null
                    : () => setState(() => _isAddingPortion = true),
              ),
            ),
          ],
        ),
      ),
    ];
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
