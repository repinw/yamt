import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_text_field.dart';

/// One row of the portion list, such as "Klein 90 g".
typedef EatDockRow = ({String label, bool isSelected, VoidCallback onPick});

/// The amount an eat dock enters: one number, counted in the portion picked
/// from the list beside it.
class EatDockAmount {
  /// Creates the amount of a dock.
  const new({
    required this.number,
    required this.onChanged,
    required this.autofocus,
    required this.portionLabel,
    required this.rows,
    required this.limitText,
    required this.newPortionAmount,
    required this.newPortionUnit,
    required this.onSavePortion,
    this.above,
  });

  /// What stands directly above the number, such as the weight of the pot.
  final Widget? above;

  /// The number field.
  final EatSheetTextField number;

  /// Called when the number is typed.
  final ValueChanged<String> onChanged;

  /// Whether the number has the focus, and the keyboard is open, when the
  /// page opens.
  final bool autofocus;

  /// The closed portion field, such as "Gramm" or "Klein (90 g)".
  final String portionLabel;

  /// The rows of the portion list from the top, without "+ Neue Portion".
  final List<EatDockRow> rows;

  /// Line above the number, such as "Nur noch 97 g da", or null.
  final String? limitText;

  /// What the amount of a new portion starts with.
  final String newPortionAmount;

  /// Unit of the amount of a new portion, such as "g".
  final String newPortionUnit;

  /// Saves a new portion and picks it. Returns false when saving failed.
  /// Without it, the list has no "+ Neue Portion".
  final Future<bool> Function(String name, double amount)? onSavePortion;
}
