import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_decoration.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The dock while a portion is named: its amount left, its name right.
class EatDockNewPortion extends StatefulWidget {
  /// Creates the form.
  const new({
    required this.amount,
    required this.unit,
    required this.onSave,
    required this.onSaved,
    required this.onCancel,
    super.key,
  });

  /// What the amount starts with.
  final String amount;

  /// Unit of the amount, such as "g".
  final String unit;

  /// Saves the portion. Returns false when saving failed.
  final Future<bool> Function(String name, double amount) onSave;

  /// Called after the portion was saved.
  final VoidCallback onSaved;

  /// Called by "Abbrechen".
  final VoidCallback onCancel;

  @override
  State<EatDockNewPortion> createState() => _EatDockNewPortionState();
}

class _EatDockNewPortionState extends State<EatDockNewPortion> {
  /// The name is part of a document id, which has a length limit.
  static const _maxNameLength = 40;

  late final _amount = EatSheetTextField()..controller.text = widget.amount;
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  var _isSaving = false;
  var _hasFailed = false;

  @override
  void initState() {
    super.initState();
    // The number of the dock had the focus, so autofocus would not move it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nameFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  double? get _parsedAmount =>
      parsePositiveDecimalInput(_amount.controller.text);

  bool get _canSave =>
      !_isSaving && _name.text.trim().isNotEmpty && _parsedAmount != null;

  Future<void> _save() async {
    setState(() {
      _isSaving = true;
      _hasFailed = false;
    });
    final saved = await widget.onSave(_name.text.trim(), _parsedAmount!);
    if (!mounted) return;
    if (saved) {
      widget.onSaved();
      return;
    }
    setState(() {
      _isSaving = false;
      _hasFailed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = FoodLabelColors.of(context);
    Widget field(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.tight,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(color: colors.muted),
        ),
        child,
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.eatDockNewPortionTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: widget.onCancel,
              child: Text(l10n.inventoryReceiptReviewCancelAction),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: AppSpacing.xs,
          children: [
            Expanded(
              flex: 2,
              child: field(
                l10n.eatPageCombineAmount,
                TextField(
                  key: const Key('eat_dock_new_portion_amount'),
                  controller: _amount.controller,
                  focusNode: _amount.focusNode,
                  onTap: _amount.selectAll,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                  ],
                  textInputAction: TextInputAction.done,
                  style: theme.textTheme.titleLarge,
                  decoration: eatDockFieldDecoration(
                    context,
                    unit: widget.unit,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: field(
                l10n.eatDockPortionName,
                TextField(
                  key: const Key('eat_dock_new_portion_name'),
                  controller: _name,
                  focusNode: _nameFocus,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: _maxNameLength,
                  style: theme.textTheme.titleLarge,
                  decoration: eatDockFieldDecoration(
                    context,
                    hintText: l10n.eatPagePortionNameHint,
                  ).copyWith(counterText: ''),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
          ],
        ),
        if (_hasFailed)
          Text(
            l10n.eatDockSaveFailed,
            key: const Key('eat_dock_new_portion_error'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        FilledButton(
          key: const Key('eat_dock_new_portion_save'),
          onPressed: _canSave ? _save : null,
          child: Text(l10n.eatPageSavePortion),
        ),
      ],
    );
  }
}
