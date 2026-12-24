import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_confirm_button.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_row_picture.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The values of a plain food per 100 g or ml, before it replaces a food of
/// the Vorrat (K72). Only "Ersetzen" replaces; it pops with what
/// [takeAmount] says, and the page stays where that is null (K73).
class ProductSearchGenericValuesPage extends StatelessWidget {
  /// Creates the page of [food], the plain food of [row].
  const new({
    required this.row,
    required this.food,
    required this.takeAmount,
    super.key,
  });

  /// Key of the page.
  static const pageKey = Key('generic_values_page');

  /// Key of "Ersetzen".
  static const replaceKey = Key('generic_values_replace_button');

  /// The row that was tapped, which names and draws the food.
  final ProductSearchRow row;

  /// The plain food.
  final GenericFood food;

  /// How much of the stock the food takes; it may ask the cook first, on the
  /// context of this page.
  final Future<CollectedAmount?> Function(BuildContext context) takeAmount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    final accents = MetricAccentColors.of(context);
    final muted = textTheme.bodyMedium?.copyWith(color: colors.muted);
    final grams = NumberFormat('0.#', l10n.localeName);
    final nutrition = food.nutrition;
    String shown(double? value, NumberFormat format) =>
        value == null ? l10n.productSearchNoValue : format.format(value);

    return Scaffold(
      key: pageKey,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                color: colors.ink,
                icon: Icon(
                  Icons.arrow_back_rounded,
                  semanticLabel: l10n.productSearchLabelBackToSearch,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.md,
                  children: [
                    Row(
                      spacing: AppSpacing.md,
                      children: [
                        ProductSearchFoodPicture(row: row),
                        Expanded(
                          child: Text(
                            row.name!,
                            style: textTheme.headlineSmall?.copyWith(
                              color: colors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      food.unit == InventoryAmountUnit.milliliter
                          ? l10n.productSearchPer100ml
                          : l10n.productSearchPer100g,
                      style: muted,
                    ),
                    Text(
                      l10n.productSearchKcal(
                        shown(
                          nutrition.per100Kcal?.roundToDouble(),
                          NumberFormat('#,##0', l10n.localeName),
                        ),
                      ),
                      style: context
                          .graphitNumberOn(textTheme.headlineMedium)
                          ?.copyWith(color: colors.ink),
                    ),
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final (text, color) in [
                          (
                            l10n.productSearchMacroFat(
                              shown(nutrition.per100Fat, grams),
                            ),
                            accents.fat,
                          ),
                          (
                            l10n.productSearchMacroCarbs(
                              shown(nutrition.per100Carbs, grams),
                            ),
                            accents.carbs,
                          ),
                          (
                            l10n.productSearchMacroProtein(
                              shown(nutrition.per100Protein, grams),
                            ),
                            accents.protein,
                          ),
                        ])
                          Text(
                            text,
                            style: context
                                .graphitRegularNumberOn(textTheme.titleMedium)
                                ?.copyWith(color: color),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: EatPageConfirmButton(
                buttonKey: replaceKey,
                label: l10n.productSearchReplaceAction,
                trailing: null,
                onPressed: () => unawaited(_replace(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _replace(BuildContext context) async {
    final amount = await takeAmount(context);
    if (amount == null || !context.mounted) return;
    // A second tap must not pop the sheet below.
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.of(context).pop(amount);
    }
  }
}
