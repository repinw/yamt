import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_input_sheet.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The amounts the sheet of a new food offers, per unit (K36).
const Map<InventoryAmountUnit, List<ProductSearchPackageSize>> _askChoices = {
  InventoryAmountUnit.gram: [
    (count: null, value: 500, symbol: 'g', unit: InventoryAmountUnit.gram),
    (count: null, value: 1, symbol: 'kg', unit: InventoryAmountUnit.gram),
  ],
  InventoryAmountUnit.milliliter: [
    (
      count: null,
      value: 500,
      symbol: 'ml',
      unit: InventoryAmountUnit.milliliter,
    ),
    (count: null, value: 1, symbol: 'l', unit: InventoryAmountUnit.milliliter),
  ],
};

/// Asks for the amount of a food without pack or piece: "Wie viel Mehl?"
/// (K36). Returns null when the sheet is closed.
Future<CollectedMeasure?> showProductSearchAskSheet(
  BuildContext context, {
  required String food,
  required InventoryAmountUnit unit,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final amount = await _showSheet(
    context,
    title: l10n.productSearchAmountTitle(food),
    actionLabel: l10n.productSearchAddAction,
    amount: CollectedMeasure(0, unit),
    choices: _askChoices[unit]!,
  );
  return amount as CollectedMeasure?;
}

/// Changes the [amount] of a collected food (K26, K34, K35). With
/// [allowsEmpty] the cook may take the amount away. Returns null when the
/// sheet is closed.
Future<CollectedAmount?> showProductSearchAmountSheet(
  BuildContext context, {
  required String food,
  required CollectedAmount amount,
  bool allowsEmpty = false,
}) => _showSheet(
  context,
  title: food,
  actionLabel: AppLocalizations.of(context)!.productSearchApplyAction,
  amount: amount,
  allowsEmpty: allowsEmpty,
);

Future<CollectedAmount?> _showSheet(
  BuildContext context, {
  required String title,
  required String actionLabel,
  required CollectedAmount amount,
  bool allowsEmpty = false,
  List<ProductSearchPackageSize> choices = const [],
}) => showAppSheet<CollectedAmount>(
  context,
  builder: (_) => AppSheet(
    title: title,
    child: _AmountForm(
      amount: amount,
      actionLabel: actionLabel,
      allowsEmpty: allowsEmpty,
      choices: choices,
    ),
  ),
);

class _AmountForm extends StatefulWidget {
  const new({
    required this.amount,
    required this.actionLabel,
    required this.allowsEmpty,
    required this.choices,
  });

  final CollectedAmount amount;
  final String actionLabel;
  final bool allowsEmpty;
  final List<ProductSearchPackageSize> choices;

  @override
  State<_AmountForm> createState() => _AmountFormState();
}

class _AmountFormState extends State<_AmountForm> {
  TextEditingController? _controller;
  late var _inPieces = widget.amount is CollectedPieces;

  // The weight the cook switched from, kept while the count stands for it.
  double? _switchedFrom;

  /// The weight of a piece and its unit, when pieces and weight switch.
  ({double weight, InventoryAmountUnit unit})? get _piece =>
      switch (widget.amount) {
        CollectedPieces(:final pieceWeight, :final unit) => (
          weight: pieceWeight,
          unit: unit,
        ),
        CollectedMeasure(:final pieceWeight?, :final unit) => (
          weight: pieceWeight,
          unit: unit,
        ),
        CollectedMeasure() || CollectedPacks() => null,
      };

  bool get _countsWhole => _inPieces || widget.amount is CollectedPacks;

  double? _parse(String text) => _countsWhole
      ? int.tryParse(text.trim())?.toDouble()
      : parseNonNegativeDecimalInput(text);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l10n = AppLocalizations.of(context)!;
    _controller ??= TextEditingController(
      text: switch (widget.amount) {
        CollectedPacks(:final count) => '$count',
        CollectedPieces(:final count) => '$count',
        CollectedMeasure(:final value) =>
          widget.amount.isEmpty ? '' : productSearchNumber(l10n, value),
      },
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _switch({required bool toPieces}) {
    final piece = _piece!;
    final l10n = AppLocalizations.of(context)!;
    final value = _parse(_controller!.text);
    var text = '';
    if (value != null && value > 0) {
      if (toPieces) {
        _switchedFrom = value;
        text = '${collectedPieceCount(value, piece.weight)}';
      } else {
        text = productSearchNumber(
          l10n,
          collectedPiecesWeight(
            value.round(),
            piece.weight,
            from: _switchedFrom,
          ),
        );
      }
    }
    setState(() {
      _inPieces = toPieces;
      _controller!.text = text;
    });
  }

  bool _canSubmit(String text) {
    final value = _parse(text);
    if (value != null && value > 0) return true;
    return widget.allowsEmpty && text.trim().isEmpty;
  }

  void _submit(String text) {
    final value = _parse(text) ?? 0;
    final piece = _piece;
    Navigator.of(context).pop(switch (widget.amount) {
      CollectedPacks(:final size) => CollectedPacks(value.round(), size: size),
      _ when _inPieces => CollectedPieces(
        value.round(),
        piece!.weight,
        piece.unit,
      ),
      CollectedMeasure(:final unit) || CollectedPieces(:final unit) =>
        CollectedMeasure(value, unit, pieceWeight: piece?.weight),
    });
  }

  /// "zusammen 750 g" below pieces, "etwa 6 Stück" below a weight.
  String? _note(AppLocalizations l10n) {
    final piece = _piece;
    final value = _parse(_controller!.text);
    if (piece == null || value == null || value <= 0) return null;
    return _inPieces
        ? l10n.productSearchSheetTotal(
            productSearchMeasureText(l10n, value * piece.weight, piece.unit),
          )
        : l10n.productSearchSheetApprox(
            collectedPieceCount(value, piece.weight),
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final piece = _piece;
    final controller = _controller!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, _, _) => switch (_note(l10n)) {
            null => const SizedBox.shrink(),
            final note => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(note, style: Theme.of(context).textTheme.bodyMedium),
            ),
          },
        ),
        AppInputSheet(
          controller: controller,
          actionLabel: widget.actionLabel,
          keyboardType: TextInputType.numberWithOptions(decimal: !_countsWhole),
          // The switch below says "Stück" already.
          suffixText: switch (widget.amount) {
            CollectedPacks() => null,
            _ when _inPieces => null,
            CollectedMeasure(:final unit) ||
            CollectedPieces(:final unit) => productSearchUnitText(l10n, unit),
          },
          canSubmit: _canSubmit,
          onSubmit: _submit,
        ),
        if (piece != null) ...[
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: true,
                label: Text(l10n.productSearchUnitPieces),
              ),
              ButtonSegment(
                value: false,
                label: Text(
                  piece.unit == InventoryAmountUnit.gram
                      ? l10n.productSearchUnitGrams
                      : l10n.inventoryUnitMilliliter,
                ),
              ),
            ],
            selected: {_inPieces},
            onSelectionChanged: (selected) =>
                _switch(toPieces: selected.single),
          ),
        ],
        if (widget.choices.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            spacing: AppSpacing.xs,
            children: [
              for (final choice in widget.choices)
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: () => controller.text = _baseValue(l10n, choice),
                    child: Text(productSearchSizeText(l10n, choice)),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// The [choice] in g or ml, as the field takes it.
  String _baseValue(AppLocalizations l10n, ProductSearchPackageSize choice) {
    final isThousands = choice.symbol == 'kg' || choice.symbol == 'l';
    return productSearchNumber(l10n, choice.value * (isThousands ? 1000 : 1));
  }
}
