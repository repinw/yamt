import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_picture.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks before the plain [food] of [row] replaces [replaced] (K72): the two
/// pictures, the question, and one sentence with the [amount] and the kcal.
/// Without an [amount] the sentence names the kcal alone. Returns whether the
/// cook tapped "Ersetzen".
Future<bool> showProductSearchReplaceQuestion(
  BuildContext context, {
  required InventoryItem replaced,
  required ProductSearchRow row,
  required GenericFood food,
  required CollectedAmount? amount,
}) {
  final l10n = AppLocalizations.of(context)!;
  final name = row.name!;
  final kcal =
      food.nutrition.per100Kcal?.round().toString() ??
      l10n.productSearchNoValue;
  final unit = productSearchUnitText(l10n, food.unit);
  final shown = switch (amount) {
    CollectedPieces(:final count) => (
      text: l10n.inventoryEatSheetPiecesHeader(count, '$count'),
      isOne: count == 1,
    ),
    CollectedMeasure(:final value, :final unit) => (
      text: productSearchStockAmountText(l10n, value, unit),
      // "1 kg" and "1 l" read as one too.
      isOne: value == 1 || value == 1000,
    ),
    CollectedPacks() || CollectedUnweighedPieces() || null => null,
  };
  // The keyboard closes, and stays closed after "Abbrechen".
  FocusManager.instance.primaryFocus?.unfocus();
  return showAppConfirmDialog(
    context,
    header: Row(
      spacing: AppSpacing.md,
      children: [
        ProductSearchRowPicture(
          name: replaced.name,
          item: replaced,
          imageUrl: replaced.imageUrl,
        ),
        Icon(
          Icons.arrow_forward_rounded,
          size: AppSizes.iconSmall,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        ProductSearchFoodPicture(row: row),
      ],
    ),
    title: l10n.productSearchReplaceQuestion(replaced.name, name),
    consequence: shown == null
        ? l10n.productSearchReplaceKcalOnly(name, kcal, unit)
        : l10n.productSearchReplaceAfterAmount(
            keepTogether(shown.text),
            name,
            shown.isOne ? 'one' : 'other',
            kcal,
            unit,
          ),
    deed: l10n.productSearchReplaceAction,
    safe: l10n.productSearchReplaceCancel,
    isDeedMain: true,
  );
}
