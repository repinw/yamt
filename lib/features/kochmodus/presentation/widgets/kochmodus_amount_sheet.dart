import 'dart:math' show max, min;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_presets.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_text.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_keypad.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pad_sheet.dart';
import 'package:yamt/features/recipes/application/ingredient_exact_quantity.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What "Übernehmen" of the amount sheet changes: the cook's own amount, or
/// `null` to go back to the recipe's.
typedef KochmodusAmountChoice = ({int? own});

/// "Menge für dieses Kochen": what a line needs, in the line's unit, between −
/// and +, with the keys of "Wiegen" and presets that fill it; the recipe stays
/// as it is. The first digit replaces the number shown. The keys type whole
/// numbers, so an amount with a part of a unit ("1/4 Zwiebel") shows as that
/// part, never as the whole number it rounds to, and taking it untouched
/// changes nothing.
class KochmodusAmountSheet extends StatefulWidget {
  /// Creates the sheet for [line] of a cooking of [portions] portions.
  const new({required this.line, required this.portions, super.key});

  /// Key of "Übernehmen".
  static const applyKey = ValueKey<String>('kochmodus-amount-apply');

  /// Key of the key for [digit].
  static ValueKey<String> digitKey(int digit) =>
      ValueKey<String>('kochmodus-amount-$digit');

  /// Key of the preset "Vorhandenes".
  static const ValueKey<String> availableKey =
      KochmodusAmountPresets.availableKey;

  /// Key of the preset "Rezept".
  static const ValueKey<String> recipeKey = KochmodusAmountPresets.recipeKey;

  /// Key of −.
  static const fewerKey = ValueKey<String>('kochmodus-amount-fewer');

  /// Key of +.
  static const moreKey = ValueKey<String>('kochmodus-amount-more');

  // What − and + change: one piece, or 50 g or ml.
  static const _pieceStep = 1;
  static const _massStep = 50;

  // The most the number holds.
  static const _maxAmount = 99999;
  static const _maxDigits = 5;

  /// The line.
  final KochmodusLineView line;

  /// The portions of the cooking.
  final int portions;

  /// Shows the sheet and returns what to change, or `null` when it is closed
  /// or nothing changes.
  static Future<KochmodusAmountChoice?> show(
    BuildContext context, {
    required KochmodusLineView line,
    required int portions,
  }) => showModalBottomSheet<KochmodusAmountChoice>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) => KochmodusAmountSheet(line: line, portions: portions),
  );

  @override
  State<KochmodusAmountSheet> createState() => _KochmodusAmountSheetState();
}

class _KochmodusAmountSheetState extends State<KochmodusAmountSheet> {
  // What stands for the amount while no number does: the line's own part of a
  // unit, or the recipe's after its preset.
  late TemplateIngredientRequirement? _part = cookNeedHasPart(widget.line.shown)
      ? widget.line.shown
      : null;

  late String _typed = switch (widget.line.need) {
    final need? when _part == null => '${need.amount}',
    _ => '',
  };

  // Whether the number was not typed here: the next digit replaces it and ⌫
  // empties it.
  bool _shown = true;

  int? get _value => int.tryParse(_typed);

  void _press(int digit) => setState(() {
    _typed = kochmodusTypedDigits(
      _shown ? '' : _typed,
      digit,
      maxDigits: KochmodusAmountSheet._maxDigits,
    );
    _shown = false;
  });

  void _delete() => setState(() {
    _typed = _shown ? '' : _typed.substring(0, _typed.length - 1);
    _shown = false;
  });

  void _fill(int amount) => setState(() {
    _typed = '${min(amount, KochmodusAmountSheet._maxAmount)}';
    _shown = true;
  });

  // "Rezept" for an amount with a part of a unit, which no key can type.
  void _fillRecipePart() => setState(() {
    _part = widget.line.parsed;
    _typed = '';
    _shown = true;
  });

