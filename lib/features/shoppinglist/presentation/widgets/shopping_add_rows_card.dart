import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_add_offer.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_add_card.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_add_hit_rows.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_added_row.dart';

/// What the add line shows above its input, over the full width: the hits
/// and, under them, the entries it added since it opened.
class ShoppingAddRowsCard extends StatelessWidget {
  /// Creates the card.
  const new({
    required this.offer,
    required this.typedText,
    required this.quantity,
    required this.maxHeight,
    required this.added,
    required this.onAdd,
    required this.onTakeBack,
    super.key,
  });

  /// What the line offers; null when there are no hits to show.
  final ShoppingAddOffer? offer;

  /// The typed text without its quantity.
  final String typedText;

  /// How many a tap on a hit adds.
  final int quantity;

  /// Most height the hits take.
  final double maxHeight;

  /// The entries the line added, newest first.
  final List<ShoppingAddedEntry> added;

  /// Puts the product on the list.
  final void Function(
    String name,
    String? brand, {
    ShoppingPlannedMeal? plannedFor,
  })
  onAdd;

  /// Takes an added entry back.
  final ValueChanged<ShoppingAddedEntry> onTakeBack;

  @override
  Widget build(BuildContext context) {
    final offer = this.offer;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: ShoppingAddCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (offer != null)
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: ShoppingAddHitRows(
                    offer: offer,
                    typedText: typedText,
                    quantity: quantity,
                    onAdd: onAdd,
                  ),
                ),
              ),
            if (added.isNotEmpty)
              ShoppingAddedRow(added: added, onTakeBack: onTakeBack),
          ],
        ),
      ),
    );
  }
}
