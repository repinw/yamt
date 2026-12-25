import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_decoration.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Up to 99999 g, so the weight always parses.
const _maxWeightDigits = 5;

/// The pot part of the eat page for a meal weighed in its pot: a reminder
/// to weigh again, the pot on the scale, and what that leaves in the pot.
class EatPotWeighingSection extends StatefulWidget {
  /// Creates the section for a pot that weighs [tareWeight] grams empty.
  const new({
    required this.tareWeight,
    required this.netWeight,
    required this.showsError,
    required this.showsReminder,
    required this.onChanged,
    required this.onTypingEnd,
    required this.autofocus,
    required this.onDone,
    super.key,
  });

  /// Whether the field has the keyboard when the page opens.
  final bool autofocus;

  /// Called when the weight is entered.
  final VoidCallback onDone;

  /// Key of the weight field.
  static const grossKey = Key('eat_pot_gross');

  /// Key of the reminder to weigh again.
  static const reminderKey = Key('eat_pot_reminder');

  /// Grams of the empty pot.
  final int tareWeight;

  /// Grams of food in the pot after the weighing, or null without one.
  final int? netWeight;

  /// Whether the line that the weight is not above the empty pot shows, in
  /// the place of the reminder.
  final bool showsError;

  /// Whether the last weighing is too old to trust.
  final bool showsReminder;

  /// Called with the typed weight of the pot on the scale.
  final ValueChanged<String> onChanged;

  /// Called when typing is done: by the keyboard's done key, by leaving the
  /// field, or after a pause. The weight is judged then, not with each key.
  final VoidCallback onTypingEnd;

  @override
  State<EatPotWeighingSection> createState() => _EatPotWeighingSectionState();
}

class _EatPotWeighingSectionState extends State<EatPotWeighingSection> {
  final _field = EatSheetTextField();
  Timer? _pause;

  @override
  void initState() {
    super.initState();
    _field.focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _pause?.cancel();
    // Disposing the node notifies its listeners.
    _field.focusNode.removeListener(_onFocusChanged);
    _field.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_field.focusNode.hasFocus) _endTyping();
  }

  void _endTyping() {
    _pause?.cancel();
    widget.onTypingEnd();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(color: colors.muted);
    final net = widget.netWeight;
    final number = textTheme.titleLarge?.copyWith(color: colors.ink);
    // The "g" is as large as the number, so it stands on its line and in the
    // middle of the field, also while the field is empty.
    final decoration =
        eatDockFieldDecoration(context, unit: l10n.inventoryUnitGram).copyWith(
          suffixStyle: textTheme.titleLarge?.copyWith(color: colors.muted),
        );
    // Wide enough for the longest weight and its "g" at any text size.
    final fieldWidth = math.max(
      AppGraphit.numberField,
      measureTextWidth(context, '0' * _maxWeightDigits, number) +
          measureTextWidth(
            context,
            l10n.inventoryUnitGram,
            decoration.suffixStyle,
          ) +
          decoration.contentPadding!.horizontal +
          AppSpacing.xs,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        // The line that the weight is too light takes the place of the
        // reminder, so the dock does not grow over the head.
        if (net == null && widget.showsError)
          Text(
            l10n.eatPotTooLight,
            style: textTheme.bodySmall?.copyWith(color: colors.low),
          )
        else if (net == null && widget.showsReminder)
          Text(
            l10n.eatPotWeighReminder,
            key: EatPotWeighingSection.reminderKey,
            style: textTheme.bodyMedium?.copyWith(color: colors.ink),
          ),
        Row(
          // The lines above and below come and go; the key keeps the field,
          // and its keyboard, in place among them.
          key: const ValueKey('eat_pot_row'),
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: Text(
                l10n.eatPotWeighTitle,
                style: textTheme.titleSmall?.copyWith(color: colors.ink),
              ),
            ),
            SizedBox(
              width: fieldWidth,
              child: TextField(
                key: EatPotWeighingSection.grossKey,
                controller: _field.controller,
                focusNode: _field.focusNode,
                autofocus: widget.autofocus,
                // Also a field that has the focus: typing replaces it.
                onTap: _field.selectAll,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                onEditingComplete: () {
                  _endTyping();
                  widget.onDone();
                },
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_maxWeightDigits),
                ],
                textAlign: TextAlign.center,
                style: number,
                decoration: widget.showsError
                    ? decoration.copyWith(
                        enabledBorder: decoration.errorBorder,
                        focusedBorder: decoration.focusedErrorBorder,
                      )
                    : decoration,
                onChanged: (text) {
                  widget.onChanged(text);
                  _pause?.cancel();
                  _pause = Timer(AppDurations.typingPause, _endTyping);
                },
              ),
            ),
          ],
        ),
        if (net != null) ...[
          Text(l10n.eatPotNetWeight(widget.tareWeight, net), style: muted),
          Text(l10n.eatPotTakeOutHint, style: muted),
        ],
      ],
    );
  }
}