  // What "Übernehmen" changes: nothing for no number that stands for what the
  // line has already.
  KochmodusAmountChoice? get _choice {
    final line = widget.line;
    if (_value case final value?) return (own: line.ownAmountFor(value));
    return identical(_part, line.parsed) && line.line.amount != null
        ? const (own: null)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final need = widget.line.need;
    final parsed = widget.line.parsed;
    final value = _value;
    final part = _part;
    return KochmodusPadSheet(
      head: [
        Text(
          l10n.kochmodusAmountKicker,
          style: textTheme.labelMedium?.copyWith(color: colors.muted),
        ),
        Text(
          need?.name ?? widget.line.namedText,
          style: textTheme.titleLarge?.copyWith(color: colors.ink),
        ),
        if (parsed != null)
          Text(
            l10n.kochmodusAmountRecipe(
              kochmodusNeedText(l10n, parsed),
              widget.portions,
            ),
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
        // Keeps its height while the presets come and go.
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: KochmodusAmountPresets(
            line: widget.line,
            value: value,
            standsForRecipe: identical(part, parsed),
            onRecipePart: _fillRecipePart,
            onFill: _fill,
          ),
        ),
      ],
      number: _AmountNumber(
        line: widget.line,
        value: value,
        part: part,
        onFill: _fill,
      ),
      digitKey: KochmodusAmountSheet.digitKey,
      onDigit: _press,
      onDelete: _typed.isEmpty ? null : _delete,
      confirmKey: KochmodusAmountSheet.applyKey,
      confirmLabel: l10n.cookPickerApply,
      onConfirm: value == null && part == null
          ? null
          : () => Navigator.of(context).pop(_choice),
      // In the place of the buttons under the main one of "Wiegen", so the
      // keys stand where they stand there.
      below: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        child: Center(
          child: Text(
            l10n.kochmodusAmountNote,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
        ),
      ),
    );
  }
}

// The number and its unit between − and +; large text shrinks them.
class _AmountNumber extends StatelessWidget {
  const new({
    required this.line,
    required this.value,
    required this.part,
    required this.onFill,
  });

  final KochmodusLineView line;
  final int? value;
  // What stands for the amount while [value] is null.
  final TemplateIngredientRequirement? part;
  final ValueChanged<int> onFill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = KochmodusPadSheet.numberStyle(context);
    final value = this.value;
    final part = this.part;
    final unit = _unitLabel(l10n, line);
    final step = line.amountUnit == TemplateIngredientUnit.piece
        ? KochmodusAmountSheet._pieceStep
        : KochmodusAmountSheet._massStep;
    final fewer = value != null
        ? (value > 0 ? max(0, value - step) : null)
        : part?.exactQuantity?.floor();
    final more = value != null
        ? value + step
        : part?.exactQuantity?.ceil() ?? step;
    return Row(
      spacing: AppSpacing.md,
      children: [
        IconButton.filledTonal(
          key: KochmodusAmountSheet.fewerKey,
          tooltip: l10n.cookFewer,
          onPressed: fewer == null ? null : () => onFill(fewer),
          icon: const Icon(Icons.remove_rounded),
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: MergeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: [
                  Text(
                    value != null
                        ? '$value'
                        : part == null
                        ? '0'
                        : ingredientQuantityText(part),
                    style: style,
                  ),
                  if (unit != null) Text(unit, style: style),
                ],
              ),
            ),
          ),
        ),
        IconButton.filledTonal(
          key: KochmodusAmountSheet.moreKey,
          tooltip: l10n.cookMore,
          onPressed: () => onFill(more),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}

// The unit of [line] after the number; bare pieces show nothing.
String? _unitLabel(AppLocalizations l10n, KochmodusLineView line) {
  final measure = line.need?.countMeasureLabel?.trim() ?? '';
  return switch (line.amountUnit) {
    TemplateIngredientUnit.gram => l10n.inventoryUnitGram,
    TemplateIngredientUnit.milliliter => l10n.inventoryUnitMilliliter,
    TemplateIngredientUnit.piece when measure.isNotEmpty => measure,
    TemplateIngredientUnit.piece => null,
  };
}
