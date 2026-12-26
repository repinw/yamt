import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_decoration.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Why a food of a meal cannot take [text]: a food of the Vorrat
/// ([takesStock]) asked for more than [max] says how much it can be at most.
String eatRowAmountRefusal(
  AppLocalizations l10n,
  String text, {
  required bool takesStock,
  required int max,
  required String unit,
}) => takesStock && (parsePositiveDecimalInput(text) ?? 0) > max
    ? l10n.inventoryAmountAboveStockMessage(
        l10n.inventoryEatSheetAmountWithUnit('$max', unit),
      )
    : l10n.inventoryReceiptReviewInvalidNumber;

/// The amount field under the open row of a food of a meal, on Kombinieren
/// and in the meal editor. It opens with the keyboard and its number
/// selected.
///
/// When [onTyped] gives a reason why the food cannot take a text, the food
/// goes back to the amount it had when the field opened (see [keepAmount]),
/// and the reason shows under the field until the text is taken again. The
/// typed text stays; an emptied field shows no reason.
class EatRowAmountField extends StatefulWidget {
  /// Creates the field.
  const new({
    required this.amount,
    required this.unit,
    required this.onTyped,
    this.keepAmount,
    this.errorText,
    this.fieldKey,
    super.key,
  });

  /// The food's amount as the field shows it.
  final String amount;

  /// Unit at the end of the field.
  final String unit;

  /// Gives the food the typed amount; returns null, or why it cannot take it.
  final String? Function(String text) onTyped;

  /// Called when the field opens; returns what brings the food back to the
  /// amount it has then. Null where the food keeps what is typed.
  final VoidCallback Function()? keepAmount;

  /// Why the page does not accept the food's amount.
  final String? errorText;

  /// Key of the text field.
  final Key? fieldKey;

  @override
  State<EatRowAmountField> createState() => EatRowAmountFieldState();
}

/// State of [EatRowAmountField].
class EatRowAmountFieldState extends State<EatRowAmountField> {
  final _field = EatSheetTextField();
  VoidCallback? _takeBack;
  String? _problem;

  @override
  void initState() {
    super.initState();
    _takeBack = widget.keepAmount?.call();
    _field.sync(widget.amount);
    _field.focusNode.addListener(_refillWhenLeft);
    focus();
  }

  @override
  void didUpdateWidget(EatRowAmountField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The field follows the food's amount while it shows it, so typed text
    // stays when the amount goes back.
    if (widget.amount != oldWidget.amount &&
        _field.controller.text == oldWidget.amount) {
      _field.sync(widget.amount);
    }
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  /// Opens the keyboard with the number selected.
  void focus() => _field.focusNode.requestFocus();

  @override
  Widget build(BuildContext context) {
    // The number has no visible label.
    return Semantics(
      label: AppLocalizations.of(context)!.eatPageCombineAmount,
      child: TextField(
        key: widget.fieldKey,
        controller: _field.controller,
        focusNode: _field.focusNode,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.done,
        onTapUpOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        style: Theme.of(context).textTheme.titleLarge,
        decoration: eatDockFieldDecoration(
          context,
          unit: widget.unit,
        ).copyWith(errorText: _problem ?? widget.errorText, errorMaxLines: 3),
        onChanged: _type,
      ),
    );
  }

  void _type(String text) {
    final problem = widget.onTyped(text);
    if (problem != null) _takeBack?.call();
    setState(() => _problem = text.trim().isEmpty ? null : problem);
  }

  void _refillWhenLeft() {
    if (!_field.focusNode.hasFocus && _field.controller.text.trim().isEmpty) {
      _field.sync(widget.amount);
    }
  }
}
