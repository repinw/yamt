import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/app_input_theme.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_stepper.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _mostDays = 365;

/// The row "Alle − 10 + Tage": the days from 1 to 365, counted with the
/// buttons or typed into the number.
class ShoppingDaysStepper extends StatefulWidget {
  /// Creates the row showing [days].
  const new({required this.days, required this.onChanged, super.key});

  /// The days when the row appears, and what it last reported.
  final int days;

  /// Called with every new number of days.
  final ValueChanged<int> onChanged;

  @override
  State<ShoppingDaysStepper> createState() => _ShoppingDaysStepperState();
}

class _ShoppingDaysStepperState extends State<ShoppingDaysStepper> {
  late final _controller = TextEditingController(text: '${widget.days}');
  late final _focus = FocusNode()..addListener(_onFocus);

  /// What stays when the typed text is empty or zero.
  late int _before = widget.days;

  void _onFocus() {
    if (_focus.hasFocus) {
      _before = widget.days;
    } else {
      _controller.text = '${widget.days}';
    }
  }

  void _onTyped(String text) {
    final typed = int.tryParse(text) ?? 0;
    if (typed > _mostDays) {
      _controller.value = const TextEditingValue(
        text: '$_mostDays',
        selection: TextSelection.collapsed(offset: '$_mostDays'.length),
      );
    }
    widget.onChanged(typed < 1 ? _before : min(typed, _mostDays));
  }

  void _count(int days) {
    _before = days;
    _controller.text = '$days';
    widget.onChanged(days);
  }

  void _selectAll() => _controller.selection = TextSelection(
    baseOffset: 0,
    extentOffset: _controller.text.length,
  );

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final days = widget.days;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      children: [
        Text(l10n.shoppingListScheduleEvery, style: theme.textTheme.bodyLarge),
        ShoppingStepper(
          decreaseLabel: l10n.shoppingListScheduleDayLess,
          increaseLabel: l10n.shoppingListScheduleDayMore,
          onDecrease: days > 1 ? () => _count(days - 1) : null,
          onIncrease: days < _mostDays ? () => _count(days + 1) : null,
          child: _number(context, l10n),
        ),
        Text(
          l10n.shoppingListScheduleDaysUnit(days),
          style: theme.textTheme.bodyLarge,
        ),
      ],
    );
  }

  Widget _number(BuildContext context, AppLocalizations l10n) => SizedBox(
    width: MediaQuery.textScalerOf(context).scale(AppSizes.minTapTarget),
    child: MergeSemantics(
      child: Semantics(
        label: l10n.shoppingListScheduleNumberOfDays,
        child: TextField(
          controller: _controller,
          focusNode: _focus,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          style: context.graphitRegularNumberOn(
            Theme.of(context).textTheme.titleMedium,
          ),
          decoration: appBareFieldDecoration.copyWith(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          ),
          onTap: _selectAll,
          onChanged: _onTyped,
        ),
      ),
    ),
  );
}
